-- chunkname: @modules/configs/excel2json/lua_activity251_task.lua

module("modules.configs.excel2json.lua_activity251_task", package.seeall)

local lua_activity251_task = {}
local fields = {
	endDay = 20,
	name = 6,
	sortId = 11,
	showSpecial = 18,
	canFinishDay = 17,
	startDay = 19,
	listenerType = 8,
	desc = 7,
	listenerParam = 9,
	openLimit = 14,
	maxProgress = 10,
	activityId = 2,
	jumpId = 15,
	isOnline = 3,
	prepose = 12,
	loopType = 4,
	elimination = 13,
	minType = 5,
	id = 1,
	bonus = 16
}
local primaryKey = {
	"id"
}
local mlStringKey = {
	name = 2,
	minType = 1,
	desc = 3
}
local _configList, _configDict
local configPath = "configs.activity251_task_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_activity251_task, "configList", _configList)
	rawset(lua_activity251_task, "configDict", _configDict)
end

setmetatable(lua_activity251_task, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_activity251_task.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_activity251_task, "configList", nil)
	rawset(lua_activity251_task, "configDict", nil)
end

return lua_activity251_task
