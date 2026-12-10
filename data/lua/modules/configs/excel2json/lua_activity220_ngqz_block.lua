-- chunkname: @modules/configs/excel2json/lua_activity220_ngqz_block.lua

module("modules.configs.excel2json.lua_activity220_ngqz_block", package.seeall)

local lua_activity220_ngqz_block = {}
local fields = {
	groupId = 2,
	mapId = 1,
	unitTypeId = 5,
	id = 3,
	pos = 4
}
local primaryKey = {
	"mapId",
	"groupId",
	"id"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.activity220_ngqz_block_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_activity220_ngqz_block, "configList", _configList)
	rawset(lua_activity220_ngqz_block, "configDict", _configDict)
end

setmetatable(lua_activity220_ngqz_block, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_activity220_ngqz_block.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_activity220_ngqz_block, "configList", nil)
	rawset(lua_activity220_ngqz_block, "configDict", nil)
end

return lua_activity220_ngqz_block
