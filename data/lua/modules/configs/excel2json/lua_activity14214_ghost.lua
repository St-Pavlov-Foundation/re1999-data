-- chunkname: @modules/configs/excel2json/lua_activity14214_ghost.lua

module("modules.configs.excel2json.lua_activity14214_ghost", package.seeall)

local lua_activity14214_ghost = {}
local fields = {
	id = 1,
	name = 2,
	ambushDistance = 6,
	frightenedMode = 9,
	desc = 4,
	patrolSwitchSteps = 7,
	behaviorMode = 5,
	blockPointRate = 8,
	icon = 3
}
local primaryKey = {
	"id"
}
local mlStringKey = {
	desc = 2,
	name = 1
}
local _configList, _configDict
local configPath = "configs.activity14214_ghost_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_activity14214_ghost, "configList", _configList)
	rawset(lua_activity14214_ghost, "configDict", _configDict)
end

setmetatable(lua_activity14214_ghost, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_activity14214_ghost.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_activity14214_ghost, "configList", nil)
	rawset(lua_activity14214_ghost, "configDict", nil)
end

return lua_activity14214_ghost
