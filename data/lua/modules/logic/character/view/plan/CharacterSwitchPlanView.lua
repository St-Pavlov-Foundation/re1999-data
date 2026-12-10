-- chunkname: @modules/logic/character/view/plan/CharacterSwitchPlanView.lua

module("modules.logic.character.view.plan.CharacterSwitchPlanView", package.seeall)

local CharacterSwitchPlanView = class("CharacterSwitchPlanView", BaseView)

function CharacterSwitchPlanView:onInitView()
	self._txtplanname = gohelper.findChildText(self.viewGO, "right/sort/#txt_name")
	self._goplan = gohelper.findChild(self.viewGO, "right/#go_plan")
	self._goplanContent = gohelper.findChild(self.viewGO, "right/#go_plan/plan/Viewport/Content")
	self._goplanitem = gohelper.findChild(self.viewGO, "right/#go_plan/plan/Viewport/Content/#go_planitem")
	self._goherogrid = gohelper.findChild(self.viewGO, "right/#go_plan/plan/Viewport/Content/random")
	self._goherogridicon = gohelper.findChild(self.viewGO, "right/#go_plan/plan/Viewport/Content/random/icon")
	self._gorandomallselect = gohelper.findChild(self.viewGO, "right/#go_plan/plan/Viewport/Content/random/go_select")
	self._txtrandomall = gohelper.findChildText(self.viewGO, "right/#go_plan/plan/Viewport/Content/random/txt_tips")
	self._btnrandomall = gohelper.findChildButtonWithAudio(self.viewGO, "right/#go_plan/plan/Viewport/Content/random/btn_click")
	self._btntrustrank = gohelper.findChildButtonWithAudio(self.viewGO, "right/#go_plan/editor/btn/#btn_trustrank")
	self._btnrarerank = gohelper.findChildButtonWithAudio(self.viewGO, "right/#go_plan/editor/btn/#btn_rarerank")
	self._txtplanname = gohelper.findChildText(self.viewGO, "right/#go_plan/editor/#txt_name")
	self._goplanshow = gohelper.findChild(self.viewGO, "right/#go_plan/plan")
	self._goplaneditor = gohelper.findChild(self.viewGO, "right/#go_plan/editor")
	self._scrollcard = gohelper.findChildScrollRect(self.viewGO, "right/#go_plan/editor/#scroll_card")
	self._gobtn = gohelper.findChild(self.viewGO, "left/#go_btn")
	self._btnall = gohelper.findChildButtonWithAudio(self.viewGO, "left/#go_btn/#btn_all/#btn_click")
	self._btnclear = gohelper.findChildButtonWithAudio(self.viewGO, "left/#go_btn/#btn_cancel/#btn_click")
	self._btncancel = gohelper.findChildButtonWithAudio(self.viewGO, "right/start/plan/#btn_cancel")
	self._btnsave = gohelper.findChildButtonWithAudio(self.viewGO, "right/start/plan/#btn_save")
	self._btnsavegrey = gohelper.findChildButtonWithAudio(self.viewGO, "right/start/plan/#btn_savegrey")
	self._goheroroot = gohelper.findChild(self.viewGO, "right/mask")
	self._gosort = gohelper.findChild(self.viewGO, "right/sort")
	self._gonormalbtn = gohelper.findChild(self.viewGO, "right/start/normal")
	self._goplanbtn = gohelper.findChild(self.viewGO, "right/start/plan")
	self._btnplanchange = gohelper.findChildButtonWithAudio(self.viewGO, "right/start/plan/#btn_change")
	self._goplanshowing = gohelper.findChild(self.viewGO, "right/start/plan/#go_showing")
	self._goherospine = gohelper.findChild(self.viewGO, "#go_spine_scale/lightspine")
	self._btnplaneditorclose = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_planeditorclose")
	self._scrollskin = gohelper.findChildScrollRect(self.viewGO, "left/#go_heroskin/#scroll_skin")
	self._goplanList = gohelper.findChild(self.viewGO, "left/#go_heroskin/plane")
	self._scrollplan = gohelper.findChildScrollRect(self.viewGO, "left/#go_heroskin/plane/#scroll_plan")
	self._scrollplanskin = gohelper.findChildScrollRect(self.viewGO, "left/#go_heroskin/plane/#scroll_skin")
	self._goheroskinItem = gohelper.findChild(self.viewGO, "left/#go_heroskin/#scroll_skin/Viewport/Content/#go_heroskinItem")
	self._gobgbottom = gohelper.findChild(self.viewGO, "left/#go_heroskin/#go_bgbottom")
	self._gobgbottombgtop = gohelper.findChild(self.viewGO, "left/#go_heroskin/bgtop")
	self._goheroskin = gohelper.findChild(self.viewGO, "left/#go_heroskin")
	self._goleft = gohelper.findChild(self.viewGO, "left")
	self._gorandom = gohelper.findChild(self.viewGO, "left/#go_random")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function CharacterSwitchPlanView:addEvents()
	self._btnplanchange:AddClickListener(self._btnchangeOnClick, self)
	self._btnclear:AddClickListener(self._btnclearOnClick, self)
	self._btnall:AddClickListener(self._btnallOnClick, self)
	self._btncancel:AddClickListener(self._btncancelOnClick, self)
	self._btnsave:AddClickListener(self._btnsaveOnClick, self)
	self._btnsavegrey:AddClickListener(self._btnsavegreyOnClick, self)
	self._btntrustrank:AddClickListener(self._btntrustrankOnClick, self)
	self._btnrarerank:AddClickListener(self._btnrarerankOnClick, self)
	self._btnrandomall:AddClickListener(self._btnrandomallOnClick, self)
	self._btnplaneditorclose:AddClickListener(self._btnplaneditorcloseOnClick, self)
	self:addEventCb(CharacterController.instance, CharacterEvent.onSelectCharacterPlane, self._onSelectCharacterPlane, self)
	self:addEventCb(CharacterController.instance, CharacterEvent.onSwitchPlanHero, self._onSwitchHero, self)
	self:addEventCb(CharacterController.instance, CharacterEvent.onSwitchPlanHeroSkin, self._switchHeroSkin, self)
	self:addEventCb(CharacterController.instance, CharacterEvent.onEditCharacterPlane, self._onEditCharacterPlane, self)
	self:addEventCb(CharacterController.instance, CharacterEvent.onReceiveSaveRandomShowboardGroupReply, self._onReceiveSaveRandomShowboardGroupReply, self)
	self:addEventCb(PlayerController.instance, PlayerEvent.UpdateSimpleProperty, self._onUpdateSimpleProperty, self)
	self:addEventCb(CharacterController.instance, CharacterEvent.onDeletePlan, self._onDeletePlan, self)
