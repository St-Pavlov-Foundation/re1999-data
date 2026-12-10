-- chunkname: @modules/logic/versionactivity2_7/act191/model/rpcmo/Act191RouletteMo.lua

module("modules.logic.versionactivity2_7.act191.model.rpcmo.Act191RouletteMo", package.seeall)

local Act191RouletteMo = pureTable("Act191RouletteMo")
local RING_POS_CNT = Activity191Enum.GridCount

function Act191RouletteMo:init(info)
	local oldOuterMap = self:snapshotUidPos(self.outerRing)
	local oldInnerMap = self:snapshotUidPos(self.innerRing)
	local oldBallMap = self:snapshotUidPos(self.balls)

	self.outerRing, self.outerRingMap = GameUtil.rpcInfosToListAndMap(info.outerRing, Act191RouletteSpanMo, "position", self.outerRingMap)
	self.innerRing, self.innerRingMap = GameUtil.rpcInfosToListAndMap(info.innerRing, Act191RouletteSpanMo, "position", self.innerRingMap)
	self.balls, self.ballMap = GameUtil.rpcInfosToListAndMap(info.balls, Act191RouletteSpanMo, "position", self.ballMap)
	self.region = GameUtil.rpcInfoToMo(info.region, Act191RouletteRegionMo, self.region)

	self:_buildChangedMaps(oldOuterMap, oldInnerMap, oldBallMap)
end

function Act191RouletteMo:snapshotUidPos(ringList)
	local map = {}

	if ringList then
		for _, v in ipairs(ringList) do
			map[v.parts.uid] = v.position
		end
	end

	return map
end

function Act191RouletteMo:diffRingUidPos(ringList, oldMap, posMoveChanged)
	local changedMap = {}

	for _, v in ipairs(ringList) do
		local uid = v.parts.uid
		local oldPos = oldMap[uid]

		if oldPos == nil or posMoveChanged and oldPos ~= v.position then
			changedMap[uid] = true
		end
	end

	return changedMap
end

function Act191RouletteMo:_buildChangedMaps(oldOuterMap, oldInnerMap, oldBallMap)
	self.outerChangedMap = self:diffRingUidPos(self.outerRing, oldOuterMap, true)
	self.innerChangedMap = self:diffRingUidPos(self.innerRing, oldInnerMap, true)
	self.ballChangedMap = self:diffRingUidPos(self.balls, oldBallMap, false)
end

function Act191RouletteMo:popChangedUids(type)
	local changedMap

	if type == Activity191Enum.WheelPartType.Outer then
		changedMap = self.outerChangedMap
		self.outerChangedMap = nil
	elseif type == Activity191Enum.WheelPartType.Inner then
		changedMap = self.innerChangedMap
		self.innerChangedMap = nil
	elseif type == Activity191Enum.WheelPartType.Ball then
		changedMap = self.ballChangedMap
		self.ballChangedMap = nil
	end

	return changedMap or {}
end

