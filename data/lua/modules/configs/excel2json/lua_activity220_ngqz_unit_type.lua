-- chunkname: @modules/configs/excel2json/lua_activity220_ngqz_unit_type.lua

module("modules.configs.excel2json.lua_activity220_ngqz_unit_type", package.seeall)

local lua_activity220_ngqz_unit_type = {}
local fields = {
	id = 1,
	resName = 3,
	type = 2
}
local primaryKey = {
	"id"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.activity220_ngqz_unit_type_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_activity220_ngqz_unit_type, "configList", _configList)
	rawset(lua_activity220_ngqz_unit_type, "configDict", _configDict)
end

setmetatable(lua_activity220_ngqz_unit_type, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_activity220_ngqz_unit_type.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_activity220_ngqz_unit_type, "configList", nil)
	rawset(lua_activity220_ngqz_unit_type, "configDict", nil)
end

return lua_activity220_ngqz_unit_type