end

function CharacterSwitchPlanView:removeEvents()
	self._btnplanchange:RemoveClickListener()
	self._btncancel:RemoveClickListener()
	self._btnall:RemoveClickListener()
	self._btnsave:RemoveClickListener()
	self._btnclear:RemoveClickListener()
	self._btnsavegrey:RemoveClickListener()
	self._btntrustrank:RemoveClickListener()
	self._btnrarerank:RemoveClickListener()
	self._btnrarerank:RemoveClickListener()
	self._btnrandomall:RemoveClickListener()
	self._btnplaneditorclose:RemoveClickListener()
	self:removeEventCb(CharacterController.instance, CharacterEvent.onSelectCharacterPlane, self._onSelectCharacterPlane, self)
	self:removeEventCb(CharacterController.instance, CharacterEvent.onSwitchPlanHero, self._onSwitchHero, self)
	self:removeEventCb(CharacterController.instance, CharacterEvent.onSwitchPlanHeroSkin, self._switchHeroSkin, self)
	self:removeEventCb(CharacterController.instance, CharacterEvent.onEditCharacterPlane, self._onEditCharacterPlane, self)
	self:removeEventCb(CharacterController.instance, CharacterEvent.onReceiveSaveRandomShowboardGroupReply, self._onReceiveSaveRandomShowboardGroupReply, self)
	self:removeEventCb(PlayerController.instance, PlayerEvent.UpdateSimpleProperty, self._onUpdateSimpleProperty, self)
	self:removeEventCb(CharacterController.instance, CharacterEvent.onDeletePlan, self._onDeletePlan, self)
