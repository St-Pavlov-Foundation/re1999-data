-- chunkname: @modules/configs/excel2json/lua_tac_actor.lua

module("modules.configs.excel2json.lua_tac_actor", package.seeall)

local lua_tac_actor = {}
local fields = {
	name = 2,
	abilitys = 6,
	gridY = 11,
	type = 4,
	hangScale = 8,
	gridX = 10,
	offsetX = 13,
	desc = 3,
	tag = 12,
	res = 7,
	behavoirTree = 5,
	offsetY = 14,
	id = 1,
	icon = 9
}
local primaryKey = {
	"id"
}
local mlStringKey = {
	desc = 2,
	name = 1
}
local _configList, _configDict
local configPath = "configs.tac_actor_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_tac_actor, "configList", _configList)
	rawset(lua_tac_actor, "configDict", _configDict)
end

setmetatable(lua_tac_actor, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_tac_actor.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_tac_actor, "configList", nil)
	rawset(lua_tac_actor, "configDict", nil)
end

return lua_tac_actor
