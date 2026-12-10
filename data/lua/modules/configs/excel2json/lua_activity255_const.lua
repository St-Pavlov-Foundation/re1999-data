-- chunkname: @modules/configs/excel2json/lua_activity255_const.lua

module("modules.configs.excel2json.lua_activity255_const", package.seeall)

local lua_activity255_const = {}
local fields = {
	id = 1,
	strValue = 2
}
local primaryKey = {
	"id"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.activity255_const_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_activity255_const, "configList", _configList)
	rawset(lua_activity255_const, "configDict", _configDict)
end

setmetatable(lua_activity255_const, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_activity255_const.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_activity255_const, "configList", nil)
	rawset(lua_activity255_const, "configDict", nil)
end

return lua_activity255_const