end

local yOffset = {
	149.2,
	-64.3,
	-151.4
}
local xOffset = {
	178.6199,
	314
}

function CharacterSwitchPlanView:_onSelectCharacterPlane(groupId)
	if groupId and self._selectPlanGroupId == groupId then
		return
	end

	gohelper.setActive(self._gorandomallselect, not groupId or groupId == 0)

	for i, item in pairs(self._planItems) do
		item:onSelect(groupId == i)
	end

	self._selectPlanGroupId = groupId

	CharacterSwitchPlanHeroListModel.instance:setGroupId(groupId)
	self:_refreshHeroSkin()
	self:_refreshReplyPlanBtn()

	local isPlan = self._showHeroPlansType == CharacterSwitchEnum.SowHeroPlanType.Plan

	gohelper.setActive(self._gorandom, isPlan and self._selectPlanGroupId == nil)
end

function CharacterSwitchPlanView:_onDeletePlan(groupId)
	self:_onSelectCharacterPlane()
	self:_btnchangeOnClick()
end

function CharacterSwitchPlanView:_onUpdateSimpleProperty(id)
	if id == PlayerEnum.SimpleProperty.MainHero then
		self:_refreshUse()
		self:_refreshUI(self._useRandom)
	end
end

function CharacterSwitchPlanView:_onReceiveSaveRandomShowboardGroupReply()
	self:_refreshUse()
	self:_refreshUI(true)
	self:_refreshHeroSkin()

	local planMos = CharacterModel.instance:getShowHeroPlanMos()

	if planMos then
		for i, mo in pairs(planMos) do
			local item = self:_getPlanItem(i)

			item:startPlayHero()
		end
	end
end

function CharacterSwitchPlanView:_onEditCharacterPlane(groupId)
	self._editorPlanGroupId = groupId

	CharacterSwitchPlanHeroListModel.instance:setGroupId(groupId)

	self._isCanSave = false

	self:_refreshUI(true)
	self:_refreshBtnIcon()
	self:_hideAllItems()
	CharacterSwitchPlanHeroListModel.instance:onEditorGroupHero(groupId)
end

function CharacterSwitchPlanView:_onSwitchHero(heroId, skinId)
	self:_showSkinList(heroId, skinId)
	gohelper.setActive(self._txtPlanTip.gameObject, false)
	CharacterSwitchPlanHeroListModel.instance:changeMainHero(heroId, skinId)
	self:_refreshHeroTip()
end

function CharacterSwitchPlanView:_switchHeroSkin(heroId, skinId)
	self._isCanSave = true

	CharacterSwitchPlanHeroListModel.instance:changeMainHero(heroId, skinId)

	local planMo = self._editorPlanGroupId and CharacterModel.instance:getShowHeroPlanMo(self._editorPlanGroupId)

	self:refreshSaveBtn(planMo)
	self:_refreshHeroTip()
end

function CharacterSwitchPlanView:_btnrandomallOnClick()
	CharacterController.instance:dispatchEvent(CharacterEvent.onSelectCharacterPlane)
end

function CharacterSwitchPlanView:_btnplaneditorcloseOnClick()
	local planMo = self._editorPlanGroupId and CharacterModel.instance:getShowHeroPlanMo(self._editorPlanGroupId)

	if planMo then
		planMo:resetEditorHeroSkin()
	end

	self._editorPlanGroupId = nil

	for i, item in pairs(self._planItems) do
		item:refreshUI()
	end

	self:_refreshUI(true)
	CharacterController.instance:dispatchEvent(CharacterEvent.onEditCharacterPlane)
	self:_refreshHeroSkin()
	CharacterSwitchPlanHeroListModel.instance:clearSelectHeroItem()
end

function CharacterSwitchPlanView:_btnchangeOnClick()
	CharacterSwitchListModel.instance:getMainHero(true, self._selectPlanGroupId or -1)
	CharacterSwitchListModel.instance:changeMainHero(-1, -1, true, self._selectPlanGroupId)
end

