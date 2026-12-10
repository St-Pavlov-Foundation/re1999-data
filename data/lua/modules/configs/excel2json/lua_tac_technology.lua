-- chunkname: @modules/configs/excel2json/lua_tac_technology.lua

module("modules.configs.excel2json.lua_tac_technology", package.seeall)

local lua_tac_technology = {}
local fields = {
	cost = 2,
	totalExp = 4,
	copperWeight = 5,
	singleExp = 3,
	id = 1,
	goldWeight = 7,
	sliverWeight = 6,
	colorWeight = 8
}
local primaryKey = {
	"id"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.tac_technology_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_tac_technology, "configList", _configList)
	rawset(lua_tac_technology, "configDict", _configDict)
end

setmetatable(lua_tac_technology, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_tac_technology.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_tac_technology, "configList", nil)
	rawset(lua_tac_technology, "configDict", nil)
end

return lua_tac_technology
