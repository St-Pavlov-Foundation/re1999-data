-- chunkname: @modules/configs/excel2json/lua_activity220_ngqz_task.lua

module("modules.configs.excel2json.lua_activity220_ngqz_task", package.seeall)

local lua_activity220_ngqz_task = {}
local fields = {
	maxprogress = 3,
	type = 2,
	desc = 4,
	taskId = 1
}
local primaryKey = {
	"taskId"
}
local mlStringKey = {
	desc = 1
}
local _configList, _configDict
local configPath = "configs.activity220_ngqz_task_config"

local function onConfigLoad()
	if _configList then
		return
	end

	local config = LuaUtil.requireConfig(configPath)

	_configList, _configDict = JsonToLuaParser.parse(config, fields, primaryKey, mlStringKey)

	rawset(lua_activity220_ngqz_task, "configList", _configList)
	rawset(lua_activity220_ngqz_task, "configDict", _configDict)
end

setmetatable(lua_activity220_ngqz_task, {
	__index = function(t, k)
		onConfigLoad()

		return rawget(t, k)
	end
})

function lua_activity220_ngqz_task.clearConfig()
	_configList, _configDict = nil

	LuaUtil.clearTable(configPath)
	rawset(lua_activity220_ngqz_task, "configList", nil)
	rawset(lua_activity220_ngqz_task, "configDict", nil)
end

return lua_activity220_ngqz_task
