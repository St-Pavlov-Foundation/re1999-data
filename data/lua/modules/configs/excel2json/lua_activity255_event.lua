-- chunkname: @modules/configs/excel2json/lua_activity255_event.lua

module("modules.configs.excel2json.lua_activity255_event", package.seeall)

local lua_activity255_event = {}
local fields = {
	id = 1,
	speed = 2
}
local primaryKey = {
	"id"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.activity255_event_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_activity255_event, "configList", _configList)
	rawset(lua_activity255_event, "configDict", _configDict)
end

setmetatable(lua_activity255_event, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_activity255_event.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_activity255_event, "configList", nil)
	rawset(lua_activity255_event, "configDict", nil)
end

return lua_activity255_event