function CharacterSwitchPlanView:_btntrustrankOnClick()
	if self._sortIndex ~= 1 then
		self._sortIndex = 1
	else
		self._asceTime = not self._asceTime
	end

	self._asceRare = false

	self:_refreshBtnIcon()
end

function CharacterSwitchPlanView:_btnrarerankOnClick()
	if self._sortIndex ~= 2 then
		self._sortIndex = 2
	else
		self._asceRare = not self._asceRare
	end

	self._asceTime = false

	self:_refreshBtnIcon()
end

function CharacterSwitchPlanView:_refreshBtnIcon()
	local tag = self._sortIndex

	if tag == 1 then
		CharacterSwitchPlanHeroListModel.instance:sortByTime(self._asceTime)
	else
		CharacterSwitchPlanHeroListModel.instance:sortByRare(self._asceRare)
	end

	gohelper.setActive(self._timeBtns[1], tag ~= 1)
	gohelper.setActive(self._timeBtns[2], tag == 1)
	gohelper.setActive(self._rareBtns[1], tag ~= 2)
	gohelper.setActive(self._rareBtns[2], tag == 2)

	local scaleTime = self._asceTime and -1 or 1
	local scaleRare = self._asceRare and -1 or 1

	transformhelper.setLocalScale(self._timeArrow[1], 1, scaleTime, 1)
	transformhelper.setLocalScale(self._timeArrow[2], 1, scaleTime, 1)
	transformhelper.setLocalScale(self._rareArrow[1], 1, scaleRare, 1)
	transformhelper.setLocalScale(self._rareArrow[2], 1, scaleRare, 1)
end

function CharacterSwitchPlanView:_btncancelOnClick()
	self:_btnplaneditorcloseOnClick()
end

function CharacterSwitchPlanView:_btnclearOnClick()
	local heroId = CharacterSwitchPlanHeroListModel.instance:getShowMainHero()
	local planMo = self._editorPlanGroupId and CharacterModel.instance:getShowHeroPlanMo(self._editorPlanGroupId)
	local isChange = false

	if planMo then
		if self._skinInfoList then
			for _, info in pairs(self._skinInfoList) do
				local skinId = info.skin

				if planMo:hasHeroSkin(heroId, skinId) then
					isChange = true
				end
			end
		end

		planMo:clearHero(heroId)
	end

	if not isChange then
		return
	end

	self._isCanSave = true

	for _, item in ipairs(self._showItemList) do
		item:refreshPlanHeroSkin()
	end

	self:refreshSaveBtn(planMo)
	CharacterController.instance:dispatchEvent(CharacterEvent.onRefreshEditHeroSkin)
end

function CharacterSwitchPlanView:_btnallOnClick()
	local heroId, skinId = CharacterSwitchPlanHeroListModel.instance:getShowMainHero()
	local planMo = self._editorPlanGroupId and CharacterModel.instance:getShowHeroPlanMo(self._editorPlanGroupId)
	local showSkinId
	local isChange = false

	if planMo and self._skinInfoList then
		for _, info in pairs(self._skinInfoList) do
			local skin = info.skin

			if not planMo:hasHeroSkin(heroId, skin) then
				planMo:changeEditorHeroSkin(heroId, skin)

				isChange = true
			end

			showSkinId = showSkinId or skin
		end
	end

	if not isChange then
		return
	end

	self._isCanSave = true

	if not skinId or skinId <= 0 then
		CharacterController.instance:dispatchEvent(CharacterEvent.onSwitchPlanHero, heroId, showSkinId)
	end

	for _, item in ipairs(self._showItemList) do
		item:refreshPlanHeroSkin()
	end

	self:refreshSaveBtn(planMo)
	CharacterController.instance:dispatchEvent(CharacterEvent.onRefreshEditHeroSkin)
end

function CharacterSwitchPlanView:_btnsaveOnClick()
	if self._editorPlanGroupId then
		PlayerRpc.instance:sendSaveRandomShowboardGroupRequest(self._editorPlanGroupId, self._onFinishSave, self)
	end
end

