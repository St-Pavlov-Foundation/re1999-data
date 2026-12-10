-- chunkname: @modules/logic/versionactivity4_2/ngqz/controller/NgqzHistoryHelper.lua

module("modules.logic.versionactivity4_2.ngqz.controller.NgqzHistoryHelper", package.seeall)

local NgqzHistoryHelper = _M

function NgqzHistoryHelper.buildRecord_move(playerPos, faceDirection)
	return {
		oldPosX = playerPos.x,
		oldPosY = playerPos.y,
		oldFaceDirection = faceDirection
	}
end

function NgqzHistoryHelper.buildRecord_unlock(lockIds)
	return {
		lockIds = lockIds
	}
end

function NgqzHistoryHelper.buildRecord_defeat(blockId, targets)
	local points = {}

	for _, target in ipairs(targets) do
		table.insert(points, {
			smallX = target.smallX,
			smallY = target.smallY
		})
	end

	return {
		blockId = blockId,
		targets = points
	}
end

function NgqzHistoryHelper.buildRecord_drag(fromX, fromY, toX, toY, playerOnBlock, playerPos)
	return {
		fromX = fromX,
		fromY = fromY,
		toX = toX,
		toY = toY,
		oldPlayerPosX = playerOnBlock and playerPos.x or nil,
		oldPlayerPosY = playerOnBlock and playerPos.y or nil
	}
end

function NgqzHistoryHelper.undo(gameMo, record)
	if not gameMo or not record then
		return nil
	end

	local fn = NgqzHistoryHelper["undo_" .. record.action]

	if fn then
		fn(gameMo, record.data)
	end

	return record.action
end

function NgqzHistoryHelper.undo_move(gameMo, data)
	gameMo:setPlayerPos(data.oldPosX, data.oldPosY)
	gameMo:setFaceDirection(data.oldFaceDirection)
end

function NgqzHistoryHelper.undo_unlock(gameMo, data)
	for _, lockId in ipairs(data.lockIds) do
		gameMo.unlockedLocks[lockId] = nil
	end
end

function NgqzHistoryHelper.undo_defeat(gameMo, data)
	local block = gameMo:getBlockByBlockId(data.blockId)

	if not block then
		return
	end

	for _, target in ipairs(data.targets) do
		local key = target.smallX .. "," .. target.smallY
		local monster = gameMo.defeatedMonsters[key]

		gameMo.defeatedMonsters[key] = nil

		if monster then
			block:addElement(monster)
		end
	end
end

function NgqzHistoryHelper.undo_drag(gameMo, data)
	local block = gameMo:getBlockAt(data.toX, data.toY)

	if block then
		block:setPos(data.fromX, data.fromY)
	end

	if data.oldPlayerPosX ~= nil then
		gameMo:setPlayerPos(data.oldPlayerPosX, data.oldPlayerPosY)
	end

	gameMo.dragCount = math.max(0, gameMo.dragCount - 1)
end

return NgqzHistoryHelper
