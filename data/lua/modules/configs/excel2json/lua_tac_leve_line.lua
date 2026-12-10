-- chunkname: @modules/configs/excel2json/lua_tac_leve_line.lua

module("modules.configs.excel2json.lua_tac_leve_line", package.seeall)

local lua_tac_leve_line = {}
local fields = {
	earnCoin = 6,
	loseHP = 5,
	levelGroup = 4,
	levelType = 3,
	id = 1,
	node = 2,
	earnCoinFail = 7
}
local primaryKey = {
	"id",
	"node"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.tac_leve_line_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_tac_leve_line, "configList", _configList)
	rawset(lua_tac_leve_line, "configDict", _configDict)
end

setmetatable(lua_tac_leve_line, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_tac_leve_line.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_tac_leve_line, "configList", nil)
	rawset(lua_tac_leve_line, "configDict", nil)
end

return lua_tac_leve_line
