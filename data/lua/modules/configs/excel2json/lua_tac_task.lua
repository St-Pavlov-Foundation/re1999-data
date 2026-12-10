-- chunkname: @modules/configs/excel2json/lua_tac_task.lua

module("modules.configs.excel2json.lua_tac_task", package.seeall)

local lua_tac_task = {}
local fields = {
	isOnline = 4,
	name = 6,
	listenerType = 9,
	type = 3,
	maxProgress = 11,
	desc = 7,
	listenerParam = 10,
	minType = 5,
	id = 1,
	icon = 8,
	activityId = 2,
	bonus = 12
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
local configPath = "configs.tac_task_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_tac_task, "configList", _configList)
	rawset(lua_tac_task, "configDict", _configDict)
end

setmetatable(lua_tac_task, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_tac_task.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_tac_task, "configList", nil)
	rawset(lua_tac_task, "configDict", nil)
end

return lua_tac_task
