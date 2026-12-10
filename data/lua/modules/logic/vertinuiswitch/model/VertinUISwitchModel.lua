-- chunkname: @modules/logic/vertinuiswitch/model/VertinUISwitchModel.lua

module("modules.logic.vertinuiswitch.model.VertinUISwitchModel", package.seeall)

local VertinUISwitchModel = class("VertinUISwitchModel", BaseModel)

function VertinUISwitchModel:onInit()
	self._styleMosList = nil
	self._defaultStyleId = nil
	self._curSelectStyleId = nil
end

function VertinUISwitchModel:reInit()
	self:onInit()
end

function VertinUISwitchModel:_getUseDefaultStyleId()
	if not self._defaultStyleId then
		local cos = VertinUISwitchConfig.instance:getSkinStyleCoList()

		for _, co in ipairs(cos) do
			if co.defaultUnlock then
				self._defaultStyleId = co.id

				break
			end
		end
	end

	return self._defaultStyleId
end

function VertinUISwitchModel:initMo()
	self._styleMosList = {}

	local cos = VertinUISwitchConfig.instance:getSkinStyleCoList()

	for _, co in ipairs(cos) do
		local mo = VertinStyleMo.New()

		mo:initMo(co)

		self._styleMosList[co.id] = mo

		if mo:isUse() then
			self:setSelectStyleId(mo.id)
		end
	end

	VertinUISwitchListModel.instance:setMoList()
end

function VertinUISwitchModel:getStyleMoById(id)
	if not self._styleMosList then
		self:initMo()
	end

	return self._styleMosList[id]
end

function VertinUISwitchModel:getStyleMoList()
	if not self._styleMosList then
		self:initMo()
	end

	local list = {}

	for _, mo in pairs(self._styleMosList) do
		table.insert(list, mo)
	end

	return list
end

function VertinUISwitchModel:getStyleMoByItemId(itemId)
	local styleCo = VertinUISwitchConfig.instance:getSkinStyleCoByItemId(itemId)

	if styleCo then
		return self:getStyleMoById(styleCo.id)
	end
end

function VertinUISwitchModel:getCurStyleMo()
	return self:getStyleMoById(self:getSelectStyleId())
end

function VertinUISwitchModel:onSelect(mo)
	self:setSelectStyleId(mo.id)
	VertinUISwitchListModel.instance:onSelect(mo.id, true)
	VertinUISwitchController.instance:dispatchEvent(VertinUISwitchEvent.SelectVertinStyle, mo.id)
end

function VertinUISwitchModel:getSelectStyleId()
	if not self._curSelectStyleId then
		self._curSelectStyleId = self:_getUseDefaultStyleId()
	end

	return self._curSelectStyleId
end

function VertinUISwitchModel:setSelectStyleId(id)
	self._curSelectStyleId = id
end

function VertinUISwitchModel:_getCurUseStyleId()
	local vertinSkinId = PlayerModel.instance:getPlayinfo().vertinSkinId

	if vertinSkinId and vertinSkinId ~= 0 then
		return vertinSkinId
	end

	return self:_getUseDefaultStyleId()
end

function VertinUISwitchModel:getUseStyleId()
	return self:_getCurUseStyleId()
end

function VertinUISwitchModel:useStyleId(styleId)
	if self:getUseStyleId() == styleId then
		return
	end

	local mo = self:getStyleMoById(styleId)
	local itemId = mo and not mo:isDefault() and mo:getConfig().itemId or 0

	PlayerRpc.instance:sendSetVertinSkinRequest(itemId)
end

function VertinUISwitchModel:useSelectStyleId()
	local styleId = self:getSelectStyleId()

	if styleId then
		self:useStyleId(styleId)
	end
end

function VertinUISwitchModel:isNewUnlockStyle()
	local newIds = self:getNewUnlockIds()

	return LuaUtil.tableNotEmpty(newIds)
end

function VertinUISwitchModel:getNewUnlockIds()
	local newUnlockIds = {}

	if not self._styleMosList then
		self:initMo()
	end

	for _, mo in pairs(self._styleMosList) do
		if not mo:isDefault() and mo:isUnlock() then
			local key = self:getUnlockPrefsKey(mo.id)
			local isNewUnlock = GameUtil.playerPrefsGetNumberByUserId(key, 0)

			if isNewUnlock == 0 then
				table.insert(newUnlockIds, mo.id)
			end
		end
	end

	return newUnlockIds
end

function VertinUISwitchModel:isNewUnlockStyleMo(mo)
	if not mo or mo:isDefault() or not mo:isUnlock() then
		return false
	end

	return GameUtil.playerPrefsGetNumberByUserId(self:getUnlockPrefsKey(mo.id), 0) == 0
end

function VertinUISwitchModel:cancelNewUnlockStyleId(styleId)
	GameUtil.playerPrefsSetNumberByUserId(self:getUnlockPrefsKey(styleId), 1)
end

function VertinUISwitchModel:getUnlockPrefsKey(styleId)
	return "VertinUISwitchModel_unlockPrefsKey_" .. styleId
end

VertinUISwitchModel.instance = VertinUISwitchModel.New()

return VertinUISwitchModel
