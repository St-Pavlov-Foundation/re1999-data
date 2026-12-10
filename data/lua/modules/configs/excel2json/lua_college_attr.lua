-- chunkname: @modules/configs/excel2json/lua_college_attr.lua

module("modules.configs.excel2json.lua_college_attr", package.seeall)

local lua_college_attr = {}
local fields = {
	min = 5,
	name = 2,
	init = 4,
	id = 1,
	icon = 3,
	max = 6
}
local primaryKey = {
	"id"
}
local mlStringKey = {
	name = 1
}
local _configList, _configDict
local configPath = "configs.college_attr_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_college_attr, "configList", _configList)
	rawset(lua_college_attr, "configDict", _configDict)
end

setmetatable(lua_college_attr, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_college_attr.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_college_attr, "configList", nil)
	rawset(lua_college_attr, "configDict", nil)
end

return lua_college_attr
