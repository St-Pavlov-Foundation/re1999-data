-- chunkname: @modules/configs/excel2json/lua_tac_url.lua

module("modules.configs.excel2json.lua_tac_url", package.seeall)

local lua_tac_url = {}
local fields = {
	urlTitle = 2,
	id = 1,
	urlDesc = 3
}
local primaryKey = {
	"id"
}
local mlStringKey = {
	urlTitle = 1,
	urlDesc = 2
}
local _configList, _configDict
local configPath = "configs.tac_url_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_tac_url, "configList", _configList)
	rawset(lua_tac_url, "configDict", _configDict)
end

setmetatable(lua_tac_url, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_tac_url.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_tac_url, "configList", nil)
	rawset(lua_tac_url, "configDict", nil)
end

return lua_tac_url
