-- chunkname: @modules/logic/vertinuiswitch/config/VertinUISwitchConfig.lua

module("modules.logic.vertinuiswitch.config.VertinUISwitchConfig", package.seeall)

local VertinUISwitchConfig = class("VertinUISwitchConfig", BaseConfig)

function VertinUISwitchConfig:onInit()
	self._player_skin_style = nil
	self._itemStyleCos = nil
end

function VertinUISwitchConfig:reInit()
	self:onInit()
end

function VertinUISwitchConfig:onConfigLoaded(configName, configTable)
	if configName == "player_skin_style" then
		self._player_skin_style = configTable

		self:_initSkinStyleConfig()
	end
end

function VertinUISwitchConfig:_initSkinStyleConfig()
	self._itemStyleCos = {}

	for _, config in ipairs(self._player_skin_style.configList) do
		self._itemStyleCos[config.itemId] = config
	end
end

function VertinUISwitchConfig:reqConfigNames()
	return {
		"player_skin_style"
	}
end

function VertinUISwitchConfig:getSkinStyleCoList()
	return self._player_skin_style and self._player_skin_style.configList or {}
end

function VertinUISwitchConfig:getSkinStyleCoById(id)
	return self._player_skin_style and self._player_skin_style.configDict[id]
end

function VertinUISwitchConfig:getSkinStyleCoByItemId(itemId)
	return self._itemStyleCos and self._itemStyleCos[itemId]
end

VertinUISwitchConfig.instance = VertinUISwitchConfig.New()

return VertinUISwitchConfig
