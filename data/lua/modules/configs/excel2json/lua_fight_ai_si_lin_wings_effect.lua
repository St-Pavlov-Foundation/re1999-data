-- chunkname: @modules/configs/excel2json/lua_fight_ai_si_lin_wings_effect.lua

module("modules.configs.excel2json.lua_fight_ai_si_lin_wings_effect", package.seeall)

local lua_fight_ai_si_lin_wings_effect = {}
local fields = {
	path = 4,
	loopAniName = 9,
	buffId = 2,
	audio = 8,
	aniName = 7,
	aniPath = 6,
	hangPoint = 5,
	id = 1,
	closeAudio = 11,
	closeAniName = 10,
	layer = 3
}
local primaryKey = {
	"id",
	"buffId",
	"layer"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.fight_ai_si_lin_wings_effect_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_fight_ai_si_lin_wings_effect, "configList", _configList)
	rawset(lua_fight_ai_si_lin_wings_effect, "configDict", _configDict)
end

setmetatable(lua_fight_ai_si_lin_wings_effect, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_fight_ai_si_lin_wings_effect.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_fight_ai_si_lin_wings_effect, "configList", nil)
	rawset(lua_fight_ai_si_lin_wings_effect, "configDict", nil)
end

return lua_fight_ai_si_lin_wings_effect
