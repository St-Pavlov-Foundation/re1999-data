-- chunkname: @modules/configs/excel2json/lua_tac_ability.lua

module("modules.configs.excel2json.lua_tac_ability", package.seeall)

local lua_tac_ability = {}
local fields = {
	showOnActorCard = 5,
	name = 2,
	skill_desc = 3,
	type = 6,
	id = 1,
	skillIcon = 4
}
local primaryKey = {
	"id"
}
local mlStringKey = {
	skill_desc = 2,
	name = 1,
	type = 3
}
local _configList, _configDict
local configPath = "configs.tac_ability_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_tac_ability, "configList", _configList)
	rawset(lua_tac_ability, "configDict", _configDict)
end

setmetatable(lua_tac_ability, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_tac_ability.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_tac_ability, "configList", nil)
	rawset(lua_tac_ability, "configDict", nil)
end

return lua_tac_ability
