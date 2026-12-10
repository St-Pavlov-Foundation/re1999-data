-- chunkname: @modules/configs/excel2json/lua_dialogue_text.lua

module("modules.configs.excel2json.lua_dialogue_text", package.seeall)

local lua_dialogue_text = {}
local fields = {
	condition = 3,
	weight = 5,
	id = 2,
	actId = 1,
	desc = 4
}
local primaryKey = {
	"actId",
	"id"
}
local mlStringKey = {
	desc = 1
}
local _configList, _configDict
local configPath = "configs.dialogue_text_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_dialogue_text, "configList", _configList)
	rawset(lua_dialogue_text, "configDict", _configDict)
end

setmetatable(lua_dialogue_text, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_dialogue_text.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_dialogue_text, "configList", nil)
	rawset(lua_dialogue_text, "configDict", nil)
end

return lua_dialogue_text
