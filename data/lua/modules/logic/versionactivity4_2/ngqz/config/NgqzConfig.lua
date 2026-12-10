-- chunkname: @modules/logic/versionactivity4_2/ngqz/config/NgqzConfig.lua

module("modules.logic.versionactivity4_2.ngqz.config.NgqzConfig", package.seeall)

local NgqzConfig = class("NgqzConfig", BaseConfig)

function NgqzConfig:reqConfigNames()
	return {
		"activity220_ngqz_game",
		"activity220_ngqz_map_block_group",
		"activity220_ngqz_block",
		"activity220_ngqz_unit_type",
		"activity220_ngqz_task"
	}
end

function NgqzConfig:onConfigLoaded(configName, configTable)
	if configName == "activity220_ngqz_map_block_group" then
		self:_parseMapBlockGroupConfig(configTable)
	elseif configName == "activity220_ngqz_block" then
		self:_parseBlockConfig(configTable)
	end
end

function NgqzConfig:_parseMapBlockGroupConfig(configTable)
	self._blockGroupPosCache = {}
	self._blockGroupByGameId = {}

	for _, co in ipairs(configTable.configList) do
		local gameId = co.mapId
		local cacheKey = gameId .. "_" .. co.blockId

		self._blockGroupPosCache[cacheKey] = string.splitToNumber(co.pos, "#")

		if not self._blockGroupByGameId[gameId] then
			self._blockGroupByGameId[gameId] = {}
		end

		table.insert(self._blockGroupByGameId[gameId], co)
	end
end

function NgqzConfig:_parseBlockConfig(configTable)
	self._blockSubCellsCache = {}
	self._playerStartCache = {}
	self._gameElementTypes = {}

	for _, co in ipairs(configTable.configList) do
		local gameId = co.mapId
		local cacheKey = gameId .. "_" .. co.groupId

		if not self._blockSubCellsCache[cacheKey] then
			self._blockSubCellsCache[cacheKey] = {}
		end

		local posCoords = string.splitToNumber(co.pos, "#")

		table.insert(self._blockSubCellsCache[cacheKey], {
			id = co.id,
			pos = posCoords,
			typeId = co.unitTypeId
		})

		local elementType = self:getElementType(co.unitTypeId)

		if elementType and elementType ~= 0 then
			local typeSet = self._gameElementTypes[gameId]

			if not typeSet then
				typeSet = {}
				self._gameElementTypes[gameId] = typeSet
			end

			typeSet[elementType] = true
		end

		if elementType == NgqzEnum.ElementType.Start then
			self._playerStartCache[gameId] = {
				groupId = co.groupId,
				pos = posCoords,
				unitId = co.unitTypeId
			}
		end
	end
end

function NgqzConfig:getGameData(activityId, gameId)
	return lua_activity220_ngqz_game.configDict[activityId] and lua_activity220_ngqz_game.configDict[activityId][gameId]
end

function NgqzConfig:getConstValue(id, isNumber)
	local config = lua_activity220_ngqz_const.configDict[id]

	if not config then
		logError("NgqzConfig 常量id: " .. tostring(id) .. " 配置不存在，请检查！")

		return nil
	end

	return isNumber and tonumber(config.value) or config.value
end

function NgqzConfig:getBlockGroupListByGameId(gameId)
	return self._blockGroupByGameId and self._blockGroupByGameId[gameId]
end

function NgqzConfig:getBoardSize(activityId, gameId)
	local co = self:getGameData(activityId, gameId)

	if not co or not co.boardSize or co.boardSize == "" then
		return nil
	end

	return string.splitToNumber(co.boardSize, "#")
end

function NgqzConfig:getPlayerStart(gameId)
	return self._playerStartCache and self._playerStartCache[gameId]
end

function NgqzConfig:getTaskIds(activityId, gameId)
	local co = self:getGameData(activityId, gameId)

	if not co or not co.taskId or co.taskId == "" then
		return nil
	end

	return string.splitToNumber(co.taskId, "#")
end

function NgqzConfig:getTaskData(taskId)
	return lua_activity220_ngqz_task.configDict[taskId]
end

function NgqzConfig:getBlockGroupPos(gameId, blockId)
	local cacheKey = gameId .. "_" .. blockId

	return self._blockGroupPosCache and self._blockGroupPosCache[cacheKey]
end

function NgqzConfig:getBlockGroupLock(gameId, blockId)
	local groupCo = lua_activity220_ngqz_map_block_group.configDict[gameId] and lua_activity220_ngqz_map_block_group.configDict[gameId][blockId]

	return groupCo and groupCo.lock or 0
end

function NgqzConfig:getBlockSubCells(gameId, groupId)
	local cacheKey = gameId .. "_" .. groupId

	return self._blockSubCellsCache and self._blockSubCellsCache[cacheKey]
end

function NgqzConfig:getBlockGroupConfig(gameId, blockId)
	return lua_activity220_ngqz_map_block_group.configDict[gameId] and lua_activity220_ngqz_map_block_group.configDict[gameId][blockId]
end

function NgqzConfig:isSmallCellPassable(gameId, groupId, smallX, smallY)
	local subCells = self:getBlockSubCells(gameId, groupId)

	if not subCells then
		return false
	end

	for _, cell in ipairs(subCells) do
		if cell.pos[1] == smallX and cell.pos[2] == smallY then
			local typeCo = lua_activity220_ngqz_unit_type.configDict[cell.typeId]
			local type = typeCo and typeCo.type

			if type ~= NgqzEnum.ElementType.Obstacle and type ~= NgqzEnum.ElementType.Key then
				return true
			end
		end
	end

	return false
end

function NgqzConfig:getElementResName(typeId)
	local unitTypeCo = lua_activity220_ngqz_unit_type.configDict[typeId]

	return unitTypeCo and unitTypeCo.resName or ""
end

function NgqzConfig:getElementType(typeId)
	local unitTypeCo = lua_activity220_ngqz_unit_type.configDict[typeId]

	return unitTypeCo and unitTypeCo.type or 0
end

function NgqzConfig:hasElementType(gameId, elementType)
	local typeSet = self._gameElementTypes and self._gameElementTypes[gameId]

	return typeSet ~= nil and typeSet[elementType] == true
end

function NgqzConfig:getEpisodeConfig(episodeId)
	local actId = NgqzController.instance:getActId()

	return Activity220Config.instance:getEpisodeConfig(actId, episodeId)
end

function NgqzConfig:getEpisodeConfigList()
	local actId = NgqzController.instance:getActId()

	return Activity220Config.instance:getEpisodeConfigList(actId)
end

function NgqzConfig:getEpisodeIndex(episodeId)
	local actId = NgqzController.instance:getActId()

	return Activity220Config.instance:getEpisodeIndex(actId, episodeId)
end

function NgqzConfig:getEpisodeIdByGameId(gameId)
	local actId = NgqzController.instance:getActId()
	local configList = Activity220Config.instance:getEpisodeConfigList(actId)

	for _, v in ipairs(configList) do
		if v.gameId == gameId then
			return v.episodeId
		end
	end
end

NgqzConfig.instance = NgqzConfig.New()

return NgqzConfig
