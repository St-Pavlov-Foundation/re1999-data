-- chunkname: @modules/logic/versionactivity4_2/ngqz/model/NgqzGameMo.lua

module("modules.logic.versionactivity4_2.ngqz.model.NgqzGameMo", package.seeall)

local NgqzGameMo = pureTable("NgqzGameMo")

function NgqzGameMo:ctor()
	self.activityId = 0
	self.gameId = 0
	self.playerPos = {
		x = 2,
		y = 2
	}
	self.faceDirection = NgqzEnum.Direction.Right
	self.boardSize = {
		x = 0,
		y = 0
	}
	self.blocks = {}
	self._blockById = {}
	self.defeatedMonsters = {}
	self.unlockedLocks = {}
	self._lockIds = {}
	self.moveHistory = {}
	self.dragCount = 0
	self.taskState = NgqzEnum.TaskState.InProgress
	self.taskProgress = {}
	self.isGameOver = false
	self.isSuccess = false
end

function NgqzGameMo:init(activityId, gameId)
	self.playerPos = {
		x = 2,
		y = 2
	}
	self.faceDirection = NgqzEnum.Direction.Right
	self.boardSize = {
		x = 0,
		y = 0
	}
	self.blocks = {}
	self._blockById = {}
	self.defeatedMonsters = {}
	self.unlockedLocks = {}
	self._lockIds = {}
	self.moveHistory = {}
	self.dragCount = 0
	self.taskState = NgqzEnum.TaskState.InProgress
	self.taskProgress = {}
	self.isGameOver = false
	self.isSuccess = false
	self.activityId = activityId
	self.gameId = gameId
	self.gameCo = NgqzConfig.instance:getGameData(activityId, gameId)

	self:_initBlocks(gameId)
	self:_initBoardSize(activityId, gameId)
	self:_initPlayerPos(gameId)
	self:checkTaskState()
end

function NgqzGameMo:_initPlayerPos(gameId)
	local playerStart = NgqzConfig.instance:getPlayerStart(gameId)

	if not playerStart then
		return
	end

	self.playerUnitId = playerStart.unitId

	local block = self:getBlockByBlockId(playerStart.groupId)

	if not block then
		return
	end

	local absX, absY = NgqzHelper.getAbsSmallPos(block.pos.x, block.pos.y, playerStart.pos[1], playerStart.pos[2])

	self:setPlayerPos(absX, absY)
end

function NgqzGameMo:_initBlocks(gameId)
	local blockGroupList = NgqzConfig.instance:getBlockGroupListByGameId(gameId) or {}

	for _, groupCo in ipairs(blockGroupList) do
		local block = NgqzBlockMo.New()

		block:init(gameId, groupCo)
		table.insert(self.blocks, block)

		self._blockById[block.blockId] = block

		if block.lock and block.lock ~= 0 then
			self._lockIds[block.lock] = true
		end
	end
end

function NgqzGameMo:_initBoardSize(activityId, gameId)
	local boardSize = NgqzConfig.instance:getBoardSize(activityId, gameId)

	self.boardSize.x = boardSize[1] or 0
	self.boardSize.y = boardSize[2] or 0
end

function NgqzGameMo:pushHistory(action, ...)
	local data = NgqzHistoryHelper["buildRecord_" .. action](...)

	table.insert(self.moveHistory, {
		action = action,
		data = data
	})

	if #self.moveHistory > NgqzEnum.MaxHistoryCount then
		table.remove(self.moveHistory, 1)
	end
end

function NgqzGameMo:canUndo()
	return #self.moveHistory > 0
end

function NgqzGameMo:getBlockAt(x, y)
	for _, block in ipairs(self.blocks) do
		if block.pos.x == x and block.pos.y == y then
			return block
		end
	end

	return nil
end

function NgqzGameMo:getBlockByBlockId(blockId)
	return self._blockById[blockId]
end

function NgqzGameMo:getElementAtSmallPos(absX, absY)
	local largeX, largeY = NgqzHelper.getLargeCellCoord(absX, absY)
	local block = self:getBlockAt(largeX, largeY)

	if not block then
		return nil
	end

	local localX, localY = NgqzHelper.getLocalSmallCoord(absX, absY)

	return block:getElementAtLocalPos(localX, localY)
end

function NgqzGameMo:getPlayerBlock()
	local largeX, largeY = NgqzHelper.getLargeCellCoord(self.playerPos.x, self.playerPos.y)

	return self:getBlockAt(largeX, largeY)
end

function NgqzGameMo:isLockUnlocked(lockId)
	return self.unlockedLocks[lockId] == true
end

function NgqzGameMo:hasLockedBlockOfId(lockId)
	return self._lockIds[lockId] == true and not self.unlockedLocks[lockId]
