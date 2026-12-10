-- chunkname: @modules/configs/excel2json/lua_dlc_download.lua

module("modules.configs.excel2json.lua_dlc_download", package.seeall)

local lua_dlc_download = {}
local fields = {
	id = 1,
	name = 2,
	dlcList = 3
}
local primaryKey = {
	"id"
}
local mlStringKey = {
	name = 1
}
local _configList, _configDict
local configPath = "configs.dlc_download_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_dlc_download, "configList", _configList)
	rawset(lua_dlc_download, "configDict", _configDict)
end

setmetatable(lua_dlc_download, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_dlc_download.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_dlc_download, "configList", nil)
	rawset(lua_dlc_download, "configDict", nil)
end

return lua_dlc_download
