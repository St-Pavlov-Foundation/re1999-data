-- chunkname: @modules/configs/excel2json/lua_player_skin_style.lua

module("modules.configs.excel2json.lua_player_skin_style", package.seeall)

local lua_player_skin_style = {}
local fields = {
	itemId = 3,
	skinDesc = 5,
	skillPreviewRoll = 11,
	tunePreviewRoll = 9,
	skillPreviewPic = 10,
	tabImage = 6,
	skinName = 4,
	id = 1,
	tunePreviewPic = 8,
	skinImage = 7,
	defaultUnlock = 2
}
local primaryKey = {
	"id"
}
local mlStringKey = {
	skinDesc = 2,
	skinName = 1
}
local _configList, _configDict
local configPath = "configs.player_skin_style_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_player_skin_style, "configList", _configList)
	rawset(lua_player_skin_style, "configDict", _configDict)
end

setmetatable(lua_player_skin_style, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_player_skin_style.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_player_skin_style, "configList", nil)
	rawset(lua_player_skin_style, "configDict", nil)
end

return lua_player_skin_style
