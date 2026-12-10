-- chunkname: @modules/configs/excel2json/lua_activity255_stage.lua

module("modules.configs.excel2json.lua_activity255_stage", package.seeall)

local lua_activity255_stage = {}
local fields = {
	openDay = 4,
	bonus = 6,
	preId = 3,
	res_video = 7,
	levelName = 8,
	levelPic = 10,
	mapAnchorX = 12,
	dragLimit = 13,
	speed = 9,
	id = 2,
	duration = 11,
	activityId = 1,
	level = 5
}
local primaryKey = {
	"activityId",
	"id"
}
local mlStringKey = {
	levelName = 1
}
local _configList, _configDict
local configPath = "configs.activity255_stage_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_activity255_stage, "configList", _configList)
	rawset(lua_activity255_stage, "configDict", _configDict)
end

setmetatable(lua_activity255_stage, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_activity255_stage.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_activity255_stage, "configList", nil)
	rawset(lua_activity255_stage, "configDict", nil)
end

return lua_activity255_stage
