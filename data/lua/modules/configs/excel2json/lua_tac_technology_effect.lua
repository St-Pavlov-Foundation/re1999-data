-- chunkname: @modules/configs/excel2json/lua_tac_technology_effect.lua

module("modules.configs.excel2json.lua_tac_technology_effect", package.seeall)

local lua_tac_technology_effect = {}
local fields = {
	attrPara = 8,
	quality = 4,
	name = 2,
	type = 3,
	desc = 7,
	isStack = 5,
	id = 1,
	icon = 9,
	armType = 6
}
local primaryKey = {
	"id"
}
local mlStringKey = {
	desc = 2,
	name = 1
}
local _configList, _configDict
local configPath = "configs.tac_technology_effect_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_tac_technology_effect, "configList", _configList)
	rawset(lua_tac_technology_effect, "configDict", _configDict)
end

setmetatable(lua_tac_technology_effect, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_tac_technology_effect.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_tac_technology_effect, "configList", nil)
	rawset(lua_tac_technology_effect, "configDict", nil)
end

return lua_tac_technology_effect
