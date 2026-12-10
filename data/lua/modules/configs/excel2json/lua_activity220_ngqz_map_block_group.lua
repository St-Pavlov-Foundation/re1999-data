-- chunkname: @modules/configs/excel2json/lua_activity220_ngqz_map_block_group.lua

module("modules.configs.excel2json.lua_activity220_ngqz_map_block_group", package.seeall)

local lua_activity220_ngqz_map_block_group = {}
local fields = {
	pos = 3,
	mapId = 1,
	blockId = 2,
	forward = 6,
	res = 5,
	lock = 4
}
local primaryKey = {
	"mapId",
	"blockId"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.activity220_ngqz_map_block_group_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_activity220_ngqz_map_block_group, "configList", _configList)
	rawset(lua_activity220_ngqz_map_block_group, "configDict", _configDict)
end

setmetatable(lua_activity220_ngqz_map_block_group, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_activity220_ngqz_map_block_group.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_activity220_ngqz_map_block_group, "configList", nil)
	rawset(lua_activity220_ngqz_map_block_group, "configDict", nil)
end

return lua_activity220_ngqz_map_block_group
