-- chunkname: @modules/logic/versionactivity4_2/aisling/helper/AislingGhostBrain.lua

module("modules.logic.versionactivity4_2.aisling.helper.AislingGhostBrain", package.seeall)

local AislingGhostBrain = _M

function AislingGhostBrain.chooseDirection(ghostMo, mapMo, playerMo, tick, ghostMoList)
	local candidateList = AislingGhostBrain.getCandidateDirections(ghostMo, mapMo, ghostMoList)

	if #candidateList == 0 then
		return nil
	end

	if ghostMo.isFrightened and playerMo then
		return AislingGhostBrain.chooseFrightenedDirection(ghostMo, mapMo, playerMo, tick, ghostMoList)
	end

	if ghostMo.behaviorMode == AislingEnum.GhostBehavior.Wanderer then
		return AislingGhostBrain._chooseWanderer(ghostMo, candidateList, tick)
	end

	local targetX, targetY = AislingGhostBrain.getTargetCell(ghostMo, mapMo, playerMo)

	if targetX == nil or targetY == nil then
		return candidateList[1]
	end

	return AislingGhostBrain._chooseNearest(ghostMo, mapMo, candidateList, targetX, targetY, tick)
end

function AislingGhostBrain.getCandidateDirections(ghostMo, mapMo, ghostMoList)
	local reverseDir = ghostMo.dir and AislingEnum.OppositeDirection[ghostMo.dir]
	local candidateList = {}
	local canReverse = false
	local blockedDirList = {}

	for _, direction in ipairs(AislingEnum.DirectionOrder) do
		local nx, ny = AislingHelper.getNextCell(ghostMo.x, ghostMo.y, direction, mapMo)

		if nx and mapMo:isWalkable(nx, ny) then
			if AislingGhostBrain.isOccupiedByOtherGhost(ghostMoList, ghostMo, nx, ny) then
				table.insert(blockedDirList, direction)
			elseif direction == reverseDir then
				canReverse = true
			else
				table.insert(candidateList, direction)
			end
		end
	end

	if #candidateList > 0 then
		return candidateList
	end

	if #blockedDirList > 0 and ghostMo:isBlockWaitTimeout() then
		return blockedDirList
	end

	if canReverse then
		table.insert(candidateList, reverseDir)
	end

	return candidateList
end

function AislingGhostBrain.isOccupiedByOtherGhost(ghostMoList, selfGhostMo, x, y)
	if not ghostMoList then
		return false
	end

	for _, otherMo in ipairs(ghostMoList) do
		if otherMo ~= selfGhostMo and otherMo.x == x and otherMo.y == y then
			return true
		end
	end

	return false
end

function AislingGhostBrain.getTargetCell(ghostMo, mapMo, playerMo)
	local behaviorMode = ghostMo.behaviorMode

	if behaviorMode == AislingEnum.GhostBehavior.Chaser then
		return playerMo.x, playerMo.y
	elseif behaviorMode == AislingEnum.GhostBehavior.Ambusher then
		return AislingGhostBrain._getAmbushCell(ghostMo, mapMo, playerMo)
	elseif behaviorMode == AislingEnum.GhostBehavior.Patroller then
		return AislingGhostBrain._getPatrolCell(ghostMo, mapMo)
	elseif behaviorMode == AislingEnum.GhostBehavior.Blocker then
		return AislingGhostBrain._getBlockCell(ghostMo, mapMo, playerMo)
	end

	return nil, nil
end

function AislingGhostBrain._getAmbushCell(ghostMo, mapMo, playerMo)
	local ghostCo = ghostMo.ghostCo
	local distance = ghostCo and ghostCo.ambushDistance or 0
	local dx, dy = AislingHelper.getDirectionOffset(playerMo.dir)
	local targetX = AislingHelper.clampCellX(playerMo.x + dx * distance, mapMo)
	local targetY = AislingHelper.clampCellY(playerMo.y + dy * distance, mapMo)

	return targetX, targetY
end

function AislingGhostBrain._getPatrolCell(ghostMo, mapMo)
	local ghostCo = ghostMo.ghostCo
	local switchSteps = ghostCo and ghostCo.patrolSwitchSteps or 0

	if switchSteps > 0 and switchSteps <= ghostMo.stepCount then
		ghostMo.stepCount = 0
		ghostMo.patrolCornerIndex = ghostMo.patrolCornerIndex % #AislingEnum.PatrolCornerRateList + 1
	end

	local cornerRate = AislingEnum.PatrolCornerRateList[ghostMo.patrolCornerIndex]

	if not cornerRate then
		return nil, nil
	end

	local targetX = math.floor((mapMo:getCols() - 1) * cornerRate.x)
	local targetY = math.floor((mapMo:getRows() - 1) * cornerRate.y)

	return targetX, targetY
end

function AislingGhostBrain._getBlockCell(ghostMo, mapMo, playerMo)
	local exitX, exitY = mapMo:getExitCell()

	if exitX == nil or exitY == nil then
		return playerMo.x, playerMo.y
	end

	local ghostCo = ghostMo.ghostCo
	local rate = ghostCo and ghostCo.blockPointRate or 0

	if rate <= 0 then
		rate = AislingEnum.DefaultBlockPointRate
	end

	local targetX = math.floor(playerMo.x + (exitX - playerMo.x) * rate)
	local targetY = math.floor(playerMo.y + (exitY - playerMo.y) * rate)

	return targetX, targetY
