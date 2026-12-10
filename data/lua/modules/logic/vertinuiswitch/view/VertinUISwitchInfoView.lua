-- chunkname: @modules/logic/vertinuiswitch/view/VertinUISwitchInfoView.lua

module("modules.logic.vertinuiswitch.view.VertinUISwitchInfoView", package.seeall)

local VertinUISwitchInfoView = class("VertinUISwitchInfoView", BaseView)

function VertinUISwitchInfoView:onInitView()
	self._btnclose = gohelper.findChildButtonWithAudio(self.viewGO, "right/#btn_close")

	local goSceneLogo = gohelper.findChild(self.viewGO, "right/#go_SceneLogo")

	if not gohelper.isNil(goSceneLogo) then
		self._simageSceneLogo = gohelper.getSingleImage(goSceneLogo)
		self._imageSceneLogo = goSceneLogo:GetComponent(typeof(UnityEngine.UI.Image))
	end

	self._txtSceneName = gohelper.findChildTextMesh(self.viewGO, "left/LayoutGroup/layout/#go_SceneName/#txt_SceneName")
	self._goTime = gohelper.findChild(self.viewGO, "left/LayoutGroup/layout/#go_Time")
	self._txtTime = gohelper.findChildTextMesh(self.viewGO, "left/LayoutGroup/layout/#go_Time/#txt_Time")
	self._txtSceneDescr = gohelper.findChildTextMesh(self.viewGO, "left/#txt_SceneDescr")
	self._btnequip = gohelper.findChildButtonWithAudio(self.viewGO, "right/#btn_equip")
	self._goUse = gohelper.findChild(self.viewGO, "right/#go_use")

	gohelper.setActive(self._btnequip, false)
	gohelper.setActive(self._goUse, false)

	local goStart = gohelper.findChild(self.viewGO, "right/start")

	if not gohelper.isNil(goStart) then
		gohelper.setActive(goStart, false)
	end

	self._goHideBtn = gohelper.findChild(self.viewGO, "left/LayoutGroup/#go_HideBtn")
	self._btnHide = gohelper.findChildButtonWithAudio(self.viewGO, "left/LayoutGroup/#go_HideBtn/#btn_Hide")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function VertinUISwitchInfoView:addEvents()
	self._btnclose:AddClickListener(self._btncloseOnClick, self)
	self._btnequip:AddClickListener(self._btnequipOnClick, self)

	if self._btnHide then
		self._btnHide:AddClickListener(self._btnHideOnClick, self)
	end
end

function VertinUISwitchInfoView:removeEvents()
	self._btnclose:RemoveClickListener()
	self._btnequip:RemoveClickListener()

	if self._btnHide then
		self._btnHide:RemoveClickListener()
	end
end

function VertinUISwitchInfoView:_btncloseOnClick()
	self:closeThis()
end

function VertinUISwitchInfoView:_editableInitView()
	self._showUI = true
	self._rootAnimator = self.viewGO:GetComponent("Animator")

	self:addEventCb(VertinUISwitchController.instance, VertinUISwitchEvent.PreviewSceneSwitchUIVisible, self._onSceneSwitchUIVisible, self)
	self:addEventCb(GameStateMgr.instance, GameStateEvent.OnTouchScreen, self._onTouchScreen, self)
end

function VertinUISwitchInfoView:_btnHideOnClick()
	if self._hideTime and Time.time - self._hideTime < 0.2 then
		return
	end

	self._hideTime = Time.time
	self._showUI = not self._showUI

	VertinUISwitchController.instance:dispatchEvent(VertinUISwitchEvent.PreviewSceneSwitchUIVisible, self._showUI)
end

function VertinUISwitchInfoView:_onSceneSwitchUIVisible(visible)
	if self._rootAnimator then
		self._rootAnimator:Play(visible and "open" or "close", 0, 0)
	end
end

function VertinUISwitchInfoView:_onTouchScreen()
	if not self._showUI then
		self:_btnHideOnClick()
	end
end

function VertinUISwitchInfoView:onUpdateParam()
	return
end

function VertinUISwitchInfoView:onOpen()
	self._styleId = self.viewParam and self.viewParam.styleId

	if self._simageSceneLogo then
		local useLogo07 = self.viewParam and (self.viewParam.isAcquisition or self.viewParam.fromMaterialTip)
		local logo = useLogo07 and "mainsceneswitch_logo07" or "mainsceneswitch_logo06"

		self._simageSceneLogo:LoadImage(ResUrl.getMainSceneSwitchLangIcon(logo), function()
			self._imageSceneLogo:SetNativeSize()
		end)
	end

	local mo = self._styleId and VertinUISwitchModel.instance:getStyleMoById(self._styleId)

	if not mo then
		return
	end

	local itemCo = mo:getItemConfig()

	if itemCo then
		self._txtSceneName.text = itemCo.name
	end

	self._txtSceneDescr.text = mo:getConfig().skinDesc or ""

	local obtainTime = mo:getObtainTime()

	self._txtTime.text = obtainTime or ""

	gohelper.setActive(self._goTime, not string.nilorempty(obtainTime))
	self:addEventCb(VertinUISwitchController.instance, VertinUISwitchEvent.UseVertinStyle, self._onUseVertinStyle, self)
	self:_updateBtnStatus()

	if not self.viewParam or not self.viewParam.noInfoEffect then
		if self._rootAnimator then
			self._rootAnimator:Play("info", 0, 0)
		end

		AudioMgr.instance:trigger(AudioEnum.MainSceneSkin.play_ui_main_get_scene)
	end
end

function VertinUISwitchInfoView:onClose()
	self:removeEventCb(VertinUISwitchController.instance, VertinUISwitchEvent.UseVertinStyle, self._onUseVertinStyle, self)

	if not self._showUI then
		self._showUI = true

		if self._rootAnimator then
			self._rootAnimator:Play("open", 0, 0)
		end
	end
end

function VertinUISwitchInfoView:_updateBtnStatus()
	local mo = self._styleId and VertinUISwitchModel.instance:getStyleMoById(self._styleId)

	if not mo or not mo:isUnlock() then
		gohelper.setActive(self._btnequip, false)
		gohelper.setActive(self._goUse, false)

		return
	end

	local isUse = mo:isUse()

	gohelper.setActive(self._btnequip, not isUse)
	gohelper.setActive(self._goUse, isUse)
end

function VertinUISwitchInfoView:_btnequipOnClick()
	VertinUISwitchModel.instance:useStyleId(self._styleId)
end

function VertinUISwitchInfoView:_onUseVertinStyle()
	self:_updateBtnStatus()
end

function VertinUISwitchInfoView:onDestroyView()
	if self._simageSceneLogo then
		self._simageSceneLogo:UnLoadImage()
	end

	self:removeEventCb(VertinUISwitchController.instance, VertinUISwitchEvent.PreviewSceneSwitchUIVisible, self._onSceneSwitchUIVisible, self)
	self:removeEventCb(GameStateMgr.instance, GameStateEvent.OnTouchScreen, self._onTouchScreen, self)
end

return VertinUISwitchInfoView
