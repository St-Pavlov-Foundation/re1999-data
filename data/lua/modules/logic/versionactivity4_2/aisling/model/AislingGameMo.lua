-- chunkname: @modules/logic/versionactivity4_2/aisling/model/AislingGameMo.lua

module("modules.logic.versionactivity4_2.aisling.model.AislingGameMo", package.seeall)

local AislingGameMo = class("AislingGameMo")

function AislingGameMo:ctor()
	self.episodeId = nil
	self.levelCo = nil
	self.mapCo = nil
	self.mapMo = nil
	self.playerMo = nil
	self.ghostMoList = {}
	self.state = AislingEnum.GameState.Ready
	self.playerState = AislingEnum.PlayerState.Normal
	self._frightenedTimer = 0
	self._tick = 0
	self._caughtGhostIndex = nil
	self._paused = false
	self._powerGrantedThisFrame = false
	self._reachedExitThisFrame = false
	self._contactGhostIndex = nil
	self._contactGhostEaten = false
	self._contactGhostEatenIndexList = nil
	self._hitCell = nil
	self.score = 0
	self.beanCount = 0
	self.lives = 0
	self.maxLives = 0
end

function AislingGameMo:init(episodeId)
	self.episodeId = episodeId
	self.levelCo = AislingConfig.instance:getLevelCoByEpisodeId(episodeId)

	if not self.levelCo then
		logError(string.format("[AislingGameMo] 关卡配置缺失, episodeId:%s", tostring(episodeId)))

		return false
	end

	self.mapCo = AislingConfig.instance:getMapCo(self.levelCo.mapId)

	if not self.mapCo then
		logError(string.format("[AislingGameMo] 地图配置缺失, mapId:%s", tostring(self.levelCo.mapId)))

		return false
	end

	if not self:_buildMap() then
		return false
	end

	self:_createPlayer()
	self:_createGhosts()

	self._tick = 0
	self._caughtGhostIndex = nil
	self._paused = false
	self._powerGrantedThisFrame = false
	self._reachedExitThisFrame = false
	self._contactGhostIndex = nil
	self._contactGhostEaten = false
	self._contactGhostEatenIndexList = nil
	self._hitCell = nil
	self.score = 0
	self.beanCount = 0
	self.maxLives = self:_getInitialLives()
	self.lives = self.maxLives
	self.playerState = AislingEnum.PlayerState.Normal
	self._frightenedTimer = 0
	self.state = AislingEnum.GameState.Ready

	return true
end

function AislingGameMo:reset()
	if not self.episodeId then
		return false
	end

	return self:init(self.episodeId)
end

function AislingGameMo:_buildMap()
	local cols, rows = AislingHelper.parseMapSize(self.mapCo.mapSize)

	if cols <= 0 or rows <= 0 then
		logError(string.format("[AislingGameMo] 地图尺寸配置错误:%s", tostring(self.mapCo.mapSize)))

		return false
	end

	local mapMo = AislingMapMo.New(cols, rows)

	self:_parseMapData(mapMo)
	self:_parseEnemyData(mapMo)

	self.mapMo = mapMo

	return true
end

function AislingGameMo:_parseMapData(mapMo)
	local cellList = AislingHelper.parseMapData(self.mapCo.mapData)
	local mapId = tostring(self.mapCo.id)

	if #cellList == 0 then
		logWarn(string.format("[AislingGameMo] mapData为空, mapId:%s，本次不生成围墙", mapId))
		mapMo:setEntryCell(AislingEnum.DefaultEntryCell.x, AislingEnum.DefaultEntryCell.y)

		return
	end

	for _, cell in ipairs(cellList) do
		if not mapMo:isInBounds(cell.x, cell.y) then
			logWarn(string.format("[AislingGameMo] 格子越界, mapId:%s x:%s y:%s", mapId, tostring(cell.x), tostring(cell.y)))
		else
			local nodeType = cell.nodeType

			if not AislingEnum.MapNodeTypeValid[nodeType] then
				logWarn(string.format("[AislingGameMo] 未登记的节点类型, mapId:%s x:%s y:%s type:%s", mapId, tostring(cell.x), tostring(cell.y), tostring(nodeType)))

				nodeType = AislingEnum.MapNodeTypeFallback
			end

			mapMo:setNode(cell.x, cell.y, nodeType)

			if nodeType == AislingEnum.MapNodeType.Enter then
				mapMo:setEntryCell(cell.x, cell.y)
			elseif nodeType == AislingEnum.MapNodeType.Exit then
				mapMo:setExitCell(cell.x, cell.y)
			end
		end
	end

	if mapMo:getEntryCell() == nil then
		logWarn(string.format("[AislingGameMo] mapData未标记入口, mapId:%s，使用默认出生格", mapId))
		mapMo:setEntryCell(AislingEnum.DefaultEntryCell.x, AislingEnum.DefaultEntryCell.y)
	end
