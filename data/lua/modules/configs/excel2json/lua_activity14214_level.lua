-- chunkname: @modules/configs/excel2json/lua_activity14214_level.lua

module("modules.configs.excel2json.lua_activity14214_level", package.seeall)

local lua_activity14214_level = {}
local fields = {
	powerPelletScore = 9,
	exitScore = 7,
	frightenedSeconds = 11,
	ghostRebornSeconds = 14,
	powerAlarm = 15,
	ghostScore = 10,
	preLevelId = 4,
	ghostStepSeconds = 13,
	pelletScore = 8,
	mapId = 5,
	playerStepSeconds = 12,
	initialLives = 6,
	id = 1,
	activityId = 2,
	order = 3
}
local primaryKey = {
	"id"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.activity14214_level_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_activity14214_level, "configList", _configList)
	rawset(lua_activity14214_level, "configDict", _configDict)
end

setmetatable(lua_activity14214_level, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_activity14214_level.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_activity14214_level, "configList", nil)
	rawset(lua_activity14214_level, "configDict", nil)
end

return lua_activity14214_level
