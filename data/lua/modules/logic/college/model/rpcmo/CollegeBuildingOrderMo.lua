-- chunkname: @modules/logic/college/model/rpcmo/CollegeBuildingOrderMo.lua

module("modules.logic.college.model.rpcmo.CollegeBuildingOrderMo", package.seeall)

local CollegeBuildingOrderMo = pureTable("CollegeBuildingOrderMo")

function CollegeBuildingOrderMo:init(data)
	self.id = data.id
	self.state = data.state
	self.finishRound = data.finishRound
	self.expiredRound = data.expiredRound
	self.slotCharacterUid = data.slotCharacterUid
	self.extraReward = GameUtil.rpcInfosToMap(data.extraReward, CollegeBagItemMo, "id", self.extraReward)
	self.co = lua_college_building_order.configDict[self.id]
end

function CollegeBuildingOrderMo:compareWith(otherMo)
	if type(otherMo) ~= "table" or otherMo.__cname ~= "CollegeBuildingOrderMo" then
		return false
	end

	local isSame = true

	if self.id ~= otherMo.id then
		isSame = false

		logError(string.format("CollegeBuildingOrderMo compareWith id not same: %s >> %s", self.id, otherMo.id))
	end

	if self.state ~= otherMo.state then
		isSame = false

		logError(string.format("CollegeBuildingOrderMo compareWith state not same: %s >> %s", self.state, otherMo.state))
	end

	if self.finishRound ~= otherMo.finishRound then
		isSame = false

		logError(string.format("CollegeBuildingOrderMo compareWith finishRound not same: %s >> %s", self.finishRound, otherMo.finishRound))
	end

	if self.expiredRound ~= otherMo.expiredRound then
		isSame = false

		logError(string.format("CollegeBuildingOrderMo compareWith expiredRound not same: %s >> %s", self.expiredRound, otherMo.expiredRound))
	end

	if #self.slotCharacterUid ~= #otherMo.slotCharacterUid then
		isSame = false

		logError(string.format("CollegeBuildingOrderMo compareWith slotCharacterUid count not same: %s >> %s", #self.slotCharacterUid, #otherMo.slotCharacterUid))
	else
		for i = 1, #self.slotCharacterUid do
			if self.slotCharacterUid[i] ~= otherMo.slotCharacterUid[i] then
				isSame = false

				logError(string.format("CollegeBuildingOrderMo compareWith slotCharacterUid not same: index=%s", i))

				break
			end
		end
	end

	if #self.extraReward ~= #otherMo.extraReward then
		isSame = false

		logError(string.format("CollegeBuildingOrderMo compareWith extraReward count not same: %s >> %s", #self.extraReward, #otherMo.extraReward))
	else
		for i = 1, #self.extraReward do
			if not self.extraReward[i]:compareWith(otherMo.extraReward[i]) then
				isSame = false

				logError(string.format("CollegeBuildingOrderMo compareWith extraReward not same: index=%s", i))

				break
			end
		end
	end

	return isSame
end

return CollegeBuildingOrderMo
