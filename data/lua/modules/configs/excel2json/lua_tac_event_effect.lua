-- chunkname: @modules/configs/excel2json/lua_tac_event_effect.lua

module("modules.configs.excel2json.lua_tac_event_effect", package.seeall)

local lua_tac_event_effect = {}
local fields = {
	id = 1,
	name = 2,
	quality = 5,
	type = 3,
	group = 4,
	icon = 7,
	desc = 6
}
local primaryKey = {
	"id"
}
local mlStringKey = {
	desc = 2,
	name = 1
}
local _configList, _configDict
local configPath = "configs.tac_event_effect_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_tac_event_effect, "configList", _configList)
	rawset(lua_tac_event_effect, "configDict", _configDict)
end

setmetatable(lua_tac_event_effect, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_tac_event_effect.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_tac_event_effect, "configList", nil)
	rawset(lua_tac_event_effect, "configDict", nil)
end

return lua_tac_event_effect
