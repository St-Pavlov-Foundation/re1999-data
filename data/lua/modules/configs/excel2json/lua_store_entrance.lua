-- chunkname: @modules/configs/excel2json/lua_store_entrance.lua

module("modules.configs.excel2json.lua_store_entrance", package.seeall)

local lua_store_entrance = {}
local fields = {
	openHideId = 15,
	openTime = 12,
	belongSecondTab = 3,
	nameEn = 5,
	prefab = 6,
	name = 4,
	belongFirstTab = 2,
	openId = 10,
	endTime = 13,
	icon = 7,
	activityId = 11,
	order = 8,
	toprecommend = 16,
	skindiscount = 17,
	id = 1,
	showCost = 9,
	storeId = 14
}
local primaryKey = {
	"id"
}
local mlStringKey = {
	name = 1
}
local _configList, _configDict
local configPath = "configs.store_entrance_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_store_entrance, "configList", _configList)
	rawset(lua_store_entrance, "configDict", _configDict)
end

setmetatable(lua_store_entrance, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_store_entrance.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_store_entrance, "configList", nil)
	rawset(lua_store_entrance, "configDict", nil)
end

return lua_store_entrance
