-- chunkname: @modules/configs/excel2json/lua_activity255_sort.lua

module("modules.configs.excel2json.lua_activity255_sort", package.seeall)

local lua_activity255_sort = {}
local fields = {
	finish = 5,
	start = 4,
	direction = 6,
	type = 3,
	id = 2,
	eventId = 1,
	length = 7
}
local primaryKey = {
	"eventId"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.activity255_sort_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_activity255_sort, "configList", _configList)
	rawset(lua_activity255_sort, "configDict", _configDict)
end

setmetatable(lua_activity255_sort, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_activity255_sort.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_activity255_sort, "configList", nil)
	rawset(lua_activity255_sort, "configDict", nil)
end

return lua_activity255_sort
