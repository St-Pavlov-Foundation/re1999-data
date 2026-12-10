-- chunkname: @modules/configs/excel2json/lua_tac_actor_attr.lua

module("modules.configs.excel2json.lua_tac_actor_attr", package.seeall)

local lua_tac_actor_attr = {}
local fields = {
	defense = 6,
	name = 2,
	collision_volume = 12,
	type = 3,
	attack_range = 10,
	attack_speed = 9,
	attack_frequency = 8,
	id = 1,
	move_speed = 11,
	attack = 5,
	cd = 13,
	max_hp = 7,
	size = 15,
	star = 4,
	mass = 14
}
local primaryKey = {
	"id"
}
local mlStringKey = {
	name = 1
}
local _configList, _configDict
local configPath = "configs.tac_actor_attr_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_tac_actor_attr, "configList", _configList)
	rawset(lua_tac_actor_attr, "configDict", _configDict)
end

setmetatable(lua_tac_actor_attr, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_tac_actor_attr.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_tac_actor_attr, "configList", nil)
	rawset(lua_tac_actor_attr, "configDict", nil)
end

return lua_tac_actor_attr
