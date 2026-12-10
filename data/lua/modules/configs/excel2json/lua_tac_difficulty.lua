-- chunkname: @modules/configs/excel2json/lua_tac_difficulty.lua

module("modules.configs.excel2json.lua_tac_difficulty", package.seeall)

local lua_tac_difficulty = {}
local fields = {
	overallEx = 9,
	initGold = 8,
	levelLine = 5,
	preDifficulty = 3,
	name = 2,
	posOffsetY = 7,
	isAllowSave = 4,
	overallCredit = 10,
	id = 1,
	icon = 6
}
local primaryKey = {
	"id"
}
local mlStringKey = {
	name = 1
}
local _configList, _configDict
local configPath = "configs.tac_difficulty_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_tac_difficulty, "configList", _configList)
	rawset(lua_tac_difficulty, "configDict", _configDict)
end

setmetatable(lua_tac_difficulty, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_tac_difficulty.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_tac_difficulty, "configList", nil)
	rawset(lua_tac_difficulty, "configDict", nil)
end

return lua_tac_difficulty
