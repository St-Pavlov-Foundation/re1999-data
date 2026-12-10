-- chunkname: @modules/configs/excel2json/lua_dlc_ressplit.lua

module("modules.configs.excel2json.lua_dlc_ressplit", package.seeall)

local lua_dlc_ressplit = {}
local fields = {
	ignore = 9,
	packName = 1,
	videoPath = 8,
	audio = 5,
	guide = 4,
	folderPath = 6,
	path = 7,
	story = 2,
	desc = 11,
	chapter = 3,
	img = 10,
	name = 12,
	packGroup = 14,
	priority = 13
}
local primaryKey = {
	"packName"
}
local mlStringKey = {
	name = 2,
	desc = 1
}
local _configList, _configDict
local configPath = "configs.dlc_ressplit_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_dlc_ressplit, "configList", _configList)
	rawset(lua_dlc_ressplit, "configDict", _configDict)
end

setmetatable(lua_dlc_ressplit, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_dlc_ressplit.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_dlc_ressplit, "configList", nil)
	rawset(lua_dlc_ressplit, "configDict", nil)
end

return lua_dlc_ressplit
