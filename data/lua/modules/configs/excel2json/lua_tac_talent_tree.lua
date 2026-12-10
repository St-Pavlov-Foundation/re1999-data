-- chunkname: @modules/configs/excel2json/lua_tac_talent_tree.lua

module("modules.configs.excel2json.lua_tac_talent_tree", package.seeall)

local lua_tac_talent_tree = {}
local fields = {
	attrWeights = 5,
	attrType = 4,
	slotId = 3,
	attrRecommend = 6,
	id = 1,
	armsType = 2
}
local primaryKey = {
	"id"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.tac_talent_tree_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_tac_talent_tree, "configList", _configList)
	rawset(lua_tac_talent_tree, "configDict", _configDict)
end

setmetatable(lua_tac_talent_tree, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_tac_talent_tree.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_tac_talent_tree, "configList", nil)
	rawset(lua_tac_talent_tree, "configDict", nil)
end

return lua_tac_talent_tree
