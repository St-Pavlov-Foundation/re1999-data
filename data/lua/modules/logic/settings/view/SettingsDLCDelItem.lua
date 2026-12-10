-- chunkname: @modules/logic/settings/view/SettingsDLCDelItem.lua

module("modules.logic.settings.view.SettingsDLCDelItem", package.seeall)

local SettingsDLCDelItem = class("SettingsDLCDelItem", ListScrollCell)

function SettingsDLCDelItem:init(go)
	self._go = go
	self._txtdec = gohelper.findChildText(self._go, "#txt_desc")
	self._txtname = gohelper.findChildText(self._go, "#txt_name")
	self._txtsize = gohelper.findChildText(self._go, "type2/#txt_num")
	self._toggle = gohelper.findChildToggle(self._go, "right/#go_choose")
	self._image = gohelper.findChildSingleImage(self._go, "#image")
	self._toggle.isOn = false

	if self._editableInitView then
		self:_editableInitView()
	end
end

function SettingsDLCDelItem:addEventListeners()
	self._toggle:AddOnValueChanged(self._onToggleValueChanged, self)
end

function SettingsDLCDelItem:removeEventListeners()
	self._toggle:RemoveOnValueChanged()
end

function SettingsDLCDelItem:onUpdateMO(mo)
	self._mo = mo
	self._dlcType = self._mo:getDLCType()
	self._txtdec.text = mo:getDesc()
	self._txtname.text = mo:getName()
	self._txtsize.text = string.format("[%s]", HotUpdateMgr.fixSizeStr(mo:getTotalSize()))
	self._toggle.isOn = SettingsDLCDeleteListModel.instance:isSelectDel(self._dlcType)

	self._image:LoadImage(mo:getImgPath())
end

function SettingsDLCDelItem:_onToggleValueChanged()
	local isOn = self._toggle.isOn

	SettingsDLCDeleteListModel.instance:setSelectDel(self._dlcType, isOn)
	SettingsController.instance:dispatchEvent(SettingsEvent.OnChangeSelecetDeleteDLC, self._dlcType)
end

function SettingsDLCDelItem:onDestroy()
	return
end

return SettingsDLCDelItem
