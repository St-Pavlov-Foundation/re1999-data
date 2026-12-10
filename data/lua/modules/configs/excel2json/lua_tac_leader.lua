-- chunkname: @modules/configs/excel2json/lua_tac_leader.lua

module("modules.configs.excel2json.lua_tac_leader", package.seeall)

local lua_tac_leader = {}
local fields = {
	abilityId = 3,
	name = 2,
	icon = 7,
	headIcon = 8,
	id = 1,
	skillshowType = 4,
	userDefine = 5,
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
local configPath = "configs.tac_leader_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_tac_leader, "configList", _configList)
	rawset(lua_tac_leader, "configDict", _configDict)
end

setmetatable(lua_tac_leader, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_tac_leader.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_tac_leader, "configList", nil)
	rawset(lua_tac_leader, "configDict", nil)
end

return lua_tac_leader
