-- chunkname: @modules/configs/excel2json/lua_tac_talent_attr.lua

module("modules.configs.excel2json.lua_tac_talent_attr", package.seeall)

local lua_tac_talent_attr = {}
local fields = {
	attrIndex = 2,
	attrRange = 4,
	attrStep = 5,
	rarity = 6,
	id = 1,
	level = 3
}
local primaryKey = {
	"id"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.tac_talent_attr_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_tac_talent_attr, "configList", _configList)
	rawset(lua_tac_talent_attr, "configDict", _configDict)
end

setmetatable(lua_tac_talent_attr, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_tac_talent_attr.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_tac_talent_attr, "configList", nil)
	rawset(lua_tac_talent_attr, "configDict", nil)
end

return lua_tac_talent_attr
