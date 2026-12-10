-- chunkname: @modules/configs/excel2json/lua_college_building_order_condition.lua

module("modules.configs.excel2json.lua_college_building_order_condition", package.seeall)

local lua_college_building_order_condition = {}
local fields = {
	id = 1,
	name = 3,
	param = 4,
	desc = 2
}
local primaryKey = {
	"id"
}
local mlStringKey = {
	desc = 1
}
local _configList, _configDict
local configPath = "configs.college_building_order_condition_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_college_building_order_condition, "configList", _configList)
	rawset(lua_college_building_order_condition, "configDict", _configDict)
end

setmetatable(lua_college_building_order_condition, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_college_building_order_condition.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_college_building_order_condition, "configList", nil)
	rawset(lua_college_building_order_condition, "configDict", nil)
end

return lua_college_building_order_condition