function CharacterSwitchPlanView:_onFinishSave()
	self:_btnplaneditorcloseOnClick()

	local isUsePlan = self._useRandom and self._useRandomGroupId == self._selectPlanGroupId
	local isEditorPlan = self._editorPlanGroupId ~= nil
	local isAllRandom = self._selectPlanGroupId == nil
	local count = CharacterPlanHeroSkinListModel.instance:getCount()
	local isShowBtn = not isEditorPlan and (isAllRandom or count > 0)

	if isUsePlan and isShowBtn then
		local heroId, skin = CharacterSwitchListModel.instance:getMainHero(true, self._selectPlanGroupId)

		CharacterSwitchListModel.instance:changeMainHero(-1, -1, true, self._selectPlanGroupId)
		CharacterController.instance:dispatchEvent(CharacterEvent.SwitchHero, {
			heroId,
			skin,
			true
		})
	end
end

function CharacterSwitchPlanView:_btnsavegreyOnClick()
	return
end

function CharacterSwitchPlanView:_btntabOnClick(i)
	self:_showPlanType(i)
end

function CharacterSwitchPlanView:_editableInitView()
	CharacterSwitchPlanHeroListModel.instance:initHeroList()

	self._normalPanel = gohelper.findChild(self.viewGO, "right/start")
	self._gobottom = gohelper.findChild(self.viewGO, "bottom")
	self._planPanel = gohelper.findChild(self.viewGO, "right/plan")
	self._txtPlanTip = gohelper.findChildText(self.viewGO, "#go_spine_scale/txt_tips")
	self._showHeroPlans = self:getUserDataTb_()

	for _, type in pairs(CharacterSwitchEnum.SowHeroPlanType) do
		local item = self:getUserDataTb_()

		item.gotab = gohelper.findChild(self.viewGO, "bottom/#go_tab" .. type)
		item.goselecttab = gohelper.findChild(item.gotab, "#go_select")
		item.btntab = gohelper.findChildButtonWithAudio(item.gotab, "#btn_tab")

		item.btntab:AddClickListener(self._btntabOnClick, self, type)

		self._showHeroPlans[type] = item
	end

	gohelper.setActive(self._goplanitem, false)
	gohelper.setActive(self._goheroskinItem, false)

	self._planItems = self:getUserDataTb_()
	self._showItemList = self:getUserDataTb_()
	self._cacheItemList = self:getUserDataTb_()
	self._timeBtns = self:getUserDataTb_()
	self._timeArrow = self:getUserDataTb_()
	self._rareBtns = self:getUserDataTb_()
	self._rareArrow = self:getUserDataTb_()

	for i = 1, 2 do
		self._timeBtns[i] = gohelper.findChild(self._btntrustrank.gameObject, "btn" .. tostring(i))
		self._timeArrow[i] = gohelper.findChild(self._timeBtns[i], "txt/arrow").transform
		self._rareBtns[i] = gohelper.findChild(self._btnrarerank.gameObject, "btn" .. tostring(i))
		self._rareArrow[i] = gohelper.findChild(self._rareBtns[i], "txt/arrow").transform
	end

	self._sortIndex = 2
end

function CharacterSwitchPlanView:onUpdateParam()
	return
end

function CharacterSwitchPlanView:onOpen()
	self._editorPlanGroupId = nil

	local planMos = CharacterModel.instance:getShowHeroPlanMos()

	if planMos then
		for i, mo in pairs(planMos) do
			local item = self:_getPlanItem(i)

			item:onUpdateMO(mo)
		end
	end

	local count = planMos and #planMos or 0

	for i, item in pairs(self._planItems) do
		gohelper.setActive(item.viewGO, i <= count)
	end

	self:_refreshUse()
	recthelper.setHeight(self._goplanContent.transform, count * 328 + 180)
	gohelper.setActive(self._gorandomallselect, self._useRandom and (not self._useRandomGroupId or self._useRandomGroupId == 0))

	local isInitShowPlan = self._useRandom

	if self.viewParam and self.viewParam.isSwitch then
		isInitShowPlan = false
	end

	local initPlaneType = isInitShowPlan and CharacterSwitchEnum.SowHeroPlanType.Plan or CharacterSwitchEnum.SowHeroPlanType.Normal

	self:_showPlanType(initPlaneType, true)
