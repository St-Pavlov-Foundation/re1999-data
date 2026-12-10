-- chunkname: @modules/logic/vertinuiswitch/view/VertinUISwitchItem.lua

module("modules.logic.vertinuiswitch.view.VertinUISwitchItem", package.seeall)

local VertinUISwitchItem = class("VertinUISwitchItem", MainSceneSwitchItem)

function VertinUISwitchItem:onInitView()
	self._gonormal = gohelper.findChild(self.viewGO, "#go_normal")
	self._simageicon = gohelper.findChildSingleImage(self.viewGO, "#go_normal/#simage_icon")
	self._goLocked = gohelper.findChild(self.viewGO, "#go_normal/#go_Locked")
	self._goreddot = gohelper.findChild(self.viewGO, "#go_normal/#go_reddot")
	self._goTag = gohelper.findChild(self.viewGO, "#go_Tag")
	self._goselected = gohelper.findChild(self.viewGO, "#go_selected")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function VertinUISwitchItem:addEvents()
	return
end

function VertinUISwitchItem:removeEvents()
	return
end

function VertinUISwitchItem:initInternal(go, view)
	VertinUISwitchItem.super.initInternal(self, go, view)

	self.viewGO = go
	self._click = self._click or SLFramework.UGUI.UIClickListener.Get(self.viewGO)

	self._click:AddClickListener(self._onClick, self)
end

function VertinUISwitchItem:_editableAddEvents()
	return
end

function VertinUISwitchItem:_onClick()
	if self._isSelect then
		return
	end

	VertinUISwitchModel.instance:onSelect(self._mo)
	AudioMgr.instance:trigger(AudioEnum.MainSceneSkin.play_ui_main_switch_scene)

	if self._goreddot.activeSelf then
		VertinUISwitchModel.instance:cancelNewUnlockStyleId(self._mo.id)
		VertinUISwitchController.instance:dispatchEvent(VertinUISwitchEvent.cancelReddot)
		gohelper.setActive(self._goreddot, false)
	end
end

function VertinUISwitchItem:onUpdateMO(mo)
	self._mo = mo

	if mo then
		gohelper.setActive(self._goLocked, not mo:isUnlock())
		gohelper.setActive(self._goTag, mo:isUse())
		gohelper.setActive(self._goreddot, VertinUISwitchModel.instance:isNewUnlockStyleMo(mo))

		local co = mo:getConfig()
		local iconName = co.tabImage

		if string.nilorempty(iconName) then
			iconName = co.skinImage
		end

		self._simageicon:LoadImage(ResUrl.getMainSceneSwitchIcon(iconName))

		local isSelected = VertinUISwitchListModel.instance:getSelectMo() == mo

		self:onSelect(isSelected)
		ZProj.UGUIHelper.SetGrayscale(self._simageicon.gameObject, not mo:isUnlock())
	end
end

function VertinUISwitchItem:onSelect(isSelect)
	local oldSelected = self._isSelect

	self._isSelect = isSelect

	gohelper.setActive(self._goselected, isSelect)

	if oldSelected ~= nil and oldSelected ~= isSelect and self.viewGO.activeInHierarchy and self._animatorPlayer then
		self._animPlaying = true

		if isSelect then
			self._animatorPlayer:Play("select", self._onAnimDone, self)
		else
			self._animatorPlayer:Play("unselect", self._onAnimDone, self)
		end

		return
	end

	self:_onAnimDone()
end

return VertinUISwitchItem
