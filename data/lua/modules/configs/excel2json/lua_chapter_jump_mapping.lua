-- chunkname: @modules/configs/excel2json/lua_chapter_jump_mapping.lua

module("modules.configs.excel2json.lua_chapter_jump_mapping", package.seeall)

local lua_chapter_jump_mapping = {}
local fields = {
	id = 1,
	jumpId = 2
}
local primaryKey = {
	"id"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.chapter_jump_mapping_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_chapter_jump_mapping, "configList", _configList)
	rawset(lua_chapter_jump_mapping, "configDict", _configDict)
end

setmetatable(lua_chapter_jump_mapping, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_chapter_jump_mapping.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_chapter_jump_mapping, "configList", nil)
	rawset(lua_chapter_jump_mapping, "configDict", nil)
end

return lua_chapter_jump_mapping
