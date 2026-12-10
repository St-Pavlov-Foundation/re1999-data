-- chunkname: @modules/configs/excel2json/lua_tac_unlock.lua

module("modules.configs.excel2json.lua_tac_unlock", package.seeall)

local lua_tac_unlock = {}
local fields = {
	unlockDifficulty = 5,
	unlockLevel = 4,
	type = 2,
	id = 1,
	targetId = 3,
	sort = 6
}
local primaryKey = {
	"id"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.tac_unlock_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_tac_unlock, "configList", _configList)
	rawset(lua_tac_unlock, "configDict", _configDict)
end

setmetatable(lua_tac_unlock, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_tac_unlock.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_tac_unlock, "configList", nil)
	rawset(lua_tac_unlock, "configDict", nil)
end

return lua_tac_unlock
