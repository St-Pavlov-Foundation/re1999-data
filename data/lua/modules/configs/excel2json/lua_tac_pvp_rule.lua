-- chunkname: @modules/configs/excel2json/lua_tac_pvp_rule.lua

module("modules.configs.excel2json.lua_tac_pvp_rule", package.seeall)

local lua_tac_pvp_rule = {}
local fields = {
	winNum = 3,
	winstreakNum = 4,
	attackPower = 5,
	type = 2,
	id = 1,
	defensePower = 6
}
local primaryKey = {
	"id"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.tac_pvp_rule_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_tac_pvp_rule, "configList", _configList)
	rawset(lua_tac_pvp_rule, "configDict", _configDict)
end

setmetatable(lua_tac_pvp_rule, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_tac_pvp_rule.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_tac_pvp_rule, "configList", nil)
	rawset(lua_tac_pvp_rule, "configDict", nil)
end

return lua_tac_pvp_rule
