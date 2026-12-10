-- chunkname: @modules/configs/excel2json/lua_fight_sp_effect_ngqz.lua

module("modules.configs.excel2json.lua_fight_sp_effect_ngqz", package.seeall)

local lua_fight_sp_effect_ngqz = {}
local fields = {
	hangPoint = 4,
	effect = 3,
	type = 2,
	skinId = 1,
	audio = 5
}
local primaryKey = {
	"skinId",
	"type"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.fight_sp_effect_ngqz_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_fight_sp_effect_ngqz, "configList", _configList)
	rawset(lua_fight_sp_effect_ngqz, "configDict", _configDict)
end

setmetatable(lua_fight_sp_effect_ngqz, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_fight_sp_effect_ngqz.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_fight_sp_effect_ngqz, "configList", nil)
	rawset(lua_fight_sp_effect_ngqz, "configDict", nil)
end

return lua_fight_sp_effect_ngqz