function Act191RouletteMo:getEquipSets(type, position, partsMo)
	local sets = {}
	local rings = type == Activity191Enum.WheelPartType.Outer and self.outerRing or self.innerRing
	local replaceCnt = 0
	local posList = Activity191Helper.buildCenterSpreadPosList(position, partsMo.config.cost)
	local startIndex = posList[1]
	local newPosSet = {}

	for _, pos in ipairs(posList) do
		newPosSet[pos] = true
	end

	for _, v in ipairs(rings) do
		if partsMo.uid ~= v.parts.uid then
			local oldPosSet = Activity191Helper.buildRingPosSet(v.position, v.position + v.parts.config.cost - 1)
			local overlapped = false

			for pos in pairs(newPosSet) do
				if oldPosSet[pos] then
					overlapped = true

					break
				end
			end

			if overlapped then
				if v.parts.config.disassemble == 1 then
					GameFacade.showToast(ToastEnum.Act191EquipDisassemble)

					return
				end

				replaceCnt = replaceCnt + 1
			else
				local set = Activity191Module_pb.Act191RouletteSpanSet()

				set.position = v.position
				set.partsUid = v.parts.uid
				sets[#sets + 1] = set
			end
		end
	end

	local set = Activity191Module_pb.Act191RouletteSpanSet()

	set.position = startIndex
	set.partsUid = partsMo.uid
	sets[#sets + 1] = set

	return sets, replaceCnt
end

function Act191RouletteMo:findEmptySpan(type, n)
	if n < 1 or n > RING_POS_CNT then
		return false
	end

	local rings = type == Activity191Enum.WheelPartType.Outer and self.outerRing or self.innerRing
	local occupied = {}

	for _, v in ipairs(rings) do
		local posSet = Activity191Helper.buildRingPosSet(v.position, v.position + v.parts.config.cost - 1)

		for pos in pairs(posSet) do
			occupied[pos] = true
		end
	end

	local half = math.floor((n - 1) / 2)

	for center = 1, RING_POS_CNT do
		local empty = true

		for i = 0, n - 1 do
			local pos = (center - half + i - 1) % RING_POS_CNT + 1

			if occupied[pos] then
				empty = false

				break
			end
		end

		if empty then
			return true, center
		end
	end

	return false
end

function Act191RouletteMo:getReplaceSets(type, startPos, endPos)
	local ringMap = type == Activity191Enum.WheelPartType.Outer and self.outerRingMap or self.innerRingMap
	local spanA = ringMap[startPos]

	if spanA then
		local configA = spanA.parts.config
		local spanB = ringMap[endPos]

		if spanB then
			local configB = spanB.parts.config

			if configB.disassemble == 1 then
				GameFacade.showToast(ToastEnum.Act191EquipDisassemble)

				return
			end

			if configA.cost == configB.cost then
				local sets = {}

				for position, v in pairs(ringMap) do
					local set = Activity191Module_pb.Act191RouletteSpanSet()

					if position == startPos then
						set.position = endPos
					elseif position == endPos then
						set.position = startPos
					else
						set.position = position
					end

					set.partsUid = v.parts.uid
					sets[#sets + 1] = set
				end

				return sets, 0
			else
				return self:getEquipSets(type, endPos, spanA.parts)
			end
		else
			return self:getEquipSets(type, endPos, spanA.parts)
		end
	else
		logError(string.format("position %d is nil", startPos))
	end
end

function Act191RouletteMo:getUnequipSets(type, position)
	local sets = {}
	local ringMap = type == Activity191Enum.WheelPartType.Outer and self.outerRingMap or self.innerRingMap

	for position1, v in pairs(ringMap) do
		if position1 ~= position then
			local set = Activity191Module_pb.Act191RouletteSpanSet()

			set.position = v.position
			set.partsUid = v.parts.uid
			sets[#sets + 1] = set
		end
	end

	return sets
end

function Act191RouletteMo:getBallEquipSets(partsMo)
	local ballCntMax = tonumber(Activity191Config.instance:getRouletteConstValue(Activity191Enum.RouletteConst.BallCntMax))
	local position = #self.balls + 1

	if position == 1 then
		local type = string.splitToNumber(partsMo.config.params, "#")[1]

		if type and type == Activity191Enum.WheelBallType.Copy then
			GameFacade.showToast(ToastEnum.Act191CopyBallNotFirst)

			return
		end
	elseif ballCntMax < position then
		GameFacade.showToast(ToastEnum.Act191BallFull)

		return
	end

	local sets = {}

	for _, v in ipairs(self.balls) do
		local set = Activity191Module_pb.Act191RouletteSpanSet()

		set.position = v.position
		set.partsUid = v.parts.uid
		sets[#sets + 1] = set
	end

	local set = Activity191Module_pb.Act191RouletteSpanSet()

	set.position = position
	set.partsUid = partsMo.uid
	sets[#sets + 1] = set

	return sets
end

function Act191RouletteMo:getBallUnequipSets(position)
	if #self.balls <= 1 then
		GameFacade.showToast(ToastEnum.Act191Need1Ball)

		return
	elseif position == 1 then
		local spanMo = self.ballMap[2]
		local partsMo = spanMo and spanMo.parts

		if partsMo then
			local type = string.splitToNumber(partsMo.config.params, "#")[1]

			if type and type == Activity191Enum.WheelBallType.Copy then
				GameFacade.showToast(ToastEnum.Act191CopyBallNotFirst)

				return
			end
		end
	end

	local sets = {}

	for position1, v in pairs(self.ballMap) do
		if position1 ~= position then
			local set = Activity191Module_pb.Act191RouletteSpanSet()

			set.position = position >= v.position and v.position or v.position - 1
			set.partsUid = v.parts.uid
			sets[#sets + 1] = set
		end
	end

	return sets
end

function Act191RouletteMo:isLockBall(partsMo)
	local config = partsMo.config

	if config then
		local type = string.splitToNumber(config.params, "#")[1]

		if type and type == Activity191Enum.WheelBallType.Lock then
			return true
		end
	end

	return false
end

function Act191RouletteMo:hasLockBall()
	for i = 1, #self.balls do
		if self:isLockBall(self.balls[i].parts) then
			return true
		end
	end

	return false
end

return Act191RouletteMo
