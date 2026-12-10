-- chunkname: @modules/configs/excel2json/lua_dlc_download_check.lua

module("modules.configs.excel2json.lua_dlc_download_check", package.seeall)

local lua_dlc_download_check = {}
local fields = {
	id = 1,
	dlcList = 3,
	episodeId = 2
}
local primaryKey = {
	"id"
}
local mlStringKey = {}
local _configList, _configDict
local configPath = "configs.dlc_download_check_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_dlc_download_check, "configList", _configList)
	rawset(lua_dlc_download_check, "configDict", _configDict)
end

setmetatable(lua_dlc_download_check, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_dlc_download_check.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_dlc_download_check, "configList", nil)
	rawset(lua_dlc_download_check, "configDict", nil)
end

return lua_dlc_download_check
