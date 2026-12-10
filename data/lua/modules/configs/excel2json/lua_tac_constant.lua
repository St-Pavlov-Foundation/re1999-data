-- chunkname: @modules/configs/excel2json/lua_tac_constant.lua

module("modules.configs.excel2json.lua_tac_constant", package.seeall)

local lua_tac_constant = {}
local fields = {
	id = 1,
	value = 2
}
local primaryKey = {
	"id"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.tac_constant_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_tac_constant, "configList", _configList)
	rawset(lua_tac_constant, "configDict", _configDict)
end

setmetatable(lua_tac_constant, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_tac_constant.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_tac_constant, "configList", nil)
	rawset(lua_tac_constant, "configDict", nil)
end

return lua_tac_constant
