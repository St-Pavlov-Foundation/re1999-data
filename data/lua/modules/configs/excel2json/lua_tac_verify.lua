-- chunkname: @modules/configs/excel2json/lua_tac_verify.lua

module("modules.configs.excel2json.lua_tac_verify", package.seeall)

local lua_tac_verify = {}
local fields = {
	id = 1,
	attrRange = 6,
	type = 3,
	minNum = 4,
	node = 2,
	maxNum = 5
}
local primaryKey = {
	"id"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.tac_verify_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_tac_verify, "configList", _configList)
	rawset(lua_tac_verify, "configDict", _configDict)
end

setmetatable(lua_tac_verify, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_tac_verify.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_tac_verify, "configList", nil)
	rawset(lua_tac_verify, "configDict", nil)
end

return lua_tac_verify