end

function CharacterSwitchPlanView:_showPlanType(type, isInit)
	type = type or CharacterSwitchEnum.SowHeroPlanType.Normal

	if self._showHeroPlansType == type then
		return
	end

	self._showHeroPlansType = type

	local isPlan = type == CharacterSwitchEnum.SowHeroPlanType.Plan

	if isPlan then
		self:_refreshUse()
	end

	for i, item in pairs(self._showHeroPlans) do
		gohelper.setActive(item.goselecttab, i == type)
	end

	local planMos = CharacterModel.instance:getShowHeroPlanMos()

	if planMos then
		for i, mo in pairs(planMos) do
			local item = self:_getPlanItem(i)

			if isPlan then
				mo:resetEditorHeroSkin()
				item:startPlayHero()
			else
				item:pausePlayHero()
			end
		end
	end

	if isPlan then
		self:_refreshHeroSkin()

		local groupId = self._useRandom and self._useRandomGroupId or nil

		self:_onSelectCharacterPlane(groupId)
	else
		gohelper.setActive(self._gobgbottombgtop, true)
		gohelper.setActive(self._gobgbottom, true)

		if not isInit then
			local scrollView = self.viewContainer:getCharacterScrollView()
			local mo = CharacterSwitchListModel.instance:getMoByHeroId(self._useHeroId)

			if mo then
				scrollView:setSelect(mo)
			end
		end

		recthelper.setAnchorX(self._gobgbottom.transform, xOffset[1])
		gohelper.setActive(self._gorandom, false)
	end

	if not isInit then
		CharacterController.instance:dispatchEvent(CharacterEvent.SwitchHero, {
			self._useHeroId,
			self._useSkinId
		})
	end

	if isPlan then
		CharacterSwitchPlanHeroListModel.instance:changeMainHero()
	end

	self:_refreshUI(isPlan)
end

function CharacterSwitchPlanView:_refreshUse()
	local heroId, skinId, isRandom, selectGroupId = CharacterSwitchListModel.instance:getMainHero()

	self._useHeroId = heroId
	self._useSkinId = skinId
	self._useRandom = isRandom
	self._useRandomGroupId = selectGroupId

	local isallrandom = self._useRandom and (not self._useRandomGroupId or self._useRandomGroupId == 0)
	local color = isallrandom and "#DF6931" or "#E7DCCF"

	self._txtrandomall.color = GameUtil.parseColor(color)

	gohelper.setActive(self._gorandomallselect, self._selectPlanGroupId == nil)
	gohelper.setActive(self._goherogridicon, isallrandom)

	local planMos = CharacterModel.instance:getShowHeroPlanMos()

	if planMos then
		for i, mo in pairs(planMos) do
			local item = self:_getPlanItem(i)
			local groupId = mo:getGroupId()
			local isUse = self._useRandom and self._useRandomGroupId == groupId

			item:refreshUse(isUse)
		end
	end
end

function CharacterSwitchPlanView:_refreshUI(isPlan)
	local isEditorPlan = self._editorPlanGroupId ~= nil

	gohelper.setActive(self._goplan, isPlan)
	gohelper.setActive(self._gobtn, isPlan and isEditorPlan)
	gohelper.setActive(self._txtplanname.gameObject, isPlan)
	gohelper.setActive(self._goheroroot.gameObject, not isPlan)
	gohelper.setActive(self._gosort.gameObject, not isPlan)
	gohelper.setActive(self._goplanshow, not isEditorPlan)
	gohelper.setActive(self._goplaneditor, isEditorPlan)
	gohelper.setActive(self._goplanbtn.gameObject, isPlan)
	gohelper.setActive(self._gonormalbtn.gameObject, not isPlan)
	gohelper.setActive(self._btncancel.gameObject, isPlan and isEditorPlan)
	gohelper.setActive(self._btnsave.gameObject, isPlan and isEditorPlan)
	gohelper.setActive(self._btnsavegrey.gameObject, isPlan and isEditorPlan)
	gohelper.setActive(self._gobottom.gameObject, not isEditorPlan)
	gohelper.setActive(self._btnplaneditorclose.gameObject, isPlan and isEditorPlan)
	gohelper.setActive(self._scrollskin.gameObject, not isPlan)
	gohelper.setActive(self._goplanList.gameObject, isPlan)
	gohelper.setActive(self._scrollplan.gameObject, isPlan and not isEditorPlan)
	gohelper.setActive(self._scrollplanskin.gameObject, isPlan and isEditorPlan)

	local planMo = isEditorPlan and CharacterModel.instance:getShowHeroPlanMo(self._editorPlanGroupId)

	if planMo then
		self._txtplanname.text = planMo:getName()
	end

	self:_refreshHeroTip()
	self:_refreshReplyPlanBtn()

	if isEditorPlan then
		gohelper.setActive(self._gorandom, false)
	else
		gohelper.setActive(self._gorandom, isPlan and self._selectPlanGroupId == nil)
	end