end

function AislingGameMo:_parseEnemyData(mapMo)
	local spawnList = AislingHelper.parseEnemyData(self.mapCo.enemyData)

	if #spawnList == 0 then
		logWarn(string.format("[AislingGameMo] enemyData为空, mapId:%s，本关没有幽灵", tostring(self.mapCo.id)))

		return
	end

	local spawnKeyDict = {}

	for _, spawn in ipairs(spawnList) do
		if not spawn.ghostId then
			logError(string.format("[AislingGameMo] 幽灵出生点缺少幽灵id, mapId:%s", tostring(self.mapCo.id)))
		elseif not mapMo:isInBounds(spawn.x, spawn.y) then
			logError(string.format("[AislingGameMo] 幽灵出生点越界, mapId:%s x:%s y:%s", tostring(self.mapCo.id), tostring(spawn.x), tostring(spawn.y)))
		else
			if not mapMo:isWalkable(spawn.x, spawn.y) then
				logWarn(string.format("[AislingGameMo] 幽灵出生点是墙, mapId:%s x:%s y:%s", tostring(self.mapCo.id), tostring(spawn.x), tostring(spawn.y)))
			end

			local spawnKey = spawn.x * mapMo:getRows() + spawn.y

			if spawnKeyDict[spawnKey] then
				logWarn(string.format("[AislingGameMo] 幽灵出生点重复, mapId:%s x:%s y:%s，开局会短暂重叠，建议拆开配置", tostring(self.mapCo.id), tostring(spawn.x), tostring(spawn.y)))
			end

			spawnKeyDict[spawnKey] = true

			mapMo:addGhostSpawn(spawn)
		end
	end
end

function AislingGameMo:_createPlayer()
	local entryX, entryY = self.mapMo:getEntryCell()

	self.playerMo = AislingEntityMo.New(entryX, entryY)

	self.playerMo:setStepSeconds(AislingHelper.getStepSeconds(self.levelCo, false))
end

function AislingGameMo:_createGhosts()
	self.ghostMoList = {}

	for _, spawn in ipairs(self.mapMo:getGhostSpawnList()) do
		local ghostCo = AislingConfig.instance:getGhostCo(spawn.ghostId)

		if ghostCo then
			local ghostMo = AislingGhostMo.New(spawn, ghostCo)

			ghostMo:setStepSeconds(AislingHelper.getStepSeconds(self.levelCo, true))
			table.insert(self.ghostMoList, ghostMo)
		else
			logError(string.format("[AislingGameMo] 幽灵配置缺失, ghostId:%s", tostring(spawn.ghostId)))
		end
	end
end

function AislingGameMo:_getInitialLives()
	local lives = tonumber(self.levelCo and self.levelCo.initialLives)

	if not lives or lives <= 0 then
		logWarn(string.format("[AislingGameMo] initialLives配置非法, levelId:%s，使用兜底生命数:%s", tostring(self.levelCo and self.levelCo.id), tostring(AislingEnum.DefaultInitialLives)))

		return AislingEnum.DefaultInitialLives
	end

	return math.floor(lives)
end

function AislingGameMo:startPlay()
	if self.state ~= AislingEnum.GameState.Ready then
		return
	end

	self.state = AislingEnum.GameState.Playing
end

function AislingGameMo:setPaused(paused)
	self._paused = paused and true or false
end

function AislingGameMo:isPaused()
	return self._paused
end

