-- chunkname: @modules/configs/excel2json/lua_playerinfo.lua

module("modules.configs.excel2json.lua_playerinfo", package.seeall)

local lua_playerinfo = {}
local fields = {
	splashRes = 4,
	heroineRes = 3,
	id = 1,
	size = 6,
	pos = 5,
	switchIcon = 2
}
local primaryKey = {
	"id"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.playerinfo_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_playerinfo, "configList", _configList)
	rawset(lua_playerinfo, "configDict", _configDict)
end

setmetatable(lua_playerinfo, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_playerinfo.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_playerinfo, "configList", nil)
	rawset(lua_playerinfo, "configDict", nil)
end

return lua_playerinfo
