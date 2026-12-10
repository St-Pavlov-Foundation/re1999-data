-- chunkname: @modules/logic/summon/view/luckybag/SummonMainLuckyBagView.lua

module("modules.logic.summon.view.luckybag.SummonMainLuckyBagView", package.seeall)

local SummonMainLuckyBagView = class("SummonMainLuckyBagView", BaseView)

function SummonMainLuckyBagView:onInitView()
	self._goui = gohelper.findChild(self.viewGO, "#go_ui")
	self._gocharacteritem1 = gohelper.findChild(self.viewGO, "#go_ui/current/right/#go_characteritem1")
	self._gocharacteritem2 = gohelper.findChild(self.viewGO, "#go_ui/current/right/#go_characteritem2")
	self._btnsummon1 = gohelper.findChildButtonWithAudio(self.viewGO, "#go_ui/summonbtns/summon1/#btn_summon1")
	self._simagecurrency1 = gohelper.findChildSingleImage(self.viewGO, "#go_ui/summonbtns/summon1/currency/#simage_currency1")
	self._txtcurrency11 = gohelper.findChildText(self.viewGO, "#go_ui/summonbtns/summon1/currency/#txt_currency1_1")
	self._txtcurrency12 = gohelper.findChildText(self.viewGO, "#go_ui/summonbtns/summon1/currency/#txt_currency1_2")
	self._gosummon10 = gohelper.findChild(self.viewGO, "#go_ui/summonbtns/summon10")
	self._btnsummon10 = gohelper.findChildButtonWithAudio(self.viewGO, "#go_ui/summonbtns/summon10/#btn_summon10")
	self._simagecurrency10 = gohelper.findChildSingleImage(self.viewGO, "#go_ui/summonbtns/summon10/currency/#simage_currency10")
	self._txtcurrency101 = gohelper.findChildText(self.viewGO, "#go_ui/summonbtns/summon10/currency/#txt_currency10_1")
	self._txtcurrency102 = gohelper.findChildText(self.viewGO, "#go_ui/summonbtns/summon10/currency/#txt_currency10_2")
	self._gopageitem = gohelper.findChild(self.viewGO, "#go_ui/pageicon/#go_pageitem")
	self._golefttop = gohelper.findChild(self.viewGO, "#go_ui/#go_lefttop")
	self._gorighttop = gohelper.findChild(self.viewGO, "#go_ui/#go_righttop")
	self._gosummonbtns = gohelper.findChild(self.viewGO, "#go_ui/summonbtns")
	self._goluckybagbtns = gohelper.findChild(self.viewGO, "#go_ui/#go_luckybagopen")
	self._goalreadyinvited = gohelper.findChild(self.viewGO, "#go_ui/#go_luckybagopen/#go_alreadyinvited")
	self._goinvite = gohelper.findChild(self.viewGO, "#go_ui/#go_luckybagopen/#go_invite")
	self._gounselect = gohelper.findChild(self.viewGO, "#go_ui/unselect")
	self._goselected = gohelper.findChild(self.viewGO, "#go_ui/selected")
	self._txtdeadline = gohelper.findChildText(self.viewGO, "#go_ui/current/#txt_deadline")
	self._simageline = gohelper.findChildSingleImage(self.viewGO, "#go_ui/current/#txt_deadline/#simage_line")
	self._txttimes = gohelper.findChildText(self.viewGO, "#go_ui/#go_remaintimes/bg/#txt_times")
	self._goremaintimes = gohelper.findChild(self.viewGO, "#go_ui/#go_remaintimes")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function SummonMainLuckyBagView:addEvents()
	self._btnsummon1:AddClickListener(self._btnsummon1OnClick, self)
	self._btnsummon10:AddClickListener(self._btnsummon10OnClick, self)
end

function SummonMainLuckyBagView:removeEvents()
	self._btnsummon1:RemoveClickListener()
	self._btnsummon10:RemoveClickListener()
end

SummonMainLuckyBagView.preloadList = {
	"singlebg/summon/heroversion_2_4/v2a4_fudai/v2a4_fudai_summon_fullbg1.png",
	"singlebg/summon/heroversion_2_4/v2a4_fudai/v2a4_fudai_summon_role1.png",
	"singlebg/summon/heroversion_2_4/v2a4_fudai/v2a4_fudai_summon_role2.png"
}

function SummonMainLuckyBagView:_editableInitView()
	self._pageitems = {}
	self._animRoot = self.viewGO:GetComponent(typeof(UnityEngine.Animator))

	self:_fixLayoutNodes()

	if self._simageline then
		self._simageline:LoadImage(ResUrl.getSummonHeroIcon("title_img_deco"))
	end

	self._rectremaintimes = self._goremaintimes.transform

	self:initData()

	if self._gounselect then
		self:initNewLayoutComp()
	else
		self:initSingleBg()
		self:initLuckyBagComp()
	end
end

function SummonMainLuckyBagView:_fixLayoutNodes()
	if not self._txtdeadline then
		self._txtdeadline = gohelper.findChildText(self.viewGO, "#go_ui/#txt_deadline")
	end

	if not self._simageline then
		self._simageline = gohelper.findChildSingleImage(self.viewGO, "#go_ui/#txt_deadline/#simage_line")
	end
end