end

function NgqzGameMo:getAvailableActions()
	return NgqzActionHelper.getAvailableActions(self)
end

function NgqzGameMo:checkTaskState()
	local taskIds = NgqzConfig.instance:getTaskIds(self.activityId, self.gameId) or {}
	local allCompleted = true
	local hasFailed = false

	for _, taskId in ipairs(taskIds) do
		local current, total, displayText, state = NgqzTaskHelper.calcProgress(self, taskId)

		self:_setTaskProgress(taskId, current, total, displayText, state)

		if state == NgqzEnum.TaskState.Failed then
			hasFailed = true
		elseif state ~= NgqzEnum.TaskState.Completed then
			allCompleted = false
		end
	end

	if hasFailed then
		self.taskState = NgqzEnum.TaskState.Failed
	elseif allCompleted then
		self.taskState = NgqzEnum.TaskState.Completed
	else
		self.taskState = NgqzEnum.TaskState.InProgress
	end

	return self.taskState
end

function NgqzGameMo:getTaskProgress(taskId)
	local progress = self.taskProgress[taskId]

	if progress then
		return progress
	end

	local current, total, displayText, state = NgqzTaskHelper.calcProgress(self, taskId)

	self:_setTaskProgress(taskId, current, total, displayText, state)

	return self.taskProgress[taskId]
end

function NgqzGameMo:_setTaskProgress(taskId, current, total, displayText, state)
	local progress = self.taskProgress[taskId]

	if not progress then
		progress = {}
		self.taskProgress[taskId] = progress
	end

	progress.current = current
	progress.total = total
	progress.displayText = displayText
	progress.state = state
end

function NgqzGameMo:setPlayerPos(x, y)
	self.playerPos.x = x
	self.playerPos.y = y
end

function NgqzGameMo:doMove(dx, dy, direction)
	self:pushHistory(NgqzEnum.ActionType.Move, self.playerPos, self.faceDirection)
	self:setPlayerPos(self.playerPos.x + dx, self.playerPos.y + dy)
	self:setFaceDirection(direction)
end

function NgqzGameMo:setFaceDirection(direction)
	if direction == NgqzEnum.Direction.Left or direction == NgqzEnum.Direction.Right then
		self.faceDirection = direction
	end
end

function NgqzGameMo:doDefeat(blockId)
	local block = self:getBlockByBlockId(blockId)

	if not block then
		return {}
	end

	local monsters = block:getElementsOfType(NgqzEnum.ElementType.Monster)

	if #monsters == 0 then
		return {}
	end

	local targets = {}

	for _, element in ipairs(monsters) do
		local smallX, smallY = NgqzHelper.getAbsSmallPos(block.pos.x, block.pos.y, element.pos.x, element.pos.y)

		table.insert(targets, {
			element = element,
			smallX = smallX,
			smallY = smallY
		})
	end

	self:pushHistory(NgqzEnum.ActionType.Defeat, blockId, targets)

	for _, target in ipairs(targets) do
		block:removeElementById(target.element.id)

		self.defeatedMonsters[target.smallX .. "," .. target.smallY] = target.element
	end

	logNormal(string.format("[Ngqz] block %d defeated %d monster(s)", blockId, #targets))

	return targets
end

function NgqzGameMo:doDragBlock(fromX, fromY, toX, toY)
	local playerLargeX, playerLargeY = NgqzHelper.getLargeCellCoord(self.playerPos.x, self.playerPos.y)
	local playerOnBlock = playerLargeX == fromX and playerLargeY == fromY

	self:pushHistory(NgqzEnum.ActionType.Drag, fromX, fromY, toX, toY, playerOnBlock, self.playerPos)

	self.dragCount = self.dragCount + 1

	local block = self:getBlockAt(fromX, fromY)

	if block then
		block:setPos(toX, toY)
		logNormal(string.format("[Ngqz] block %d dragged from (%d,%d) to (%d,%d)", block.blockId, fromX, fromY, toX, toY))
	end

	if playerOnBlock then
		local dx = (toX - fromX) * NgqzEnum.SmallGridSize
		local dy = (toY - fromY) * NgqzEnum.SmallGridSize

		self:setPlayerPos(self.playerPos.x + dx, self.playerPos.y + dy)
		logNormal(string.format("[Ngqz] player moved with block to small(%d,%d)", self.playerPos.x, self.playerPos.y))
	end
end

function NgqzGameMo:undo()
	if #self.moveHistory == 0 then
		return nil
	end

	local record = table.remove(self.moveHistory)
	local action = NgqzHistoryHelper.undo(self, record)

	self:checkTaskState()

	return action
end

return NgqzGameMo
