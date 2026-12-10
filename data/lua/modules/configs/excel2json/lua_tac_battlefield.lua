-- chunkname: @modules/configs/excel2json/lua_tac_battlefield.lua

module("modules.configs.excel2json.lua_tac_battlefield", package.seeall)

local lua_tac_battlefield = {}
local fields = {
	cost = 2,
	id = 1,
	capacity = 3
}
local primaryKey = {
	"id"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.tac_battlefield_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_tac_battlefield, "configList", _configList)
	rawset(lua_tac_battlefield, "configDict", _configDict)
end

setmetatable(lua_tac_battlefield, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_tac_battlefield.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_tac_battlefield, "configList", nil)
	rawset(lua_tac_battlefield, "configDict", nil)
end

return lua_tac_battlefield