function SummonMainLuckyBagView:initNewLayoutComp()
	self._newdetailbtns = self:getUserDataTb_()
	self._newdetailicons = self:getUserDataTb_()
	self._newdetailiconpaths = {}
	self._newdetailtxtdesc = self:getUserDataTb_()
	self._newdetailcaticons = self:getUserDataTb_()
	self._newdetailcaticonnames = {}
	self._newgotdetailbtns = self:getUserDataTb_()
	self._newgotroleicons = self:getUserDataTb_()
	self._newgoticonpaths = {}
	self._newgottxtdesc = self:getUserDataTb_()
	self._newgotcaticons = self:getUserDataTb_()
	self._newgotcaticonnames = {}
	self._newgotreddots = self:getUserDataTb_()
	self._newgotvfx = self:getUserDataTb_()
	self._newgotalreadygets = self:getUserDataTb_()
	self._newgothasgets = self:getUserDataTb_()
	self._newgotopenbgs = self:getUserDataTb_()
	self._newgotnoopenbgs = self:getUserDataTb_()
	self._newgoticonstars = self:getUserDataTb_()
	self._newgothasgetanims = self:getUserDataTb_()

	for i = 1, 6 do
		local btn = gohelper.findChildButtonWithAudio(self.viewGO, string.format("#go_ui/unselect/#btn_detail%s", i))

		if not btn then
			break
		end

		self._newdetailbtns[i] = btn
		self._newdetailicons[i] = gohelper.findChildSingleImage(btn.gameObject, "icon")
		self._newdetailtxtdesc[i] = gohelper.findChildText(btn.gameObject, "#txt_desc")
		self._newdetailcaticons[i] = gohelper.findChildImage(btn.gameObject, "#txt_desc/icon")

		btn:AddClickListener(SummonMainLuckyBagView.onClickNewLayoutLuckyBagDetail, self, i)
	end

	for i = 1, 2 do
		local path = string.format("#go_ui/selected/#simage_role%s", i)
		local icon = gohelper.findChildSingleImage(self.viewGO, path)

		if not icon then
			break
		end

		self._newgotroleicons[i] = icon

		local roleGo = icon.gameObject

		self._newgotvfx[i] = gohelper.findChild(roleGo, "bg/vx_light")
		self._newgotalreadygets[i] = gohelper.findChild(roleGo, "bg/#simage_alreadyget")
		self._newgothasgets[i] = gohelper.findChild(roleGo, "bg/#simage_alreadyget/go_hasget")
		self._newgotopenbgs[i] = gohelper.findChild(roleGo, "bg/bg_opened")
		self._newgotnoopenbgs[i] = gohelper.findChild(roleGo, "bg/bg_unopen")
		self._newgoticonstars[i] = gohelper.findChildImage(roleGo, "bg/icon_star")
		self._newgothasgetanims[i] = gohelper.findChildAnim(roleGo, "bg/#simage_alreadyget/go_hasget")

		local btn = gohelper.findChildButtonWithAudio(self.viewGO, string.format("#go_ui/selected/#simage_role%s/#btn_detail", i))

		if btn then
			self._newgotdetailbtns[i] = btn
			self._newgottxtdesc[i] = gohelper.findChildText(btn.gameObject, "#txt_desc")
			self._newgotcaticons[i] = gohelper.findChildImage(btn.gameObject, "#txt_desc/icon")

			btn:AddClickListener(SummonMainLuckyBagView.onClickNewLayoutGotLuckyBag, self, i)

			self._newgotreddots[i] = self:_createNewLayoutRedDot(roleGo, i)
		end
	end

	self._btnselfselect = gohelper.findChildButtonWithAudio(self.viewGO, "#go_ui/unselect/#go_selfselect/#btn_selfselect")

	if self._btnselfselect then
		self._btnselfselect:AddClickListener(SummonMainLuckyBagView._btnselfselectOnClick, self)
	end
end

SummonMainLuckyBagView.NewLayoutRedDotPos = {
	x = 20,
	y = 135
}

function SummonMainLuckyBagView:_createNewLayoutRedDot(parentGo, index)
	local redDotGo = gohelper.findChild(parentGo, "bg/#go_reddot")

	if not redDotGo then
		redDotGo = gohelper.create2d(parentGo, "go_reddot")

		local redDotTr = redDotGo.transform

		redDotTr.anchorMin = Vector2(0.5, 0.5)
		redDotTr.anchorMax = Vector2(0.5, 0.5)

		recthelper.setAnchor(redDotTr, SummonMainLuckyBagView.NewLayoutRedDotPos.x, SummonMainLuckyBagView.NewLayoutRedDotPos.y)
	end

	return RedDotController.instance:addRedDot(redDotGo, RedDotEnum.DotNode.V3a3SkinDiscountCompensate, index)
end

function SummonMainLuckyBagView:onDestroyView()
	for i = 1, self._luckyBagCount do
		local btn = self:getLuckyBagDetailBtn(i)

		if btn then
			btn:RemoveClickListener()
		end

		local useBtn = self:getLuckyBagUseBtn(i)

		if useBtn then
			useBtn:RemoveClickListener()
		end

		local simageRole = self["_simagerole" .. tostring(i)]

		if simageRole then
			simageRole:UnLoadImage()
		end

		local simageShowIcon = self["_simageshowicon" .. tostring(i)]

		if simageShowIcon then
			simageShowIcon:UnLoadImage()
		end
	end

	for i, icon in ipairs(self._newgotroleicons or {}) do
		icon:UnLoadImage()
	end

	for i, icon in ipairs(self._newdetailicons or {}) do
		icon:UnLoadImage()
	end

	for i, btn in ipairs(self._newdetailbtns or {}) do
		btn:RemoveClickListener()
	end

	for i, btn in ipairs(self._newgotdetailbtns or {}) do
		btn:RemoveClickListener()
	end

	if self._btnselfselect then
		self._btnselfselect:RemoveClickListener()

		self._btnselfselect = nil
	end

	self._simagecurrency1:UnLoadImage()
	self._simagecurrency10:UnLoadImage()

	if self._simageline then
		self._simageline:UnLoadImage()
	end

	if self._compFreeButton then
		self._compFreeButton:dispose()

		self._compFreeButton = nil
	end
end

function SummonMainLuckyBagView:onUpdateParam()
	self:checkAutoOpenLuckyBag()
end

