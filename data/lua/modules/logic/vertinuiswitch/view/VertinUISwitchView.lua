-- chunkname: @modules/logic/vertinuiswitch/view/VertinUISwitchView.lua

module("modules.logic.vertinuiswitch.view.VertinUISwitchView", package.seeall)

local VertinUISwitchView = class("VertinUISwitchView", BaseView)

function VertinUISwitchView:onInitView()
	self._simagebg = gohelper.findChildSingleImage(self.viewGO, "root/#simage_bg")
	self._goplayer = gohelper.findChild(self.viewGO, "root/#go_middle/#go_player")
	self._goleft = gohelper.findChild(self.viewGO, "root/#go_left")
	self._gobottom = gohelper.findChild(self.viewGO, "root/#go_bottom")
	self._goHideBtn = gohelper.findChild(self.viewGO, "root/#go_bottom/LayoutGroup/#go_HideBtn")
	self._btnHide = gohelper.findChildButtonWithAudio(self.viewGO, "root/#go_bottom/LayoutGroup/#go_HideBtn/#btn_Hide")
	self._goSceneName = gohelper.findChild(self.viewGO, "root/#go_bottom/LayoutGroup/layout/#go_SceneName")
	self._txtSceneName = gohelper.findChildText(self.viewGO, "root/#go_bottom/LayoutGroup/layout/#go_SceneName/#txt_SceneName")
	self._goTime = gohelper.findChild(self.viewGO, "root/#go_bottom/LayoutGroup/layout/#go_Time")
	self._txtTime = gohelper.findChildText(self.viewGO, "root/#go_bottom/LayoutGroup/layout/#go_Time/#txt_Time")
	self._txtSceneDescr = gohelper.findChildText(self.viewGO, "root/#go_bottom/#txt_SceneDescr")
	self._goright = gohelper.findChild(self.viewGO, "root/#go_right")
	self._scrollstyle = gohelper.findChildScrollRect(self.viewGO, "root/#go_right/#scroll_style")
	self._gostylestate = gohelper.findChild(self.viewGO, "root/#go_right/#go_stylestate")
	self._goselect = gohelper.findChild(self.viewGO, "root/#go_right/#go_stylestate/#go_select")
	self._goobtain = gohelper.findChild(self.viewGO, "root/#go_right/#go_stylestate/#go_obtain")
	self._golock = gohelper.findChild(self.viewGO, "root/#go_right/#go_stylestate/#go_lock")
	self._gouse = gohelper.findChild(self.viewGO, "root/#go_right/#go_stylestate/#go_use")
	self._btnShow = gohelper.findChildButtonWithAudio(self.viewGO, "root/#btn_show")

	if self._editableInitView then
		self:_editableInitView()
	end

	self:_applyPlayerViewTransform()
end

function VertinUISwitchView:addEvents()
	if self._btnHide then
		self._btnHide:AddClickListener(self._btnHideOnClick, self)
	end

	if self._btnShow then
		self._btnShow:AddClickListener(self._btnShowOnClick, self)
	end

	self._btnselect:AddClickListener(self.onClickSelect, self)
	self._btnobtain:AddClickListener(self.onClickObtain, self)
	self:_addEventCb()
end

function VertinUISwitchView:removeEvents()
	if self._btnHide then
		self._btnHide:RemoveClickListener()
	end

	if self._btnShow then
		self._btnShow:RemoveClickListener()
	end

	self._btnselect:RemoveClickListener()
	self._btnobtain:RemoveClickListener()
	self:_removeEventCb()
end

function VertinUISwitchView:_btnHideOnClick()
	if self._hideTime and Time.time - self._hideTime < 0.2 then
		return
	end

	self._hideTime = Time.time
	self._showUI = not self._showUI

	if self._btnShow then
		gohelper.setActive(self._btnShow, not self._showUI)
	end

	if self._animator then
		self._animator:Play(self._showUI and "open" or "close", 0, 0)
	end

	MainSceneSwitchController.instance:dispatchEvent(MainSceneSwitchEvent.SceneSwitchUIVisible, self._showUI)
end

function VertinUISwitchView:_btnShowOnClick()
	self:_btnHideOnClick()
