-- chunkname: @modules/configs/excel2json/lua_hero_story_mode_v4a2_bonus.lua

module("modules.configs.excel2json.lua_hero_story_mode_v4a2_bonus", package.seeall)

local lua_hero_story_mode_v4a2_bonus = {}
local fields = {
	picRes = 2,
	baseId = 5,
	picDesc = 4,
	id = 1,
	picName = 3
}
local primaryKey = {
	"id"
}
local mlStringKey = {
	picName = 1,
	picDesc = 2
}
local _configList, _configDict
local configPath = "configs.hero_story_mode_v4a2_bonus_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_hero_story_mode_v4a2_bonus, "configList", _configList)
	rawset(lua_hero_story_mode_v4a2_bonus, "configDict", _configDict)
end

setmetatable(lua_hero_story_mode_v4a2_bonus, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_hero_story_mode_v4a2_bonus.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_hero_story_mode_v4a2_bonus, "configList", nil)
	rawset(lua_hero_story_mode_v4a2_bonus, "configDict", nil)
end

return lua_hero_story_mode_v4a2_bonus
