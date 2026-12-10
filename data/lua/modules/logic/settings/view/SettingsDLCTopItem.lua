-- chunkname: @modules/logic/settings/view/SettingsDLCTopItem.lua

module("modules.logic.settings.view.SettingsDLCTopItem", package.seeall)

local SettingsDLCTopItem = class("SettingsDLCTopItem", ListScrollCell)

function SettingsDLCTopItem:init(go)
	self._go = go
	self._goUnchoose = gohelper.findChild(self._go, "go_unselected")
	self._goChoose = gohelper.findChild(self._go, "go_selected")
	self._btn = gohelper.getClickWithAudio(self._go, AudioEnum.UI.UI_transverse_tabs_click)
	self._txtunchoose = gohelper.findChildText(self._go, "go_unselected/#txt_itemcn1")
	self._txtchoose = gohelper.findChildText(self._go, "go_selected/#txt_itemcn2")
end

function SettingsDLCTopItem:onSelect(isSelect)
	self._goUnchoose:SetActive(not isSelect)
	self._goChoose:SetActive(isSelect)
end

function SettingsDLCTopItem:onUpdateMO(mo)
	self._mo = mo
	self._txtunchoose.text = mo.name
	self._txtchoose.text = mo.name
end

function SettingsDLCTopItem:addEventListeners()
	self._btn:AddClickListener(self.OnClick, self)
end

function SettingsDLCTopItem:removeEventListeners()
	self._btn:RemoveClickListener()
end

function SettingsDLCTopItem:onDestroy()
	return
end

function SettingsDLCTopItem:OnClick()
	self._view:selectCell(self._index, true)
	SettingsController.instance:dispatchEvent(SettingsEvent.OnDLCBigTypeChange, self._index)
end

return SettingsDLCTopItem