end

function VertinUISwitchView:onClickSelect()
	VertinUISwitchModel.instance:useSelectStyleId()
end

function VertinUISwitchView:onClickObtain()
	local mo = VertinUISwitchModel.instance:getCurStyleMo()
	local co = mo and mo:getItemConfig()

	if co then
		MaterialTipController.instance:showMaterialInfo(MaterialEnum.MaterialType.Item, co.id)
	end
end

function VertinUISwitchView:_editableInitView()
	self._btnselect = SLFramework.UGUI.UIClickListener.Get(self._goselect.gameObject)
	self._btnobtain = SLFramework.UGUI.UIClickListener.Get(self._goobtain.gameObject)
	self._animator = self.viewGO:GetComponent(typeof(UnityEngine.Animator))
	self._showUI = true

	if self._btnShow then
		gohelper.setActive(self._btnShow, false)
	end
end

function VertinUISwitchView:onUpdateParam()
	return
end

function VertinUISwitchView:_applyPlayerViewTransform()
	if gohelper.isNil(self._goplayer) then
		return
	end

	local transform = self._goplayer.transform

	if not self._goplayerOriginPos then
		local pos = transform.anchoredPosition

		self._goplayerOriginPos = {
			x = pos.x,
			y = pos.y
		}
	end

	local scale = VertinUISwitchEnum.PlayerViewScale.Preview
	local offset = VertinUISwitchEnum.PlayerViewOffset.Preview

	transformhelper.setLocalScale(transform, scale, scale, 1)

	transform.anchoredPosition = Vector2(self._goplayerOriginPos.x + offset[1], self._goplayerOriginPos.y + offset[2])
end

function VertinUISwitchView:_addEventCb()
	self:addEventCb(VertinUISwitchController.instance, VertinUISwitchEvent.UseVertinStyle, self._onUseVertinStyle, self)
	self:addEventCb(VertinUISwitchController.instance, VertinUISwitchEvent.SelectVertinStyle, self._onSelectVertinStyle, self)
	self:addEventCb(VertinUISwitchController.instance, VertinUISwitchEvent.PlayJumpOpenAnim, self._onPlayJumpOpenAnim, self)
	self:addEventCb(BackpackController.instance, BackpackEvent.UpdateItemList, self._onUpdateItemList, self)
end

function VertinUISwitchView:_removeEventCb()
	self:removeEventCb(VertinUISwitchController.instance, VertinUISwitchEvent.UseVertinStyle, self._onUseVertinStyle, self)
	self:removeEventCb(VertinUISwitchController.instance, VertinUISwitchEvent.SelectVertinStyle, self._onSelectVertinStyle, self)
	self:removeEventCb(VertinUISwitchController.instance, VertinUISwitchEvent.PlayJumpOpenAnim, self._onPlayJumpOpenAnim, self)
	self:removeEventCb(BackpackController.instance, BackpackEvent.UpdateItemList, self._onUpdateItemList, self)
end

function VertinUISwitchView:_onPlayJumpOpenAnim()
	if self._animator then
		self._animator:Play("open", 0, 0)
	end
end

function VertinUISwitchView:_onUseVertinStyle(styleId)
	VertinUISwitchListModel.instance:onModelUpdate()
	self:_refreshBtn()
end

function VertinUISwitchView:_onSelectVertinStyle(styleId)
	if self._animator then
		self._animator:Play("swicth", 0, 0)
	end

	TaskDispatcher.cancelTask(self._delayRefreshStyle, self)
	TaskDispatcher.runDelay(self._delayRefreshStyle, self, VertinUISwitchEnum.SwitchAnimRefreshDelayTime)
end

function VertinUISwitchView:_delayRefreshStyle()
	if gohelper.isNil(self.viewGO) then
		return
	end

	self:_refreshStyle()
end

function VertinUISwitchView:_onUpdateItemList()
	VertinUISwitchListModel.instance:onModelUpdate()
	self:_refreshStyle()
end

function VertinUISwitchView:onOpen()
	VertinUISwitchModel.instance:initMo()
	self:_initClassify()
	self:_refreshStyle()

	if self._animator then
		self._animator:Play("open")
	end

	self:_cancelNewUnlockReddot()