function AislingGameMo:setPlayerDirection(direction)
	if self.state ~= AislingEnum.GameState.Playing or not self.playerMo then
		return
	end

	self.playerMo:setNextDirection(direction)
end

function AislingGameMo:update(dt)
	if self.state ~= AislingEnum.GameState.Playing or self._paused then
		return false, nil, nil, nil, false
	end

	self._tick = self._tick + 1
	self._powerGrantedThisFrame = false
	self._reachedExitThisFrame = false
	self._contactGhostIndex = nil
	self._contactGhostEaten = false
	self._contactGhostEatenIndexList = nil
	self._hitCell = nil

	self:_updatePlayerState(dt)

	local playerMoved, eatenCellList = self:_updatePlayer(dt)
	local movedGhostIndexList = {}

	if not self._contactGhostIndex then
		movedGhostIndexList = self:_updateGhosts(dt)
	end

	if not self._contactGhostIndex and self.state == AislingEnum.GameState.Playing then
		self:_checkCollision()
	end

	local caughtGhostIndex, ghostEaten = self._contactGhostIndex, self._contactGhostEaten

	if self.state == AislingEnum.GameState.Playing and self._reachedExitThisFrame then
		self.state = AislingEnum.GameState.Won
	end

	return playerMoved, movedGhostIndexList, caughtGhostIndex, eatenCellList, ghostEaten, self._contactGhostEatenIndexList
end

function AislingGameMo:_updatePlayer(dt)
	local playerMo = self.playerMo

	if not playerMo then
		return false, {}
	end

	local stepCount = playerMo:addMoveTime(dt)
	local moved = false
	local eatenCellList = {}

	for _ = 1, stepCount do
		if not self:_stepPlayer(eatenCellList) then
			break
		end

		moved = true

		if self:_checkCollision() then
			break
		end
	end

	return moved, eatenCellList
end

function AislingGameMo:_stepPlayer(eatenCellList)
	if self.state ~= AislingEnum.GameState.Playing or self._reachedExitThisFrame then
		return false
	end

	local playerMo = self.playerMo
	local mapMo = self.mapMo
	local nextDir = playerMo:getNextDirection()

	if nextDir and mapMo:isWalkable(AislingHelper.getNextCell(playerMo.x, playerMo.y, nextDir, mapMo)) then
		playerMo:setDirection(nextDir)
		playerMo:setNextDirection(nil)
	elseif not playerMo.dir or not mapMo:isWalkable(AislingHelper.getNextCell(playerMo.x, playerMo.y, playerMo.dir, mapMo)) then
		playerMo:setDirection(nil)

		return false
	end

	local nx, ny = AislingHelper.getNextCell(playerMo.x, playerMo.y, playerMo.dir, mapMo)

	playerMo:setCell(nx, ny)
	self:_collectBean(nx, ny, eatenCellList)
	self:_tryReachExit(nx, ny)

	return true
end

function AislingGameMo:_collectBean(x, y, eatenCellList)
	local nodeType = self.mapMo:getNode(x, y)
	local score = self:_getBeanScore(nodeType)

	if not score then
		return
	end

	self.score = self.score + score
	self.beanCount = self.beanCount + 1

	self.mapMo:setNode(x, y, AislingEnum.MapNodeType.Passage)
	table.insert(eatenCellList, {
		x = x,
		y = y,
		nodeType = nodeType
	})

	if nodeType == AislingEnum.MapNodeType.PowerBean then
		self:_enterEnergizedState()
	end
end

function AislingGameMo:_getBeanScore(nodeType)
	local levelCo = self.levelCo

	if not levelCo then
		return nil
	end

	if nodeType == AislingEnum.MapNodeType.Bean then
		return levelCo.pelletScore or 0
	elseif nodeType == AislingEnum.MapNodeType.PowerBean then
		return levelCo.powerPelletScore or 0
	end

	return nil
end

