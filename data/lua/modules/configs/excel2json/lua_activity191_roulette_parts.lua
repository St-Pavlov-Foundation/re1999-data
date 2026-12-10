-- chunkname: @modules/configs/excel2json/lua_activity191_roulette_parts.lua

module("modules.configs.excel2json.lua_activity191_roulette_parts", package.seeall)

local lua_activity191_roulette_parts = {}
local fields = {
	cost = 10,
	name = 6,
	tag = 5,
	disassemble = 8,
	id = 1,
	price = 9,
	type = 3,
	desc = 7,
	path = 12,
	res = 13,
	params = 11,
	color = 4,
	activityId = 2
}
local primaryKey = {
	"id"
}
local mlStringKey = {
	desc = 2,
	name = 1
}
local _configList, _configDict
local configPath = "configs.activity191_roulette_parts_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_activity191_roulette_parts, "configList", _configList)
	rawset(lua_activity191_roulette_parts, "configDict", _configDict)
end

setmetatable(lua_activity191_roulette_parts, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_activity191_roulette_parts.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_activity191_roulette_parts, "configList", nil)
	rawset(lua_activity191_roulette_parts, "configDict", nil)
end

return lua_activity191_roulette_parts
