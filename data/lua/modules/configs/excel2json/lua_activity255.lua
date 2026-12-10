-- chunkname: @modules/configs/excel2json/lua_activity255.lua

module("modules.configs.excel2json.lua_activity255", package.seeall)

local lua_activity255 = {}
local fields = {
	activityId = 1,
	dailyGameCount = 2
}
local primaryKey = {
	"activityId"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.activity255_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_activity255, "configList", _configList)
	rawset(lua_activity255, "configDict", _configDict)
end

setmetatable(lua_activity255, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_activity255.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_activity255, "configList", nil)
	rawset(lua_activity255, "configDict", nil)
end

return lua_activity255
