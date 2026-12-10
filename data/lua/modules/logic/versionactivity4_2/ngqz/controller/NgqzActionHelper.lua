-- chunkname: @modules/logic/versionactivity4_2/ngqz/controller/NgqzActionHelper.lua

module("modules.logic.versionactivity4_2.ngqz.controller.NgqzActionHelper", package.seeall)

local NgqzActionHelper = _M

function NgqzActionHelper.canMoveFrom(gameMo, fromX, fromY, direction)
	if not gameMo then
		return false
	end

	local dx, dy = NgqzHelper.getDirectionOffset(direction)
	local sx, sy = fromX + dx, fromY + dy

	for _, checkType in ipairs(NgqzEnum.MoveCheckTypes) do
		if not NgqzActionHelper["canMove_" .. checkType](gameMo, sx, sy) then
			return false, checkType
		end
	end

	return true
end

function NgqzActionHelper.canMove(gameMo, direction)
	if not gameMo then
		return false
	end

	return NgqzActionHelper.canMoveFrom(gameMo, gameMo.playerPos.x, gameMo.playerPos.y, direction)
end

function NgqzActionHelper.canMove_bounds(gameMo, sx, sy)
	local boardSmallX = gameMo.boardSize.x * NgqzEnum.SmallGridSize
	local boardSmallY = gameMo.boardSize.y * NgqzEnum.SmallGridSize

	return sx >= 1 and sx <= boardSmallX and sy >= 1 and sy <= boardSmallY
end

function NgqzActionHelper.canMove_lock(gameMo, sx, sy)
	local lx, ly = NgqzHelper.getLargeCellCoord(sx, sy)
	local block = gameMo:getBlockAt(lx, ly)

	if not block then
		return true
	end

	if block.lock and block.lock ~= 0 and not gameMo:isLockUnlocked(block.lock) then
		return false
	end

	return true
end

function NgqzActionHelper.canMove_monster(gameMo, sx, sy)
	local element = gameMo:getElementAtSmallPos(sx, sy)

	if element and element.type == NgqzEnum.ElementType.Monster then
		return false
	end

	return true
end

function NgqzActionHelper.canMove_passable(gameMo, sx, sy)
	local lx, ly = NgqzHelper.getLargeCellCoord(sx, sy)
	local block = gameMo:getBlockAt(lx, ly)

	if not block then
		return false
	end

	local localX, localY = NgqzHelper.getLocalSmallCoord(sx, sy)

	return NgqzConfig.instance:isSmallCellPassable(gameMo.gameId, block.blockId, localX, localY)
end

function NgqzActionHelper.canMove_exit(gameMo, sx, sy)
	local element = gameMo:getElementAtSmallPos(sx, sy)

	if not element or element.type ~= NgqzEnum.ElementType.Door then
		return true
	end

	local taskIds = NgqzConfig.instance:getTaskIds(gameMo.activityId, gameMo.gameId)

	if not taskIds or #taskIds == 0 then
		return true
	end

	gameMo:checkTaskState()

	return gameMo.taskState == NgqzEnum.TaskState.Completed
end

function NgqzActionHelper.canDragCell(gameMo, fromX, fromY, toX, toY)
	if not gameMo then
		return false
	end

	if fromX < 1 or fromX > gameMo.boardSize.x or fromY < 1 or fromY > gameMo.boardSize.y or toX < 1 or toX > gameMo.boardSize.x or toY < 1 or toY > gameMo.boardSize.y then
		return false
	end

	local targetBlock = gameMo:getBlockAt(toX, toY)

	if targetBlock then
		return false
	end

	local sourceBlock = gameMo:getBlockAt(fromX, fromY)

	if sourceBlock and sourceBlock.lock and sourceBlock.lock ~= 0 and not gameMo:isLockUnlocked(sourceBlock.lock) then
		return false, NgqzEnum.MoveCheckType.Lock
	end

	local dist = math.abs(fromX - toX) + math.abs(fromY - toY)

	return dist == 1
end

function NgqzActionHelper.getAvailableActions(gameMo)
	if not gameMo then
		return {}
	end

	local actions = {}

	for _, actionType in ipairs(NgqzEnum.AvailableActionTypes) do
		local fn = NgqzActionHelper["getActions_" .. actionType]

		if fn then
			fn(gameMo, actions)
		end
	end

	return actions
end

function NgqzActionHelper.getActions_pickup(gameMo, actions)
	local block = gameMo:getPlayerBlock()

	if not block then
		return
	end

	local keys = block:getElementsOfType(NgqzEnum.ElementType.Key)

	for _, element in ipairs(keys) do
		if gameMo:hasLockedBlockOfId(element.typeId) then
			table.insert(actions, {
				type = NgqzEnum.AvailableActionType.Pickup,
				blockId = block.blockId
			})

			return
		end
	end
end

function NgqzActionHelper.getActions_defeat(gameMo, actions)
	local block = gameMo:getPlayerBlock()

	if not block then
		return
	end

	local monsters = block:getElementsOfType(NgqzEnum.ElementType.Monster)

	if #monsters > 0 then
		table.insert(actions, {
			type = NgqzEnum.AvailableActionType.Defeat,
			blockId = block.blockId
		})
	end
end

function NgqzActionHelper.executeAction(gameMo, action)
	if not gameMo or not action then
		return false
	end

	local fn = NgqzActionHelper["execute_" .. action.type]

	if fn then
		return fn(gameMo, action)
	end

	return false
end

function NgqzActionHelper.execute_defeat(gameMo, action)
	local targets = gameMo:doDefeat(action.blockId)

	if #targets == 0 then
		return false
	end

	for _, target in ipairs(targets) do
		NgqzController.instance:dispatchEvent(NgqzEvent.OnMonsterDefeated, target.smallX, target.smallY)
	end

	return true
end

function NgqzActionHelper.execute_pickup(gameMo, action)
	local block = gameMo:getBlockByBlockId(action.blockId)

	if not block then
		return false
	end

	local lockIdSet, lockIds = {}, {}

	for _, element in ipairs(block:getElementsOfType(NgqzEnum.ElementType.Key)) do
		if gameMo:hasLockedBlockOfId(element.typeId) then
			local smallX, smallY = NgqzHelper.getAbsSmallPos(block.pos.x, block.pos.y, element.pos.x, element.pos.y)

			NgqzController.instance:dispatchEvent(NgqzEvent.OnKeyPicked, smallX, smallY)

			if not lockIdSet[element.typeId] then
				lockIdSet[element.typeId] = true

				table.insert(lockIds, element.typeId)
			end
		end
	end

	if #lockIds == 0 then
		return false
	end

	gameMo:pushHistory(NgqzEnum.ActionType.Unlock, lockIds)

	for _, lockId in ipairs(lockIds) do
		gameMo.unlockedLocks[lockId] = true

		logNormal(string.format("[Ngqz] auto unlock lockId=%d", lockId))
		NgqzController.instance:dispatchEvent(NgqzEvent.OnMechanismUnlocked, lockId)
	end

	return true
end

return NgqzActionHelper