end

function VertinUISwitchView:_initClassify()
	self._classifyItems = self:getUserDataTb_()
	self._styleClassify = {}

	for i, v in pairs(VertinUISwitchEnum.StyleClassifyInfo) do
		v.Classify = i

		table.insert(self._styleClassify, v)
		table.sort(self._styleClassify, self._sortClassify)
	end

	self._classifyIndex = VertinUISwitchEnum.StyleClassify.Skin

	for i, info in ipairs(self._styleClassify) do
		local item = self:_getClassifyItem(i)

		item.classify = info.Classify

		item:onUpdateMO(info.Classify, i)
		item:addBtnListeners(self._clickClassifyBtn, self)
		item:setTxt(luaLang(info.ClassifyTitle))
		item:onSelect(self._classifyIndex == info.Classify)
		item:showLine(i < #self._styleClassify)
	end
end

function VertinUISwitchView._sortClassify(x, y)
	return x.Sort < y.Sort
end

function VertinUISwitchView:_getClassifyItem(index)
	local item = self._classifyItems[index]

	if not item then
		local path = self.viewContainer:getSetting().otherRes[3]
		local childGO = self:getResInst(path, self._goleft, "classify" .. index)

		item = MonoHelper.addNoUpdateLuaComOnceToGo(childGO, MainSwitchClassifyItem)
		self._classifyItems[index] = item
	end

	return item
end

function VertinUISwitchView:_clickClassifyBtn(index)
	local classify = self._styleClassify[index].Classify

	if self._classifyIndex == classify then
		return
	end

	self._classifyIndex = classify

	for _, item in ipairs(self._classifyItems) do
		item:onSelect(self._classifyIndex == item.classify)
	end
end

function VertinUISwitchView:_refreshStyle()
	local mo = VertinUISwitchModel.instance:getCurStyleMo()
	local co = mo and mo:getItemConfig()

	if co then
		self._txtSceneName.text = co.name
	end

	self._txtSceneDescr.text = mo and mo:getConfig().skinDesc or ""
	self._txtTime.text = mo and mo:getObtainTime() or ""

	self:_refreshBtn()
end

function VertinUISwitchView:_refreshBtn()
	local mo = VertinUISwitchModel.instance:getCurStyleMo()

	if not mo then
		gohelper.setActive(self._gouse, false)
		gohelper.setActive(self._goobtain, false)
		gohelper.setActive(self._goselect, false)
		gohelper.setActive(self._golock, false)

		return
	end

	local isUse = mo:isUse()
	local isUnlock = mo:isUnlock()
	local isCanJump = mo:canJump()

	gohelper.setActive(self._gouse, isUse)
	gohelper.setActive(self._goobtain, not isUnlock and isCanJump)
	gohelper.setActive(self._goselect, isUnlock and not isUse)
	gohelper.setActive(self._golock, not isUnlock and not isCanJump)
end

function VertinUISwitchView:onClose()
	TaskDispatcher.cancelTask(self._delayRefreshStyle, self)

	self._showUI = true

	if self._btnShow then
		gohelper.setActive(self._btnShow, false)
	end
end

function VertinUISwitchView:onTabSwitchClose()
	TaskDispatcher.cancelTask(self._delayRefreshStyle, self)
end

function VertinUISwitchView:onTabSwitchOpen()
	if self._animator then
		self._animator:Play("open", 0, 0)
	end

	self:_cancelNewUnlockReddot()
end

function VertinUISwitchView:_cancelNewUnlockReddot()
	local mo = VertinUISwitchModel.instance:getCurStyleMo()

	if not VertinUISwitchModel.instance:isNewUnlockStyleMo(mo) then
		return
	end

	VertinUISwitchModel.instance:cancelNewUnlockStyleId(mo.id)
	VertinUISwitchController.instance:dispatchEvent(VertinUISwitchEvent.cancelReddot)
end

function VertinUISwitchView:onDestroyView()
	TaskDispatcher.cancelTask(self._delayRefreshStyle, self)
end

return VertinUISwitchView