end

function AislingGhostBrain._chooseWanderer(ghostMo, candidateList, tick)
	local index = (tick + ghostMo.ghostId) % #candidateList + 1

	return candidateList[index]
end

local function getFieldKey(x, y, rows)
	return x * rows + y
end

function AislingGhostBrain._buildDistanceField(mapMo, targetX, targetY)
	local rows = mapMo:getRows()
	local targetKey = getFieldKey(targetX, targetY, rows)
	local field = {
		[targetKey] = 0
	}
	local queue = {
		targetKey
	}
	local head = 1

	while head <= #queue do
		local key = queue[head]

		head = head + 1

		local x = math.floor(key / rows)
		local y = key % rows
		local nextDistance = field[key] + 1

		for _, direction in ipairs(AislingEnum.DirectionOrder) do
			local nx, ny = AislingHelper.getNextCell(x, y, direction, mapMo)

			if nx and mapMo:isWalkable(nx, ny) then
				local nextKey = getFieldKey(nx, ny, rows)

				if field[nextKey] == nil then
					field[nextKey] = nextDistance
					queue[#queue + 1] = nextKey
				end
			end
		end
	end

	return field
end

function AislingGhostBrain._chooseByPathLength(ghostMo, mapMo, candidateList, targetX, targetY, tick)
	if not mapMo:isWalkable(targetX, targetY) then
		return nil
	end

	local field = AislingGhostBrain._buildDistanceField(mapMo, targetX, targetY)
	local rows = mapMo:getRows()
	local bestList = {}
	local bestDistance

	for _, direction in ipairs(candidateList) do
		local nx, ny = AislingHelper.getNextCell(ghostMo.x, ghostMo.y, direction, mapMo)
		local distance = nx and field[getFieldKey(nx, ny, rows)]

		if distance then
			if not bestDistance or distance < bestDistance then
				bestDistance = distance
				bestList = {
					direction
				}
			elseif distance == bestDistance then
				table.insert(bestList, direction)
			end
		end
	end

	if #bestList == 0 then
		return nil
	end

	return bestList[(tick + ghostMo.ghostId) % #bestList + 1]
end

function AislingGhostBrain._chooseByManhattan(ghostMo, mapMo, candidateList, targetX, targetY, tick)
	local bestList = {}
	local bestDistance

	for _, direction in ipairs(candidateList) do
		local nx, ny = AislingHelper.getNextCell(ghostMo.x, ghostMo.y, direction, mapMo)

		if nx then
			local distance = AislingHelper.getGridDistance(nx, ny, targetX, targetY)

			if not bestDistance or distance < bestDistance then
				bestDistance = distance
				bestList = {
					direction
				}
			elseif distance == bestDistance then
				table.insert(bestList, direction)
			end
		end
	end

	if #bestList == 0 then
		return candidateList[1]
	end

	local index = (tick + ghostMo.ghostId) % #bestList + 1

	return bestList[index]
end

function AislingGhostBrain._chooseNearest(ghostMo, mapMo, candidateList, targetX, targetY, tick)
	return AislingGhostBrain._chooseByPathLength(ghostMo, mapMo, candidateList, targetX, targetY, tick) or AislingGhostBrain._chooseByManhattan(ghostMo, mapMo, candidateList, targetX, targetY, tick)
end

function AislingGhostBrain.chooseFrightenedDirection(ghostMo, mapMo, playerMo, tick, ghostMoList)
	local candidateList = AislingGhostBrain.getCandidateDirections(ghostMo, mapMo, ghostMoList)

	if #candidateList == 0 then
		return nil
	end

	local ghostCo = ghostMo.ghostCo
	local frightenedMode = ghostCo and ghostCo.frightenedMode or 0

	if frightenedMode <= 0 then
		frightenedMode = AislingEnum.DefaultFrightenedMode
	end

	if frightenedMode == AislingEnum.FrightenedMode.Farthest then
		return AislingGhostBrain._chooseFarthest(ghostMo, mapMo, candidateList, playerMo, tick)
	end

	return AislingGhostBrain._chooseWanderer(ghostMo, candidateList, tick)
end

function AislingGhostBrain._chooseFarthest(ghostMo, mapMo, candidateList, playerMo, tick)
	local bestList = {}
	local bestDistance

	for _, direction in ipairs(candidateList) do
		local nx, ny = AislingHelper.getNextCell(ghostMo.x, ghostMo.y, direction, mapMo)

		if nx then
			local distance = AislingHelper.getGridDistance(nx, ny, playerMo.x, playerMo.y)

			if not bestDistance or bestDistance < distance then
				bestDistance = distance
				bestList = {
					direction
				}
			elseif distance == bestDistance then
				table.insert(bestList, direction)
			end
		end
	end

	if #bestList == 0 then
		return candidateList[1]
	end

	local index = (tick + ghostMo.ghostId) % #bestList + 1

	return bestList[index]
end

return AislingGhostBrain