end

function CharacterSwitchPlanView:_refreshHeroTip()
	local isPlan = self._showHeroPlansType == CharacterSwitchEnum.SowHeroPlanType.Plan
	local isEditorPlan = self._editorPlanGroupId ~= nil
	local heroId, skinId = CharacterSwitchPlanHeroListModel.instance:getShowMainHero()

	gohelper.setActive(self._txtPlanTip.gameObject, not skinId)
	gohelper.setActive(self._goherospine.gameObject, skinId and skinId > 0)
	gohelper.setActive(self._goleft.gameObject, not skinId or skinId > 0)

	if not isEditorPlan and isPlan and (heroId ~= self._useHeroId or skinId ~= self._useSkinId) then
		CharacterController.instance:dispatchEvent(CharacterEvent.SwitchHeroSkin, self._useHeroId, self._useSkinId)
	end
end

function CharacterSwitchPlanView:_refreshReplyPlanBtn()
	local isPlan = self._showHeroPlansType == CharacterSwitchEnum.SowHeroPlanType.Plan

	if not isPlan then
		return
	end

	local isEditorPlan = self._editorPlanGroupId ~= nil
	local isUsePlan = self._useRandom and self._useRandomGroupId == self._selectPlanGroupId
	local count = CharacterPlanHeroSkinListModel.instance:getCount()
	local isAllRandom = self._selectPlanGroupId == nil
	local isShowBtn = not isEditorPlan and (isAllRandom or count > 0)

	gohelper.setActive(self._goplanshowing, isShowBtn and isUsePlan)
	gohelper.setActive(self._btnplanchange.gameObject, isShowBtn and not isUsePlan)
end

function CharacterSwitchPlanView:refreshSaveBtn(planMo)
	if planMo then
		local enoughCount = self:_isEditorEnoughSaveHeroSkinCount(planMo, 2)
		local isSave = self._isCanSave and enoughCount

		gohelper.setActive(self._btnsave.gameObject, isSave)
		gohelper.setActive(self._btnsavegrey.gameObject, not isSave)
	end
end

function CharacterSwitchPlanView:_isEditorEnoughSaveHeroSkinCount(planMo, count)
	local heroInfo = planMo:getEditorHeroInfo()

	if not heroInfo then
		return
	end

	local total = 0

	for heroId in pairs(heroInfo) do
		total = total + planMo:getHeroSkinCount(heroId)

		if count <= total then
			return true
		end
	end
end

local initPosY = -20
local spacingY = -310

function CharacterSwitchPlanView:_getPlanItem(index)
	local item = self._planItems[index]

	if not item then
		local go = gohelper.cloneInPlace(self._goplanitem)

		item = MonoHelper.addLuaComOnceToGo(go, CharacterSwitchPlanItem)

		recthelper.setAnchorY(go.transform, initPosY + spacingY * index)

		self._planItems[index] = item
	end

	return item
end

function CharacterSwitchPlanView:_showSkinItem(heroId, skinId, selected)
	local item = table.remove(self._cacheItemList)

	if not item then
		local go = gohelper.clone(self._goheroskinItem, self._scrollplanskin.content.gameObject)

		item = MonoHelper.addLuaComOnceToGo(go, CharacterSwitchPlanSkinItem)
	end

	item:setPlanGroupMo()
	gohelper.setAsLastSibling(item.viewGO)
	table.insert(self._showItemList, item)
	item:showSkin(heroId, skinId)
	item:setSelected(selected)