function SummonMainLuckyBagView:onOpen()
	logNormal("SummonMainLuckyBagView:onOpen()")
	self:addEventCb(SummonController.instance, SummonEvent.onSummonFailed, self.onSummonFailed, self)
	self:addEventCb(SummonController.instance, SummonEvent.onSummonReply, self.onSummonReply, self)
	self:addEventCb(SummonController.instance, SummonEvent.onViewCanPlayEnterAnim, self.playerEnterAnimFromScene, self)
	self:addEventCb(BackpackController.instance, BackpackEvent.UpdateItemList, self.onItemChanged, self)
	self:addEventCb(CurrencyController.instance, CurrencyEvent.CurrencyChange, self.onItemChanged, self)
	self:addEventCb(SummonController.instance, SummonEvent.onSummonInfoGot, self.onSummonInfoGot, self)
	self:addEventCb(SummonController.instance, SummonEvent.onRemainTimeCountdown, self._refreshOpenTime, self)
	self:addEventCb(SummonController.instance, SummonEvent.onLuckyBagChosen, self.onLuckyBagChosen, self)
	self:playEnterAnim()
	self:refreshView()
	self:checkAutoOpenLuckyBag()
	SummonController.instance:dispatchEvent(SummonEvent.LuckyBagViewOpen)
end

function SummonMainLuckyBagView:playEnterAnim()
	if SummonMainModel.instance:getFirstTimeSwitch() then
		SummonMainModel.instance:setFirstTimeSwitch(false)
		self._animRoot:Play(SummonEnum.SummonCharAnimationEnter, 0, 0)
	else
		self._animRoot:Play(SummonEnum.SummonCharAnimationSwitch, 0, 0)
	end
end

function SummonMainLuckyBagView:playerEnterAnimFromScene()
	self._animRoot:Play(SummonEnum.SummonCharAnimationEnter, 0, 0)
end

function SummonMainLuckyBagView:onLuckyBagChosen(poolId)
	local curPool = SummonMainModel.instance:getCurPool()

	if not curPool or curPool.id ~= poolId then
		return
	end

	self._pendingSwitchAnim = true
end

function SummonMainLuckyBagView:_btnselfselectOnClick()
	local curPool = SummonMainModel.instance:getCurPool()

	if not curPool then
		return
	end

	SummonLuckyBagSelectController.instance:openView(curPool.id)
end

function SummonMainLuckyBagView:checkNeedChooseLuckyBag()
	local curPool = SummonMainModel.instance:getCurPool()

	if not curPool then
		return false
	end

	return SummonMainController.instance:checkNeedChooseLuckyBag(curPool.id)
end

function SummonMainLuckyBagView:onSummonInfoGot()
	self:refreshView()
end

function SummonMainLuckyBagView:checkAutoOpenLuckyBag()
	local curPool = SummonMainModel.instance:getCurPool()

	if not curPool then
		return false
	end

	local poolId = curPool.id
	local queued = false
	local luckyBagIdList = SummonLuckyBagModel.instance:getActiveLuckyBagIds(poolId)

	for _, luckyBagId in ipairs(luckyBagIdList or {}) do
		local isGot = SummonLuckyBagModel.instance:isLuckyBagGot(poolId, luckyBagId)
		local isOpened = SummonLuckyBagModel.instance:isLuckyBagOpened(poolId, luckyBagId)

		if isGot and not isOpened and SummonLuckyBagModel.instance:needAutoPopup(poolId, luckyBagId) then
			SummonLuckyBagModel.instance:recordAutoPopup(poolId, luckyBagId)
			PopupController.instance:addPopupView(PopupEnum.PriorityType.SummonLuckyBagChoice, ViewName.SummonLuckyBagChoice, {
				poolId = poolId,
				luckyBagId = luckyBagId
			})

			queued = true
		end
	end

	if self:queueLuckyBagConvert(poolId) then
		queued = true
	end

	return queued
end

function SummonMainLuckyBagView:queueLuckyBagConvert(poolId)
	local convertParam = SummonMainModel.instance:getItemConvertTag()

	if not convertParam or not convertParam.needShowConvert or convertParam.poolId ~= poolId then
		return false
	end

	SummonMainModel.instance:setItemConvertTag(nil, true)
	MaterialRpc.instance:showItemConvertView(convertParam)

	return true
end

function SummonMainLuckyBagView:onClose()
	logNormal("SummonMainLuckyBagView:onClose()")
	self:removeEventCb(ViewMgr.instance, ViewEvent.OnCloseViewFinish, self.onViewCloseFinish, self)
	self:removeEventCb(SummonController.instance, SummonEvent.onSummonFailed, self.onSummonFailed, self)
	self:removeEventCb(SummonController.instance, SummonEvent.onSummonReply, self.onSummonReply, self)
	self:removeEventCb(SummonController.instance, SummonEvent.onViewCanPlayEnterAnim, self.playerEnterAnimFromScene, self)
	self:removeEventCb(BackpackController.instance, BackpackEvent.UpdateItemList, self.onItemChanged, self)
	self:removeEventCb(CurrencyController.instance, CurrencyEvent.CurrencyChange, self.onItemChanged, self)
	self:removeEventCb(SummonController.instance, SummonEvent.onSummonInfoGot, self.onSummonInfoGot, self)
	self:removeEventCb(SummonController.instance, SummonEvent.onRemainTimeCountdown, self._refreshOpenTime, self)
	self:removeEventCb(SummonController.instance, SummonEvent.onLuckyBagChosen, self.onLuckyBagChosen, self)
end