function AislingGameMo:_enterEnergizedState()
	local seconds = AislingHelper.getMilliSeconds(self.levelCo and self.levelCo.frightenedSeconds)

	if seconds <= 0 then
		logWarn(string.format("[AislingGameMo] frightenedSeconds配置非法, levelId:%s", tostring(self.levelCo and self.levelCo.id)))

		return
	end

	if self.playerState == AislingEnum.PlayerState.Normal then
		self._powerGrantedThisFrame = true
	end

	self._frightenedTimer = seconds
	self.playerState = AislingEnum.PlayerState.Energized

	self:_setGhostsFrightened(true)
end

function AislingGameMo:_updatePlayerState(dt)
	if self.playerState == AislingEnum.PlayerState.Normal then
		return
	end

	self._frightenedTimer = self._frightenedTimer - dt

	if self._frightenedTimer <= 0 then
		self._frightenedTimer = 0
		self.playerState = AislingEnum.PlayerState.Normal

		self:_setGhostsFrightened(false)

		return
	end

	local isGhostNearby = self:_isGhostInDevourRange()

	self.playerState = isGhostNearby and AislingEnum.PlayerState.Devour or AislingEnum.PlayerState.Energized
end

function AislingGameMo:_setGhostsFrightened(isFrightened)
	for _, ghostMo in ipairs(self.ghostMoList) do
		if not isFrightened or not ghostMo.isReborn then
			ghostMo:setFrightened(isFrightened)
		end
	end
end

function AislingGameMo:_isGhostInDevourRange()
	local playerMo = self.playerMo

	if not playerMo then
		return false
	end

	for _, ghostMo in ipairs(self.ghostMoList) do
		if not ghostMo.isReborn then
			local distance = AislingHelper.getGridDistance(playerMo.x, playerMo.y, ghostMo.x, ghostMo.y)

			if distance <= AislingEnum.DevourRange then
				return true
			end
		end
	end

	return false
end

function AislingGameMo:_tryReachExit(x, y)
	if not self:isExitOpened() then
		return false
	end

	local exitX, exitY = self:getExitCell()

	if exitX == nil or exitY == nil or x ~= exitX or y ~= exitY then
		return false
	end

	self._reachedExitThisFrame = true

	return true
end

function AislingGameMo:_updateGhosts(dt)
	local movedIndexList = {}

	for index, ghostMo in ipairs(self.ghostMoList) do
		if ghostMo.isReborn then
			local rebornFinished = ghostMo:updateReborn(dt)

			if rebornFinished then
				if self.playerState ~= AislingEnum.PlayerState.Normal then
					ghostMo:setFrightened(true)
				end

				if self:_checkCollision() then
					break
				end
			end
		else
			local stepCount = ghostMo:addMoveTime(dt)
			local moved = false

			for _ = 1, stepCount do
				if not self:_stepGhost(ghostMo) then
					break
				end

				moved = true

				if self:_checkCollision() then
					break
				end
			end

			if moved then
				table.insert(movedIndexList, index)
			end

			if self._contactGhostIndex then
				break
			end
		end
	end

	return movedIndexList
end

function AislingGameMo:_stepGhost(ghostMo)
	local direction = AislingGhostBrain.chooseDirection(ghostMo, self.mapMo, self.playerMo, self._tick, self.ghostMoList)

	if not direction then
		ghostMo:addBlockedTick()

		return false
	end

	ghostMo:resetBlockedTicks()

	local nx, ny = AislingHelper.getNextCell(ghostMo.x, ghostMo.y, direction, self.mapMo)

	ghostMo:setDirection(direction)
	ghostMo:setCell(nx, ny)
	ghostMo:addStepCount()

	return true
end

function AislingGameMo:_checkCollision()
	if self._contactGhostIndex then
		return true
	end

	local playerMo = self.playerMo

	if not playerMo then
		return false
	end

	local contactIndexList = {}

	for index, ghostMo in ipairs(self.ghostMoList) do
		if not ghostMo.isReborn and ghostMo.x == playerMo.x and ghostMo.y == playerMo.y then
			table.insert(contactIndexList, index)
		end
	end

	if #contactIndexList == 0 then
		return false
	end

	self._contactGhostIndex = contactIndexList[1]
	self._contactGhostEaten = self:_handleGhostContact(contactIndexList)

	return true
end