end

function CharacterSwitchPlanView:_showSkinList(heroId, showSkinId)
	if not heroId then
		return
	end

	local heroMO = HeroModel.instance:getByHeroId(heroId)
	local skinInfoList = heroMO and tabletool.copy(heroMO.skinInfoList) or {}

	table.sort(skinInfoList, CharacterSwitchView._sort)

	if heroMO then
		local skinInfoMO = SkinInfoMO.New()

		skinInfoMO:init({
			expireSec = 0,
			skin = heroMO.config.skinId
		})
		table.insert(skinInfoList, 1, skinInfoMO)
	end

	local pastSkins = CharacterPastModel.instance:getHeroPastSkins(heroId)

	if pastSkins then
		for _, skinId in ipairs(pastSkins) do
			local pastSkinInfoMO = SkinInfoMO.New()

			pastSkinInfoMO:init({
				expireSec = 0,
				skin = skinId
			})
			table.insert(skinInfoList, pastSkinInfoMO)
		end
	end

	self:_refreshSkinItems(skinInfoList, heroId, showSkinId)
end

function CharacterSwitchPlanView:_refreshSkinItems(skinInfoList, heroId, showSkinId)
	skinInfoList = self:removeDuplicates(skinInfoList)

	self:_hideAllItems()

	local curSkinIndex = 1

	for i, skinInfo in ipairs(skinInfoList) do
		local skinId = skinInfo.skin

		self:_showSkinItem(heroId, skinId, skinId == showSkinId)

		if skinId == showSkinId then
			curSkinIndex = i
		end
	end

	local offsetIndex = math.min(#skinInfoList, #yOffset)

	recthelper.setAnchorY(self._gobgbottom.transform, yOffset[offsetIndex])
	recthelper.setAnchorX(self._gobgbottom.transform, xOffset[1])
	gohelper.setActive(self._gobgbottom.gameObject, true)
	gohelper.setActive(self._gobgbottombgtop.gameObject, true)

	self._curSkinVNP = 1 - (curSkinIndex - 1) / (#skinInfoList - 1)
	self._skinInfoList = skinInfoList
end

function CharacterSwitchPlanView:removeDuplicates(skinInfoList)
	local checkDict = {}
	local newArray = {}

	for _, skinInfo in ipairs(skinInfoList) do
		if not checkDict[skinInfo.skin] then
			checkDict[skinInfo.skin] = true

			table.insert(newArray, skinInfo)
		end
	end

	return newArray
end

function CharacterSwitchPlanView:_hideAllItems()
	local count = #self._showItemList

	for i = 1, count do
		local item = self._showItemList[i]

		gohelper.setActive(item.viewGO, false)
		table.insert(self._cacheItemList, item)

		self._showItemList[i] = nil
	end
end

function CharacterSwitchPlanView:_refreshHeroSkin()
	CharacterPlanHeroSkinListModel.instance:setMoList(self._selectPlanGroupId)

	local count = CharacterPlanHeroSkinListModel.instance:getCount()
	local lineCount = count > CharacterSwitchEnum.PlanHeroLineOverCount and 2 or 1

	self.viewContainer:refreshPlanHeroSkinScrollView(lineCount)
	gohelper.setActive(self._gobgbottombgtop, count > 0)
	gohelper.setActive(self._gobgbottom, count > 0)

	if count > 0 then
		local offsetIndex = math.min(count, #yOffset)

		recthelper.setAnchorY(self._gobgbottom.transform, yOffset[offsetIndex])
		recthelper.setAnchorX(self._gobgbottom.transform, xOffset[lineCount])
	end
end

function CharacterSwitchPlanView:onClose()
	return
end

function CharacterSwitchPlanView:onDestroyView()
	for i, item in pairs(self._showHeroPlans) do
		item.btntab:RemoveClickListener()
	end
end

return CharacterSwitchPlanView