function SummonMainLuckyBagView:initData()
	local curPool = SummonMainModel.instance:getCurPool()
	local poolId = curPool.id

	self._allLuckyBagIds = SummonConfig.instance:getSummonLuckyBag(poolId) or {}
	self._luckyBagList = SummonLuckyBagModel.instance:getActiveLuckyBagIds(poolId) or {}
	self._luckyBagCount = math.min(#self._luckyBagList, 2)
	self._chooseCount = SummonConfig.instance:getLuckyBagChooseCount(poolId)
	self._luckyBagUseDic = {}
end

function SummonMainLuckyBagView:refreshLuckyBagList()
	local curPool = SummonMainModel.instance:getCurPool()

	if not curPool then
		return
	end

	local poolId = curPool.id

	self._allLuckyBagIds = SummonConfig.instance:getSummonLuckyBag(poolId) or {}
	self._luckyBagList = SummonLuckyBagModel.instance:getActiveLuckyBagIds(poolId) or {}
	self._luckyBagCount = math.min(#self._luckyBagList, 2)
	self._chooseCount = SummonConfig.instance:getLuckyBagChooseCount(poolId)
end

function SummonMainLuckyBagView:initSingleBg()
	for i = 1, self._luckyBagCount do
		self["_simagerole" .. tostring(i)] = gohelper.findChildSingleImage(self.viewGO, "#go_ui/current/#simage_role" .. tostring(i))
		self["_simageshowicon" .. tostring(i)] = gohelper.findChildSingleImage(self.viewGO, string.format("#go_ui/current/right/#go_characteritem%s/bg/dec1", i))
	end
end

function SummonMainLuckyBagView:initLuckyBagComp()
	for i = 1, self._luckyBagCount do
		local name = "_btnluckybag" .. tostring(i)
		local btn = gohelper.findChildButtonWithAudio(self.viewGO, string.format("#go_ui/current/right/#go_characteritem%s/btn_detail", i))

		if btn then
			self[name] = btn

			btn:AddClickListener(SummonMainLuckyBagView.onClickLuckyBagDetail, self, i)
		end

		local txtName = "_txtName" .. tostring(i)
		local goGotVfxName = "_gogotvfx" .. tostring(i)
		local goGotImageName = "_gogotimage" .. tostring(i)
		local goUseAnimName = "_animatorGet" .. tostring(i)
		local reddotName = "_reddot" .. tostring(i)

		self[txtName] = gohelper.findChildText(self.viewGO, string.format("#go_ui/current/right/#go_characteritem%s/bg/txt1", i))
		self[goGotVfxName] = gohelper.findChild(self.viewGO, string.format("#go_ui/current/right/#go_characteritem%s/bg/vx_light", i))
		self[goGotImageName] = gohelper.findChild(self.viewGO, string.format("#go_ui/current/right/#go_characteritem%s/bg/#simage_alreadyget", i))
		self[goUseAnimName] = gohelper.findChildComponent(self.viewGO, string.format("#go_ui/current/right/#go_characteritem%s/bg/#simage_alreadyget/go_hasget", i), gohelper.Type_Animator)

		local redDotParent = gohelper.findChild(self.viewGO, string.format("#go_ui/current/right/#go_characteritem%s/bg/#go_reddot", i))
		local uid = self._luckyBagList[i]

		self[reddotName] = RedDotController.instance:addRedDot(redDotParent, RedDotEnum.DotNode.V3a3SkinDiscountCompensate, uid)

		local btnUse = gohelper.findChildButton(self.viewGO, string.format("#go_ui/current/right/#go_characteritem%s/#btn_use", i))

		if btnUse then
			local btnUseName = "#btn_use" .. tostring(i)

			self[btnUseName] = btnUse

			btnUse:AddClickListener(SummonMainLuckyBagView._btnopenluckbagOnClick, self, i)
		end

		local goHasGet = gohelper.findChild(self.viewGO, string.format("#go_ui/current/right/#go_characteritem%s/bg/#simage_alreadyget/go_hasget", i))

		if goHasGet then
			local goHasOpenName = "_gohasget" .. tostring(i)

			self[goHasOpenName] = goHasGet
		end

		local goOpenBg = gohelper.findChild(self.viewGO, string.format("#go_ui/current/right/#go_characteritem%s/bg/bg_opened", i))

		if goOpenBg then
			local goOpenBgName = "_goopenbg" .. tostring(i)

			self[goOpenBgName] = goOpenBg
		end

		local goNoOpenBg = gohelper.findChild(self.viewGO, string.format("#go_ui/current/right/#go_characteritem%s/bg/bg_unopen", i))

		if goNoOpenBg then
			local goNoOpenBgName = "_gonoopenbg" .. tostring(i)

			self[goNoOpenBgName] = goNoOpenBg
		end

		local iconStar = gohelper.findChildImage(self.viewGO, string.format("#go_ui/current/right/#go_characteritem%s/bg/icon_star", i))

		if iconStar then
			local iconStarName = "_iconstar" .. tostring(i)

			self[iconStarName] = iconStar
		end
	end
end

function SummonMainLuckyBagView:_btnopenluckbagOnClick(index)
	local curPool = SummonMainModel.instance:getCurPool()

	if not curPool or not self._luckyBagList then
		return
	end

	local luckyBagId = self._luckyBagList[index]

	if luckyBagId == nil then
		return
	end

	local poolId = curPool.id
	local isGot = SummonLuckyBagModel.instance:isLuckyBagGot(poolId, luckyBagId)

	if isGot and not SummonLuckyBagModel.instance:isLuckyBagOpened(poolId, luckyBagId) then
		ViewMgr.instance:openView(ViewName.SummonLuckyBagChoice, {
			poolId = poolId,
			luckyBagId = luckyBagId
		})
	end
end

function SummonMainLuckyBagView:_btnsummon1OnClick()
	if SummonController.instance:isInSummonGuide() then
		return
	end

	if self:checkNeedChooseLuckyBag() then
		return
	end

	SummonMainController.instance:summon1Action()
end

function SummonMainLuckyBagView:_btnsummon10OnClick()
	if self:checkNeedChooseLuckyBag() then
		return
	end

	if not self:checkRemainTimesEnough10() then
		return
	end

	SummonMainController.instance:summon10Action()
end

function SummonMainLuckyBagView:_summon10Confirm()
	local curPool = SummonMainModel.instance:getCurPool()

	if not curPool then
		return
	end

	SummonMainController.instance:sendStartSummon(curPool.id, 10, false, true)
end

function SummonMainLuckyBagView:checkRemainTimesEnough10()
	local curPool = SummonMainModel.instance:getCurPool()

	if curPool then
		local gachaMaxTimes = SummonLuckyBagModel.instance:getGachaRemainTimes(curPool.id)

		if gachaMaxTimes >= 10 then
			return true
		else
			GameFacade.showToast(ToastEnum.SummonLuckyBagLessThanSummon10)

			return false
		end
	end
end

function SummonMainLuckyBagView:_summon1Confirm()
	local curPool = SummonMainModel.instance:getCurPool()

	if not curPool then
		return
	end

	SummonMainController.instance:sendStartSummon(curPool.id, 1, false, true)
end

function SummonMainLuckyBagView:onClickLuckyBagDetail(index)
	local pool = SummonMainModel.instance:getCurPool()

	if not pool then
		return
	end

	if not self._luckyBagList then
		return
	end

	local luckyBagId = self._luckyBagList[index]

	if luckyBagId then
		SummonMainController.instance:openSummonDetail(pool, luckyBagId)
	end
end

function SummonMainLuckyBagView:onClickNewLayoutLuckyBagDetail(index)
	local pool = SummonMainModel.instance:getCurPool()

	if not pool or not self._allLuckyBagIds then
		return
	end

	local luckyBagId = self._allLuckyBagIds[index]

	if luckyBagId then
		SummonMainController.instance:openSummonDetail(pool, luckyBagId)
	end
end

function SummonMainLuckyBagView:onClickNewLayoutGotLuckyBag(index)
	local pool = SummonMainModel.instance:getCurPool()
	local luckyBagId = self._luckyBagList and self._luckyBagList[index]

	if not pool or not luckyBagId then
		return
	end

	if SummonLuckyBagModel.instance:isLuckyBagGot(pool.id, luckyBagId) and not SummonLuckyBagModel.instance:isLuckyBagOpened(pool.id, luckyBagId) then
		self:_btnopenluckbagOnClick(index)

		return
	end

	SummonMainController.instance:openSummonDetail(pool, luckyBagId)
end

function SummonMainLuckyBagView:refreshView()
	self.summonSuccess = false

	local list = SummonMainModel.instance:getList()

	if not list or #list <= 0 then
		gohelper.setActive(self._goui, false)

		return
	end

	self:refreshPoolUI()

	if self._pendingSwitchAnim then
		self._pendingSwitchAnim = false

		self._animRoot:Play(SummonEnum.SummonCharAnimationSwitch, 0, 0)
	end
end

function SummonMainLuckyBagView:refreshPoolUI()
	local pool = SummonMainModel.instance:getCurPool()

	if not pool then
		return
	end

	self:refreshLuckyBagList()
	self:refreshLuckyBagStatus(pool)
	self:refreshLuckyBagDetails(pool)
	self:refreshNewLayoutLuckyBagRedDot(pool)
	self:_refreshOpenTime()
end

function SummonMainLuckyBagView:refreshLuckyBagDetails(poolCo)
	if self._newdetailbtns then
		if self:isShowSelectedLuckyBag(poolCo) then
			self:refreshGotLuckyBagIcons()
		else
			self:refreshNewLayoutDetails(poolCo)
		end

		return
	end

	local luckyBagList = self._luckyBagList

	if luckyBagList and next(luckyBagList) then
		local len = #luckyBagList

		for i = 1, self._luckyBagCount do
			local btn = self:getLuckyBagDetailBtn(i)

			if btn ~= nil then
				gohelper.setActive(btn, i <= len)
			end

			local txtName = "_txtName" .. tostring(i)
			local txt = self[txtName]

			if txt ~= nil then
				gohelper.setActive(txt, i <= len)

				if i <= len then
					local luckyBagId = luckyBagList[i]
					local luckyBagCo = SummonConfig.instance:getLuckyBag(poolCo.id, luckyBagId)

					txt.text = luckyBagCo.name
				end
			end
		end
	end
end

SummonMainLuckyBagView.RemainTimesPosition = {
	NoLuckyBag = {
		x = -232.5,
		y = 113.9
	},
	ExistLuckyBag = {
		x = 140,
		y = 113.9
	}
}
SummonMainLuckyBagView.State = {
	NeedChoose = 1,
	Gacha = 2,
	AllOpened = 4,
	Got = 3
}

function SummonMainLuckyBagView:getLuckyBagState(poolCo)
	local poolId = poolCo.id

	if SummonLuckyBagModel.instance:needChooseLuckyBag(poolId) then
		return SummonMainLuckyBagView.State.NeedChoose
	end

	local isAllGot = true

	for _, luckyBagId in ipairs(self._luckyBagList) do
		if not SummonLuckyBagModel.instance:isLuckyBagGot(poolId, luckyBagId) then
			isAllGot = false

			break
		end
	end

	if not isAllGot then
		return SummonMainLuckyBagView.State.Gacha
	end

	for _, luckyBagId in ipairs(self._luckyBagList) do
		if not SummonLuckyBagModel.instance:isLuckyBagOpened(poolId, luckyBagId) then
			return SummonMainLuckyBagView.State.Got
		end
	end

	return SummonMainLuckyBagView.State.AllOpened
end

function SummonMainLuckyBagView:isShowSelectedLuckyBag(poolCo)
	return self:getLuckyBagState(poolCo) ~= SummonMainLuckyBagView.State.NeedChoose
end

function SummonMainLuckyBagView:refreshLuckyBagStatus(poolCo)
	local state = self:getLuckyBagState(poolCo)
	local isAllGot = state == SummonMainLuckyBagView.State.Got or state == SummonMainLuckyBagView.State.AllOpened

	gohelper.setActive(self._goluckybagbtns, isAllGot)

	local isNeedChoose = state == SummonMainLuckyBagView.State.NeedChoose

	gohelper.setActive(self._gosummonbtns, not isAllGot and not isNeedChoose)
	gohelper.setActive(self._goremaintimes, not isNeedChoose)

	if self._gounselect then
		local isShowSelected = self:isShowSelectedLuckyBag(poolCo)

		gohelper.setActive(self._gounselect, not isShowSelected)
		gohelper.setActive(self._goselected, isShowSelected)
	else
		self:setLuckyBagIconVfx()
	end

	if isAllGot then
		self:refreshGotStatus(poolCo)
	else
		self:refreshGachaStatus(poolCo)
	end
end

function SummonMainLuckyBagView:refreshNewLayoutDetails(poolCo)
	local bagIds = self._allLuckyBagIds or {}

	for i, btn in ipairs(self._newdetailbtns) do
		local luckyBagId = bagIds[i]

		gohelper.setActive(btn, luckyBagId ~= nil)

		if luckyBagId then
			self:_refreshBagIcon(self._newdetailicons[i], luckyBagId, i, self._newdetailiconpaths)

			local txtDesc = self._newdetailtxtdesc[i]
			local luckyBagCo = SummonConfig.instance:getLuckyBag(poolCo.id, luckyBagId)

			if txtDesc and luckyBagCo then
				txtDesc.text = SummonConfig.instance:getLuckyBagSampleName(poolCo.id, luckyBagId)
			end

			self:_refreshSurvivalIcon(i, luckyBagCo)
		end
	end
end

function SummonMainLuckyBagView:_refreshSurvivalIcon(index, luckyBagCo)
	local image = self._newdetailcaticons and self._newdetailcaticons[index]

	self:_setSurvivalIcon(image, luckyBagCo, self._newdetailcaticonnames, index)
end

function SummonMainLuckyBagView:_refreshGotSurvivalIcon(index, luckyBagCo)
	local image = self._newgotcaticons and self._newgotcaticons[index]

	self:_setSurvivalIcon(image, luckyBagCo, self._newgotcaticonnames, index)
end

function SummonMainLuckyBagView:_setSurvivalIcon(image, luckyBagCo, nameCaches, index)
	if not image then
		return
	end

	local survivalIcon = luckyBagCo and luckyBagCo.survivalIcon

	if string.nilorempty(survivalIcon) then
		gohelper.setActive(image.gameObject, false)

		return
	end

	gohelper.setActive(image.gameObject, true)

	if nameCaches[index] == survivalIcon then
		return
	end

	nameCaches[index] = survivalIcon

	SLFramework.UGUI.SingleImage.Get(image.gameObject):LoadImage(ResUrl.getSummonSurvivalIcon(survivalIcon))
end

function SummonMainLuckyBagView:_refreshBagIcon(simage, luckyBagId, index, pathCache)
	if not simage then
		return
	end

	local curPool = SummonMainModel.instance:getCurPool()
	local luckyBagCo = curPool and SummonConfig.instance:getLuckyBag(curPool.id, luckyBagId)

	if not luckyBagCo then
		return
	end

	local iconPath = ResUrl.getSummonCoverBg(luckyBagCo.icon)

	if pathCache[index] == iconPath then
		return
	end

	pathCache[index] = iconPath

	simage:LoadImage(iconPath)
end

function SummonMainLuckyBagView:refreshGotLuckyBagIcons()
	if not self._newgotroleicons then
		return
	end

	local poolId = SummonMainModel.instance:getCurId()

	for i, roleIcon in ipairs(self._newgotroleicons) do
		local luckyBagId = self._luckyBagList and self._luckyBagList[i]
		local luckyBagCo = luckyBagId and SummonConfig.instance:getLuckyBag(poolId, luckyBagId)
		local isShow = luckyBagCo ~= nil and not string.nilorempty(luckyBagCo.selectIcon)

		gohelper.setActive(roleIcon.gameObject, isShow)

		if isShow then
			self:_refreshSelectedGroupIcon(roleIcon, i, luckyBagCo, self._newgoticonpaths)

			local txtDesc = self._newgottxtdesc[i]

			if txtDesc then
				txtDesc.text = SummonConfig.instance:getLuckyBagSampleName(poolId, luckyBagId)
			end

			self:_refreshGotSurvivalIcon(i, luckyBagCo)
			self:_refreshNewLayoutGotStatus(poolId, i, luckyBagId)
		end
	end
end

function SummonMainLuckyBagView:_refreshNewLayoutGotStatus(poolId, index, luckyBagId)
	if not self._newgothasgets then
		return
	end

	self._luckyBagUseDic = self._luckyBagUseDic or {}

	local isGet = SummonLuckyBagModel.instance:isLuckyBagGot(poolId, luckyBagId)
	local isOpen = isGet and SummonLuckyBagModel.instance:isLuckyBagOpened(poolId, luckyBagId)

	gohelper.setActive(self._newgotvfx[index], isGet and not isOpen)
	gohelper.setActive(self._newgotalreadygets[index], isOpen)
	gohelper.setActive(self._newgothasgets[index], isOpen)
	gohelper.setActive(self._newgotopenbgs[index], isOpen)
	gohelper.setActive(self._newgotnoopenbgs[index], not isOpen)

	local iconStar = self._newgoticonstars[index]

	if iconStar then
		local color = iconStar.color

		color.a = isOpen and 0.5 or 1
		iconStar.color = color
	end

	if not isOpen then
		self._luckyBagUseDic[index] = 0
	end

	local animator = self._newgothasgetanims and self._newgothasgetanims[index]

	if not animator then
		return
	end

	if self._luckyBagUseDic[index] ~= nil and self._luckyBagUseDic[index] == 0 then
		self:removeEventCb(ViewMgr.instance, ViewEvent.OnCloseViewFinish, self.onViewCloseFinish, self)
		self:addEventCb(ViewMgr.instance, ViewEvent.OnCloseViewFinish, self.onViewCloseFinish, self)
	elseif isOpen then
		animator:Play("go_hasget_idle", 0, 0)
	end
end

function SummonMainLuckyBagView:_refreshSelectedGroupIcon(roleIcon, index, luckyBagCo, pathCache)
	if not roleIcon or not luckyBagCo then
		return
	end

	local iconPath = ResUrl.getSummonLuckyBagSelectedGroup(luckyBagCo.selectIcon)

	if pathCache[index] == iconPath then
		return
	end

	pathCache[index] = iconPath

	roleIcon:LoadImage(iconPath)
end

function SummonMainLuckyBagView:refreshGotStatus(poolCo)
	self:refreshGotLuckyBagIcons()

	local isOpenCount = 0

	for _, luckyBagId in ipairs(self._luckyBagList) do
		if SummonLuckyBagModel.instance:isLuckyBagOpened(poolCo.id, luckyBagId) then
			isOpenCount = isOpenCount + 1
		end
	end

	local getCount = SummonLuckyBagModel.instance:getLuckyGodCount(poolCo.id)
	local bagCount = #self._luckyBagList
	local isAllGet = bagCount <= getCount
	local isAllOpen = bagCount <= isOpenCount

	gohelper.setActive(self._goalreadyinvited, isAllOpen)
	gohelper.setActive(self._goinvite, not isAllOpen)
	gohelper.setActive(self._goremaintimes, not isAllGet)

	if not isAllGet then
		self:_setRemainTimesAnchor(SummonMainLuckyBagView.RemainTimesPosition.ExistLuckyBag)
		self:refreshRemainTimes(poolCo)
	end
end

function SummonMainLuckyBagView:refreshNewLayoutLuckyBagRedDot(poolCo)
	if not self._newgotreddots then
		return
	end

	local poolId = poolCo.id
	local redDotList = {}

	for i = 1, #self._newgotreddots do
		local luckyBagId = self._luckyBagList and self._luckyBagList[i]
		local isGet = luckyBagId ~= nil and SummonLuckyBagModel.instance:isLuckyBagGot(poolId, luckyBagId)
		local isOpen = isGet and SummonLuckyBagModel.instance:isLuckyBagOpened(poolId, luckyBagId)

		table.insert(redDotList, {
			time = 0,
			id = i,
			value = isGet and not isOpen and 1 or 0
		})
	end

	local reddotItemInfo = {
		replaceAll = true,
		defineId = RedDotEnum.DotNode.V3a3SkinDiscountCompensate,
		infos = redDotList
	}

	RedDotModel.instance:setRedDotInfo({
		reddotItemInfo
	})

	local refreshlist = {}
	local ids = RedDotModel.instance:_getAssociateRedDots(RedDotEnum.DotNode.V3a3SkinDiscountCompensate)

	for _, id in pairs(ids) do
		refreshlist[id] = true
	end

	RedDotController.instance:dispatchEvent(RedDotEvent.UpdateRelateDotInfo, refreshlist)
end

function SummonMainLuckyBagView:_setRemainTimesAnchor(pos)
	if self._gounselect or not self._rectremaintimes then
		return
	end

	recthelper.setAnchor(self._rectremaintimes, pos.x, pos.y)
end

function SummonMainLuckyBagView:refreshGachaStatus(poolCo)
	self:refreshCost()
	self:refreshFreeSummonButton(poolCo)
	self:_setRemainTimesAnchor(SummonMainLuckyBagView.RemainTimesPosition.NoLuckyBag)
	self:refreshRemainTimes(poolCo)
end

function SummonMainLuckyBagView:setLuckyBagIconVfx()
	local curPool = SummonMainModel.instance:getCurPool()
	local poolId = curPool.id
	local redDotList = {}

	for i, luckyBagId in ipairs(self._luckyBagList) do
		local goGotVfxName = "_gogotvfx" .. tostring(i)
		local goGotImageName = "_gogotimage" .. tostring(i)
		local isOpen = SummonLuckyBagModel.instance:isLuckyBagOpened(poolId, luckyBagId)
		local isGet = SummonLuckyBagModel.instance:isLuckyBagGot(poolId, luckyBagId)
		local goVfx = self[goGotVfxName]

		gohelper.setActive(goVfx, isGet and not isOpen)
		gohelper.setActive(self[goGotImageName], true)

		local goHasGet = self:getLuckyBagHaveGetGo(i)
		local btnUse = self:getLuckyBagUseBtn(i)

		gohelper.setActive(goHasGet, isGet and isOpen)
		gohelper.setActive(btnUse, isGet and not isOpen)

		local goOpenBgName = "_goopenbg" .. tostring(i)
		local goOpenBg = self[goOpenBgName]
		local goNoOpenBgName = "_gonoopenbg" .. tostring(i)
		local goNoOpenBg = self[goNoOpenBgName]
		local iconStarName = "_iconstar" .. tostring(i)
		local iconStar = self[iconStarName]

		gohelper.setActive(goOpenBg, isOpen)
		gohelper.setActive(goNoOpenBg, not isOpen)

		local alpha = not isOpen and 1 or 0.5
		local color = iconStar.color

		color.a = alpha
		iconStar.color = color

		local singleInfo = {
			time = 0,
			id = luckyBagId,
			value = isGet and not isOpen and 1 or 0
		}

		table.insert(redDotList, singleInfo)

		if not isOpen or not isGet then
			self._luckyBagUseDic[i] = 0
		end

		if isOpen and isGet then
			local goUseAnimName = "_animatorGet" .. tostring(i)
			local animator = self[goUseAnimName]

			if animator then
				if self._luckyBagUseDic[i] ~= nil and self._luckyBagUseDic[i] == 0 then
					self:removeEventCb(ViewMgr.instance, ViewEvent.OnCloseViewFinish, self.onViewCloseFinish, self)
					self:addEventCb(ViewMgr.instance, ViewEvent.OnCloseViewFinish, self.onViewCloseFinish, self)
				else
					animator:Play("go_hasget_idle", 0, 0)
				end
			end
		end
	end

	local reddotItemInfo = {
		replaceAll = true,
		defineId = RedDotEnum.DotNode.V3a3SkinDiscountCompensate,
		infos = redDotList
	}
	local redDotInfos = {
		reddotItemInfo
	}

	RedDotModel.instance:setRedDotInfo(redDotInfos)

	local refreshlist = {}
	local ids = RedDotModel.instance:_getAssociateRedDots(RedDotEnum.DotNode.V3a3SkinDiscountCompensate)

	for _, id in pairs(ids) do
		refreshlist[id] = true
	end

	RedDotController.instance:dispatchEvent(RedDotEvent.UpdateRelateDotInfo, refreshlist)
end

function SummonMainLuckyBagView:onViewCloseFinish(viewName)
	if viewName ~= ViewName.CharacterGetView then
		return
	end

	local curPool = SummonMainModel.instance:getCurPool()

	if not curPool then
		return
	end

	local poolId = curPool.id

	self._luckyBagUseDic = self._luckyBagUseDic or {}

	self:removeEventCb(ViewMgr.instance, ViewEvent.OnCloseViewFinish, self.onViewCloseFinish, self)

	for i, luckyBagId in ipairs(self._luckyBagList or {}) do
		local isOpen = SummonLuckyBagModel.instance:isLuckyBagOpened(poolId, luckyBagId)
		local isGet = SummonLuckyBagModel.instance:isLuckyBagGot(poolId, luckyBagId)

		if isOpen and isGet then
			local animator = self:_getLuckyBagHasGetAnimator(i)

			if animator then
				if self._luckyBagUseDic[i] ~= nil and self._luckyBagUseDic[i] == 0 then
					self._luckyBagUseDic[i] = 1

					animator:Play("go_hasget_in", 0, 0)
				else
					animator:Play("go_hasget_idle", 0, 0)
				end
			end
		end
	end
end

function SummonMainLuckyBagView:_getLuckyBagHasGetAnimator(index)
	local animator = self._newgothasgetanims and self._newgothasgetanims[index]

	if animator then
		return animator
	end

	return self["_animatorGet" .. tostring(index)]
end

function SummonMainLuckyBagView:refreshFreeSummonButton(poolCo)
	self._compFreeButton = self._compFreeButton or SummonFreeSingleGacha.New(self._btnsummon1.gameObject, poolCo.id)

	self._compFreeButton:refreshUI()
end

function SummonMainLuckyBagView:refreshRemainTimes(poolCo)
	local times = SummonConfig.getSummonSSRTimes(poolCo)
	local summonServerMO = SummonMainModel.instance:getPoolServerMO(poolCo.id)

	if summonServerMO and summonServerMO.luckyBagMO then
		self._txttimes.text = string.format("<size=36>%d</size>/%d", summonServerMO.luckyBagMO.notSSRCount, times)
	else
		self._txttimes.text = "-"
	end
end

function SummonMainLuckyBagView:refreshCost()
	local curPool = SummonMainModel.instance:getCurPool()

	if curPool then
		self:_refreshSingleCost(curPool.cost1, self._simagecurrency1, "_txtcurrency1")

		local gachaMaxTimes = SummonLuckyBagModel.instance:getGachaRemainTimes(curPool.id)

		if gachaMaxTimes and gachaMaxTimes >= 10 then
			ZProj.UGUIHelper.SetGrayscale(self._btnsummon10.gameObject, false)
			ZProj.UGUIHelper.SetGrayscale(self._simagecurrency10.gameObject, false)
		else
			ZProj.UGUIHelper.SetGrayscale(self._btnsummon10.gameObject, true)
			ZProj.UGUIHelper.SetGrayscale(self._simagecurrency10.gameObject, true)
		end

		self:_refreshSingleCost(curPool.cost10, self._simagecurrency10, "_txtcurrency10")
	end
end

function SummonMainLuckyBagView:_refreshSingleCost(costs, icon, numTxt)
	local cost_type, cost_id, cost_num = SummonMainModel.getCostByConfig(costs, true)
	local cost_icon = SummonMainModel.getSummonItemIcon(cost_type, cost_id)

	icon:LoadImage(cost_icon)

	local num = ItemModel.instance:getItemQuantity(cost_type, cost_id)
	local enough = cost_num <= num

	self[numTxt .. "1"].text = luaLang("multiple") .. cost_num
	self[numTxt .. "2"].text = ""
end

function SummonMainLuckyBagView:_refreshOpenTime()
	local curPool = SummonMainModel.instance:getCurPool()

	if not curPool then
		return
	end

	local poolMO = SummonMainModel.instance:getPoolServerMO(curPool.id)

	if poolMO ~= nil and poolMO.offlineTime ~= 0 and poolMO.offlineTime < TimeUtil.maxDateTimeStamp then
		local time = poolMO.offlineTime - ServerTime.now()

		self._txtdeadline.text = string.format(luaLang("summonmainequipprobup_deadline"), SummonModel.formatRemainTime(time))
	else
		self._txtdeadline.text = ""
	end
end

function SummonMainLuckyBagView:getLuckyBagDetailBtn(i)
	return self["_btnluckybag" .. tostring(i)]
end

function SummonMainLuckyBagView:getLuckyBagUseBtn(i)
	return self["#btn_use" .. tostring(i)]
end

function SummonMainLuckyBagView:getLuckyBagHaveGetGo(i)
	return self["_gohasget" .. tostring(i)]
end

function SummonMainLuckyBagView:onSummonFailed()
	self.summonSuccess = false

	self:refreshCost()
end

function SummonMainLuckyBagView:onSummonReply()
	self.summonSuccess = true
end

function SummonMainLuckyBagView:onItemChanged()
	if SummonController.instance.isWaitingSummonResult or self.summonSuccess then
		return
	end

	self:refreshCost()
end

return SummonMainLuckyBagView