function AislingGameMo:_handleGhostContact(contactIndexList)
	if self.playerState ~= AislingEnum.PlayerState.Normal and not self._powerGrantedThisFrame then
		local ghostScore = self:_getGhostScore()
		local rebornSeconds = self:_getGhostRebornSeconds()

		for _, index in ipairs(contactIndexList) do
			self.score = self.score + ghostScore

			self.ghostMoList[index]:startReborn(rebornSeconds)
		end

		self._contactGhostEatenIndexList = contactIndexList

		return true
	end

	self:_loseLife()

	if self.lives <= 0 then
		self.state = AislingEnum.GameState.Caught
		self._caughtGhostIndex = contactIndexList[1]

		self:_clearEnergizedState()
	else
		local playerMo = self.playerMo

		if playerMo then
			self._hitCell = {
				x = playerMo.x,
				y = playerMo.y
			}
		end

		self:_resetActors()

		self.state = AislingEnum.GameState.Ready
	end

	return false
end

function AislingGameMo:_getGhostScore()
	local score = tonumber(self.levelCo and self.levelCo.ghostScore)

	return score or 0
end

function AislingGameMo:_getGhostRebornSeconds()
	return AislingHelper.getMilliSeconds(self.levelCo and self.levelCo.ghostRebornSeconds)
end

function AislingGameMo:_getPowerAlarmSeconds()
	return AislingHelper.getMilliSeconds(self.levelCo and self.levelCo.powerAlarm)
end

function AislingGameMo:_loseLife()
	self.lives = math.max(self.lives - 1, 0)
end

function AislingGameMo:_resetActors()
	local playerMo = self.playerMo

	if playerMo and self.mapMo then
		local entryX, entryY = self.mapMo:getEntryCell()

		playerMo:setCell(entryX, entryY)
		playerMo:setDirection(nil)
		playerMo:setNextDirection(nil)
		playerMo:resetMoveTimer()
	end

	for _, ghostMo in ipairs(self.ghostMoList) do
		ghostMo:resetState()
	end

	self:_clearEnergizedState()
end

function AislingGameMo:_clearEnergizedState()
	self.playerState = AislingEnum.PlayerState.Normal
	self._frightenedTimer = 0

	self:_setGhostsFrightened(false)
end

function AislingGameMo:getState()
	return self.state
end

function AislingGameMo:getPlayerState()
	return self.playerState
end

function AislingGameMo:isPowerAlarm()
	if self.state ~= AislingEnum.GameState.Playing then
		return false
	end

	if self.playerState == AislingEnum.PlayerState.Normal then
		return false
	end

	local alarmSeconds = self:_getPowerAlarmSeconds()

	return alarmSeconds > 0 and alarmSeconds > self._frightenedTimer
end

function AislingGameMo:getScore()
	return self.score
end

function AislingGameMo:getBeanCount()
	return self.beanCount
end

function AislingGameMo:getLives()
	return self.lives
end

function AislingGameMo:getMaxLives()
	return self.maxLives
end

function AislingGameMo:isExitOpened()
	local exitScore = self.levelCo and self.levelCo.exitScore or 0

	return exitScore <= self.score
end

function AislingGameMo:getExitCell()
	if not self.mapMo then
		return nil, nil
	end

	return self.mapMo:getExitCell()
end

function AislingGameMo:getEpisodeId()
	return self.episodeId
end

function AislingGameMo:getLevelCo()
	return self.levelCo
end

function AislingGameMo:getMapCo()
	return self.mapCo
end

function AislingGameMo:getMapMo()
	return self.mapMo
end

function AislingGameMo:getPlayerMo()
	return self.playerMo
end

function AislingGameMo:getGhostMoList()
	return self.ghostMoList
end

function AislingGameMo:getGhostMo(index)
	return self.ghostMoList[index]
end

function AislingGameMo:getCaughtGhostIndex()
	return self._caughtGhostIndex
end

function AislingGameMo:getHitCell()
	local hitCell = self._hitCell

	if not hitCell then
		return nil, nil
	end

	return hitCell.x, hitCell.y
end

function AislingGameMo:hasRebornGhost()
	for _, ghostMo in ipairs(self.ghostMoList) do
		if ghostMo.isReborn then
			return true
		end
	end

	return false
end

return AislingGameMo
