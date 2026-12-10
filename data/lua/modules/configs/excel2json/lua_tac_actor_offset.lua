-- chunkname: @modules/configs/excel2json/lua_tac_actor_offset.lua

module("modules.configs.excel2json.lua_tac_actor_offset", package.seeall)

local lua_tac_actor_offset = {}
local fields = {
	uiOffset = 4,
	scale = 5,
	id = 1,
	offset = 3,
	level = 2
}
local primaryKey = {
	"id",
	"level"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.tac_actor_offset_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_tac_actor_offset, "configList", _configList)
	rawset(lua_tac_actor_offset, "configDict", _configDict)
end

setmetatable(lua_tac_actor_offset, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_tac_actor_offset.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_tac_actor_offset, "configList", nil)
	rawset(lua_tac_actor_offset, "configDict", nil)
end

return lua_tac_actor_offset
