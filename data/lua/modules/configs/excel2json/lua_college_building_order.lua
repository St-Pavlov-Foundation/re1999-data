-- chunkname: @modules/configs/excel2json/lua_college_building_order.lua

module("modules.configs.excel2json.lua_college_building_order", package.seeall)

local lua_college_building_order = {}
local fields = {
	reward = 8,
	rarity = 7,
	finishRound = 4,
	name = 2,
	expiredRound = 9,
	num = 5,
	desc = 3,
	conditions = 6,
	id = 1
}
local primaryKey = {
	"id"
}
local mlStringKey = {
	desc = 2,
	name = 1
}
local _configList, _configDict
local configPath = "configs.college_building_order_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_college_building_order, "configList", _configList)
	rawset(lua_college_building_order, "configDict", _configDict)
end

setmetatable(lua_college_building_order, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_college_building_order.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_college_building_order, "configList", nil)
	rawset(lua_college_building_order, "configDict", nil)
end

return lua_college_building_order
