-- chunkname: @modules/logic/versionactivity4_2/ngqz/model/NgqzModel.lua

module("modules.logic.versionactivity4_2.ngqz.model.NgqzModel", package.seeall)

local NgqzModel = class("NgqzModel", BaseModel)

function NgqzModel:onInit()
	self._gameMo = nil
end

function NgqzModel:reInit()
	self:onInit()
end

function NgqzModel:initGame(activityId, gameId)
	if not self._gameMo then
		self._gameMo = NgqzGameMo.New()
	end

	self._gameMo:init(activityId, gameId)

	return true
end

function NgqzModel:getGameMo()
	return self._gameMo
end

function NgqzModel:setPlayerPos(x, y)
	if not self._gameMo then
		return
	end

	self._gameMo:setPlayerPos(x, y)
end

function NgqzModel:movePlayer(direction)
	if not self._gameMo then
		return false
	end

	if not NgqzActionHelper.canMove(self._gameMo, direction) then
		return false
	end

	local dx, dy = NgqzHelper.getDirectionOffset(direction)

	self._gameMo:doMove(dx, dy, direction)

	return true
end

function NgqzModel:getAvailableActions()
	if not self._gameMo then
		return {}
	end

	return self._gameMo:getAvailableActions()
end

function NgqzModel:executeAction(action)
	if not self._gameMo or not action then
		return false
	end

	return NgqzActionHelper.executeAction(self._gameMo, action)
end

function NgqzModel:dragLargeCell(fromX, fromY, toX, toY)
	if not self._gameMo then
		return false
	end

	if not NgqzActionHelper.canDragCell(self._gameMo, fromX, fromY, toX, toY) then
		return false
	end

	self._gameMo:doDragBlock(fromX, fromY, toX, toY)

	return true
end

function NgqzModel:undoMove()
	if not self._gameMo then
		return false
	end

	self._gameMo:undo()
	NgqzController.instance:dispatchEvent(NgqzEvent.OnMoveUndone)

	return true
end

function NgqzModel:resetGame()
	if not self._gameMo then
		return false
	end

	local activityId = self._gameMo.activityId
	local gameId = self._gameMo.gameId

	self._gameMo:init(activityId, gameId)

	NgqzController.instance.startTime = ServerTime.now()

	NgqzController.instance:dispatchEvent(NgqzEvent.OnGameReset)

	return true
end

NgqzModel.instance = NgqzModel.New()

return NgqzModel
