-- chunkname: @modules/logic/versionactivity4_2/aisling/config/AislingConfig.lua

module("modules.logic.versionactivity4_2.aisling.config.AislingConfig", package.seeall)

local AislingConfig = class("AislingConfig", BaseConfig)

function AislingConfig:reqConfigNames()
	return {
		"activity14214_const",
		"activity14214_level",
		"activity14214_ghost",
		"activity14214_map"
	}
end

function AislingConfig:onConfigLoaded(configName, configTable)
	if configName == "activity14214_const" then
		self._const = configTable
	elseif configName == "activity14214_level" then
		self._level = configTable
	elseif configName == "activity14214_ghost" then
		self._ghost = configTable
	elseif configName == "activity14214_map" then
		self._map = configTable
	end
end

function AislingConfig:getConstCo(id)
	if self._const then
		return self._const.configDict[id]
	end

	return nil
end

function AislingConfig:getConstValue(id, isNumber)
	local co = self:getConstCo(id)

	if not co then
		logError(string.format("AislingConfig 常量id:%s 配置不存在，请检查！", tostring(id)))

		return nil
	end

	return isNumber and tonumber(co.value) or co.value
end

function AislingConfig:getLevelCo(levelId)
	if self._level then
		return self._level.configDict[levelId]
	end

	return nil
end

function AislingConfig:getLevelCos()
	if self._level then
		return self._level.configList
	end

	return nil
end

function AislingConfig:getGhostCo(ghostId)
	if self._ghost then
		return self._ghost.configDict[ghostId]
	end

	return nil
end

function AislingConfig:getGhostCos()
	if self._ghost then
		return self._ghost.configList
	end

	return nil
end

function AislingConfig:getMapCo(mapId)
	if mapId and self._map then
		return self._map.configDict[mapId]
	end

	return nil
end

function AislingConfig:hasMapData(mapCo)
	return mapCo ~= nil and not string.nilorempty(mapCo.mapData)
end

function AislingConfig:getEpisodeConfig(episodeId)
	local actId = VersionActivity4_2Enum.ActivityId.Aisling

	return Activity220Config.instance:getEpisodeConfig(actId, episodeId)
end

function AislingConfig:getEpisodeConfigList()
	local actId = VersionActivity4_2Enum.ActivityId.Aisling

	return Activity220Config.instance:getEpisodeConfigList(actId)
end

function AislingConfig:getEpisodeIndex(episodeId)
	local actId = VersionActivity4_2Enum.ActivityId.Aisling

	return Activity220Config.instance:getEpisodeIndex(actId, episodeId)
end

function AislingConfig:getLevelCoByEpisodeId(episodeId)
	local episodeCo = self:getEpisodeConfig(episodeId)

	if not episodeCo or episodeCo.gameId == 0 then
		return nil
	end

	return self:getLevelCo(episodeCo.gameId)
end

AislingConfig.instance = AislingConfig.New()

return AislingConfig
