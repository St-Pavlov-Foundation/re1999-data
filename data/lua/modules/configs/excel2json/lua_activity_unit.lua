-- chunkname: @modules/configs/excel2json/lua_activity_unit.lua

module("modules.configs.excel2json.lua_activity_unit", package.seeall)

local lua_activity_unit = {}
local fields = {
	id = 1,
	name = 2
}
local primaryKey = {
	"id"
}
local mlStringKey = {}

function lua_activity_unit.onLoad(json)
	lua_activity_unit.configList, lua_activity_unit.configDict = JsonToLuaParser.parse(json, fields, primaryKey, mlStringKey)
end

return lua_activity_unit
