-- chunkname: @modules/logic/versionactivity4_2/library/config/V4a2_LibraryConfig.lua

module("modules.logic.versionactivity4_2.library.config.V4a2_LibraryConfig", package.seeall)

local V4a2_LibraryConfig = class("V4a2_LibraryConfig", BaseConfig)

function V4a2_LibraryConfig:reqConfigNames()
	return {
		"activity255_const",
		"activity255_event",
		"activity255_sort",
		"activity255_stage"
	}
end

function V4a2_LibraryConfig:onInit()
	return
end

function V4a2_LibraryConfig:onConfigLoaded(configName, configTable)
	if configName == "activity255_sort" then
		self:_initEvent()
	end
end

function V4a2_LibraryConfig:_initEvent()
	self._eventDict = {}

	for _, co in ipairs(lua_activity255_sort.configList) do
		if not self._eventDict[co.id] then
			self._eventDict[co.id] = {}
		end

		local type = co.type > 3 and V4a2_LibraryEnum.EventType.Special or V4a2_LibraryEnum.EventType.Normal

		if not self._eventDict[co.id][type] then
			self._eventDict[co.id][type] = {}
		end

		table.insert(self._eventDict[co.id][type], co)
	end
end

function V4a2_LibraryConfig:getLeveleventCos(level)
	return self._eventDict[level]
end

function V4a2_LibraryConfig:getActLevelCos(actId)
	return lua_activity255_stage.configDict[actId]
end

function V4a2_LibraryConfig:getConstValue(const, isNumber)
	local co = lua_activity255_const.configDict[const]

	if not co then
		logError("activity255_const not exist id:" .. const)

		return
	end

	local value = co.strValue

	if isNumber then
		return tonumber(value)
	end

	return value
end

V4a2_LibraryConfig.instance = V4a2_LibraryConfig.New()

return V4a2_LibraryConfig
