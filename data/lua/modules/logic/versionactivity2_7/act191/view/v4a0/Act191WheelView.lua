-- chunkname: @modules/logic/versionactivity2_7/act191/view/v4a0/Act191WheelView.lua

module("modules.logic.versionactivity2_7.act191.view.v4a0.Act191WheelView", package.seeall)

local Act191WheelView = class("Act191WheelView", BaseView)

function Act191WheelView:onInitView()
	self._goLeft = gohelper.findChild(self.viewGO, "#go_Left")
	self._btnBall = gohelper.findChildButtonWithAudio(self.viewGO, "#go_Left/#btn_Ball")
	self._btnLockArea = gohelper.findChildButtonWithAudio(self.viewGO, "#go_Left/#btn_LockArea")
	self._goBtnLockArea = gohelper.findChild(self.viewGO, "#go_Left/#btn_LockArea/#go_BtnLockArea")
	self._btnRecords = gohelper.findChildButtonWithAudio(self.viewGO, "#go_Left/#btn_Records")
	self._goSelectRecords = gohelper.findChild(self.viewGO, "#go_Left/#btn_Records/#go_SelectRecords")
	self._btnRotate = gohelper.findChildButtonWithAudio(self.viewGO, "#go_Left/#btn_Rotate")
	self._goPay = gohelper.findChild(self.viewGO, "#go_Left/#btn_Rotate/#go_Pay")
	self._txtPayCost = gohelper.findChildText(self.viewGO, "#go_Left/#btn_Rotate/#go_Pay/#txt_PayCost")
	self._goFree = gohelper.findChild(self.viewGO, "#go_Left/#btn_Rotate/#go_Free")
	self._txtFreeCount = gohelper.findChildText(self.viewGO, "#go_Left/#btn_Rotate/#go_Free/#txt_FreeCount")
	self._goBottom = gohelper.findChild(self.viewGO, "#go_Bottom")
	self._btnNext = gohelper.findChildButtonWithAudio(self.viewGO, "#go_Bottom/#btn_Next")
	self._goTeam = gohelper.findChild(self.viewGO, "#go_Bottom/#go_Team")
	self._goShop = gohelper.findChild(self.viewGO, "DragRoot/#go_Shop")
	self._goSellArea = gohelper.findChild(self.viewGO, "DragRoot/#go_Shop/#go_SellArea")
	self._btnFreshShop = gohelper.findChildButtonWithAudio(self.viewGO, "DragRoot/#go_Shop/#btn_FreshShop")
	self._txtFreshCost = gohelper.findChildText(self.viewGO, "DragRoot/#go_Shop/#btn_FreshShop/#txt_FreshCost")
	self._goFreeFresh = gohelper.findChild(self.viewGO, "DragRoot/#go_Shop/#btn_FreshShop/#go_FreeFresh")
	self._goFreshLock = gohelper.findChild(self.viewGO, "DragRoot/#go_Shop/#btn_FreshShop/#go_FreshLock")
	self._goShopItemRoot = gohelper.findChild(self.viewGO, "DragRoot/#go_Shop/#go_ShopItemRoot")
	self._goWheel = gohelper.findChild(self.viewGO, "DragRoot/#go_Wheel")
	self._goSlotInner = gohelper.findChild(self.viewGO, "DragRoot/#go_Wheel/Bg/SlotList/#go_SlotInner")
	self._goSlotOuter = gohelper.findChild(self.viewGO, "DragRoot/#go_Wheel/Bg/SlotList/#go_SlotOuter")
	self._goOutBallItem = gohelper.findChild(self.viewGO, "DragRoot/#go_Wheel/BallRoot/Root/#go_OutBallItem")
	self._goInnerRoot = gohelper.findChild(self.viewGO, "DragRoot/#go_Wheel/DragLayer/#go_InnerRoot")
	self._goInnerItem = gohelper.findChild(self.viewGO, "DragRoot/#go_Wheel/DragLayer/#go_InnerRoot/#go_InnerItem")
	self._goOuterRoot = gohelper.findChild(self.viewGO, "DragRoot/#go_Wheel/DragLayer/#go_OuterRoot")
	self._goOuterItem = gohelper.findChild(self.viewGO, "DragRoot/#go_Wheel/DragLayer/#go_OuterRoot/#go_OuterItem")
	self._goLock = gohelper.findChild(self.viewGO, "DragRoot/#go_Wheel/DragLayer/#go_Lock")
	self._goLockItem = gohelper.findChild(self.viewGO, "DragRoot/#go_Wheel/DragLayer/#go_Lock/#go_LockItem")
	self._goPrizeLight = gohelper.findChild(self.viewGO, "DragRoot/#go_Wheel/PrizeLayer/#go_PrizeLight")
	self._goGetLight = gohelper.findChild(self.viewGO, "DragRoot/#go_Wheel/GetLayer/#go_GetLight")
	self._goSelectLockBtns = gohelper.findChild(self.viewGO, "DragRoot/#go_Wheel/#go_SelectLockBtns")
	self._btnCancel = gohelper.findChildButtonWithAudio(self.viewGO, "DragRoot/#go_Wheel/#go_SelectLockBtns/#btn_Cancel")
	self._btnMove = gohelper.findChildButtonWithAudio(self.viewGO, "DragRoot/#go_Wheel/#go_SelectLockBtns/#btn_Move")
	self._goSelectLight = gohelper.findChild(self.viewGO, "DragRoot/#go_Wheel/#go_SelectLockBtns/SelectLights/#go_SelectLight")
	self._goLockFrame = gohelper.findChild(self.viewGO, "DragRoot/#go_Wheel/#go_LockFrame")
	self._goSkipTip = gohelper.findChild(self.viewGO, "DragRoot/#go_Wheel/#go_SkipTip")
	self._goWarehouse = gohelper.findChild(self.viewGO, "DragRoot/#go_Warehouse")
	self._txtWarehouse = gohelper.findChildText(self.viewGO, "DragRoot/#go_Warehouse/title/#txt_Warehouse")
	self._scrollWarehouse = gohelper.findChildScrollRect(self.viewGO, "DragRoot/#go_Warehouse/#scroll_Warehouse")
	self._goWarehouseItem = gohelper.findChild(self.viewGO, "DragRoot/#go_Warehouse/#scroll_Warehouse/Viewport/Content/#go_WarehouseItem")
	self._goWarehouseEmpty = gohelper.findChild(self.viewGO, "DragRoot/#go_Warehouse/#go_WarehouseEmpty")
	self._txtCoin = gohelper.findChildText(self.viewGO, "go_topright/Coin/#txt_Coin")
	self._txtreduce = gohelper.findChildText(self.viewGO, "go_topright/Coin/#txt_Coin/#txt_reduce")
	self._goSelectTips = gohelper.findChild(self.viewGO, "Tips/#go_SelectTips")
	self._goRewardTips = gohelper.findChild(self.viewGO, "Tips/#go_RewardTips")
	self._btnSelectLock = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_SelectLock")
	self._btnOpenResult = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_OpenResult")
	self._gotopleft = gohelper.findChild(self.viewGO, "#go_topleft")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function Act191WheelView:addEvents()
	self._btnBall:AddClickListener(self._btnBallOnClick, self)
	self._btnLockArea:AddClickListener(self._btnLockAreaOnClick, self)
	self._btnRecords:AddClickListener(self._btnRecordsOnClick, self)
	self._btnRotate:AddClickListener(self._btnRotateOnClick, self)
	self._btnNext:AddClickListener(self._btnNextOnClick, self)
	self._btnFreshShop:AddClickListener(self._btnFreshShopOnClick, self)
	self._btnCancel:AddClickListener(self._btnCancelOnClick, self)
	self._btnMove:AddClickListener(self._btnMoveOnClick, self)
	self._btnSelectLock:AddClickListener(self._btnSelectLockOnClick, self)
	self._btnOpenResult:AddClickListener(self._btnOpenResultOnClick, self)
end

function Act191WheelView:removeEvents()
	self._btnBall:RemoveClickListener()
	self._btnLockArea:RemoveClickListener()
	self._btnRecords:RemoveClickListener()
	self._btnRotate:RemoveClickListener()
	self._btnNext:RemoveClickListener()
	self._btnFreshShop:RemoveClickListener()
	self._btnCancel:RemoveClickListener()
	self._btnMove:RemoveClickListener()
	self._btnSelectLock:RemoveClickListener()
	self._btnOpenResult:RemoveClickListener()
end

function Act191WheelView:_btnOpenResultOnClick()
	AudioMgr.instance:trigger(AudioEnum4_2.Act191.stop_ui_xianjing_dqq_rotate)
	gohelper.setActive(self._btnOpenResult, false)
	gohelper.setActive(self._goRewardTips, false)
	gohelper.setActive(self._goSkipTip, false)
	gohelper.setActive(self._gotopleft, true)
	TaskDispatcher.cancelTask(self._dalayPlayRotate, self)
	TaskDispatcher.cancelTask(self._delayPlayReward, self)
	TaskDispatcher.cancelTask(self._delayAutoOpen, self)

	local coin = 0
	local enhance2Coin = 0
	local needGetView = false
	local hasEnhance = false

	for _, v in ipairs(self.rewardMos) do
		if v.type == Activity191Enum.WheelRewardType.Coin then
			coin = coin + v.coin
		elseif v.type == Activity191Enum.WheelRewardType.Enhance2Coin then
			enhance2Coin = enhance2Coin + v.coin
		else
			needGetView = true

			if v.type == Activity191Enum.WheelRewardType.Enhance then
				hasEnhance = true
			end
		end
	end

	self:_resetWheelStatus()
	self:updateShopInfo()
	self:refreshCoinRelative()

	self.hasEnhance = hasEnhance
	self.addEnhance2Coin = hasEnhance and 0 or enhance2Coin
	self.addCoin = coin + self.addEnhance2Coin

	if needGetView then
		ViewMgr.instance:openView(ViewName.Act191WheelGetView, self.rewardMos)
	else
		self:_showAddCoin()
	end

	if hasEnhance then
		self.teamComp:setNewEnhance()
	end
end

function Act191WheelView:_btnCancelOnClick()
	if self.selecting then
		self.selecting = false
		self._pendingLockBallSets = nil
		self._pendingRegionBeginPos = nil
		self._pendingRegionEndPos = nil

		self:refreshJustWheel()
		self:refreshSelectLock()
	end
end

function Act191WheelView:_btnMoveOnClick()
	local pendingSets = self._pendingLockBallSets
	local beginPos = self._pendingRegionBeginPos

	if not beginPos then
		return
	end

	if pendingSets then
		AudioMgr.instance:trigger(AudioEnum4_2.Act191.play_ui_xianjing_dqq_assemble)
		Activity191Rpc.instance:sendSet191RoulettePartsRequest(self.actId, Activity191Enum.WheelPartType.Ball, pendingSets)
	end

	Activity191Rpc.instance:sendSet191RouletteRegionRequest(self.actId, beginPos, self._pendingRegionEndPos, self.setRegionReply, self)

	self._pendingLockBallSets = nil
	self._pendingRegionBeginPos = nil
	self._pendingRegionEndPos = nil
	self.selecting = false

	self:refreshJustWheel()
end

function Act191WheelView:_btnSelectLockOnClick()
	if not self.selecting then
		return
	end

	local mousePosition = UnityEngine.Input.mousePosition
	local _, selectIndex = self:getWheelAreaByScreenPos(mousePosition)

	if not selectIndex then
		return
	end

	local half = math.floor((self.lockGridCnt - 1) / 2)
	local endIndex = selectIndex + self.lockGridCnt - 1 - half

	selectIndex = selectIndex - half
	selectIndex = (selectIndex - 1) % Activity191Enum.GridCount + 1
	endIndex = (endIndex - 1) % Activity191Enum.GridCount + 1
	self._pendingRegionBeginPos = selectIndex
	self._pendingRegionEndPos = endIndex

	local posSet = Activity191Helper.buildRingPosSet(selectIndex, endIndex)

	for i = 1, #self.selectLightList do
		gohelper.setActive(self.selectLightList[i], posSet[i])
	end

	gohelper.setActive(self._goLockFrame, true)
	gohelper.setActive(self._goBtnLockArea, true)

	local previewAngle = (selectIndex - 1) * Activity191Enum.SectorAngle - 90

	transformhelper.setLocalRotation(self._goLockFrame.transform, 0, 0, previewAngle)
	transformhelper.setLocalRotation(self._goBtnLockArea.transform, 0, 0, previewAngle)
	ZProj.UGUIHelper.SetGrayscale(self._btnMove.gameObject, false)
end

function Act191WheelView:beginLockRegionSelect(sets)
	self.anim:Play("wheel", 0, 0)

	self._pendingLockBallSets = sets
	self._pendingRegionBeginPos = nil
	self._pendingRegionEndPos = nil

	ZProj.UGUIHelper.SetGrayscale(self._btnMove.gameObject, true)

	self.selecting = true

	self:refreshJustWheel()
end

function Act191WheelView:setRegionReply()
	self:refreshSelectLock()
end

function Act191WheelView:_btnRecordsOnClick()
	ViewMgr.instance:openView(ViewName.Act191WheelRecordsView)
	gohelper.setActive(self._goSelectRecords, true)
end

function Act191WheelView:_btnRotateOnClick()
	if self.waiting then
		return
	end

	if self.shopInfo.rotateNum >= self.rotateCntLimit then
		GameFacade.showToast(ToastEnum.Act191WheelRotateMax)

		return
	end

	if self.gameInfo.coin < self:getRotateCost() then
		GameFacade.showToast(ToastEnum.Act174CoinNotEnough)

		return
	end

	if self.roulette:hasLockBall() and self.roulette.region.beginPos == 0 then
		return
	end

	Activity191Rpc.instance:sendStart191RouletteRequest(self.actId, self.startRouletteReply, self)

	self.waiting = true
end

function Act191WheelView:_btnLockAreaOnClick()
	if not self.roulette:hasLockBall() then
		return
	end

	self:beginLockRegionSelect(nil)
end

function Act191WheelView:_btnBallOnClick()
	ViewMgr.instance:openView(ViewName.Act191BallEquipView)
end

function Act191WheelView:_btnFreshShopOnClick()
	if self.freshing then
		return
	end

	if self.gameInfo.coin < self:getFreshShopCost() then
		GameFacade.showToast(ToastEnum.Act174CoinNotEnough)

		return
	end

	self.freshing = true

	Activity191Rpc.instance:sendFresh191RouletteShopRequest(self.actId, self.freshShopReply, self)
end

function Act191WheelView:_btnNextOnClick()
	if self.isLeaving then
		return
	end

	self.isLeaving = true

	Activity191Rpc.instance:sendLeave191RouletteRequest(self.actId, self.onLeaveShop, self)
end

function Act191WheelView:onLeaveShop(_, resultCode)
	if resultCode == 0 then
		Activity191Controller.instance:nextStep()
		ViewMgr.instance:closeView(self.viewName)
	end

	self.isLeaving = false
end

function Act191WheelView:_editableInitView()
	local teamPrefab = self:getResInst(Activity191Enum.PrefabPath.TeamComp, self._goTeam)

	self.teamComp = MonoHelper.addNoUpdateLuaComOnceToGo(teamPrefab, Act191TeamComp, self)
	self.layoutWarehouse = self._scrollWarehouse:GetComponentInChildren(gohelper.Type_HorizontalLayoutGroup)

	gohelper.setActive(self._goSelectLight, false)
	gohelper.setActive(self._goWarehouseItem, false)
	gohelper.setActive(self._goOuterItem, false)
	gohelper.setActive(self._goInnerItem, false)
	gohelper.setActive(self._goOutBallItem, false)

	self.actId = Activity191Model.instance:getActId()
	self.rotateCntLimit = tonumber(Activity191Config.instance:getRouletteConstValue(Activity191Enum.RouletteConst.RotateCntLimit))

	self:initWheelGeometry()
	self:initSingleItem()
	self:initBallItem()
	self:initShopItem()

	self.warehouseItems = {}
	self.outerItems = {}
	self.innerItems = {}
	self.lockGridCnt = tonumber(Activity191Config.instance:getRouletteConstValue(Activity191Enum.RouletteConst.LockBallGridCnt))
	self.anim = gohelper.findComponentAnim(self.viewGO)
	self._animEvent_ball = gohelper.onceAddComponent(self.viewGO, gohelper.Type_AnimationEventWrap)

	self._animEvent_ball:AddEventListener("ball_result", self._setBallResult, self)

	self.goPreInnerArea = gohelper.findChild(self._goWheel, "Bg/Pre_InnerArea")
	self.goPreOuterArea = gohelper.findChild(self._goWheel, "Bg/Pre_OuterArea")
	self.goPreBallArea = gohelper.findChild(self._goWheel, "Bg/Pre_BallArea")

	gohelper.setActive(self.goPreInnerArea, false)
	gohelper.setActive(self.goPreOuterArea, false)
	gohelper.setActive(self.goPreBallArea, false)

	self.animShop = gohelper.findComponentAnim(self._goShop)
	self.effectCoinAdd = gohelper.findChild(self.viewGO, "go_topright/Coin/#effect_CoinAdd")
	self.effectCoinSub = gohelper.findChild(self.viewGO, "go_topright/Coin/#effect_CoinSub")
	self.effectCoinPre = gohelper.findChild(self.viewGO, "go_topright/Coin/#effect_CoinPre")
	self._coinTweenId = nil

	gohelper.setActive(self._txtreduce, false)
end

function Act191WheelView:setPreLightVisible(partType, visible)
	if partType == Activity191Enum.WheelPartType.Outer then
		gohelper.setActive(self.goPreOuterArea, visible)
	elseif partType == Activity191Enum.WheelPartType.Inner then
		gohelper.setActive(self.goPreInnerArea, visible)
	elseif partType == Activity191Enum.WheelPartType.Ball then
		gohelper.setActive(self.goPreBallArea, visible)
	end
end

function Act191WheelView:startRouletteReply(_, resultCode, msg)
	self.waiting = false

	if resultCode ~= 0 then
		return
	end

	self.ballPos2Uids = {}

	for _, v in ipairs(msg.results) do
		if not self.ballPos2Uids[v.position] then
			self.ballPos2Uids[v.position] = {}
		end

		table.insert(self.ballPos2Uids[v.position], v.ballUid)
	end

	self.rewardMos = GameUtil.rpcInfosToList(msg.rewards, Act191RouletteRewardMo)
	self.hasBigReward = msg.hasBigReward

	gohelper.setActive(self._goRewardTips, self.hasBigReward)
	gohelper.setActive(self._gotopleft, false)
	gohelper.setActive(self._goSkipTip, true)
	gohelper.setActive(self._btnOpenResult, true)
	AudioMgr.instance:trigger(AudioEnum4_2.Act191.play_ui_xianjing_dqq_rotate)
	self.anim:Play("wheel")
	TaskDispatcher.runDelay(self._dalayPlayRotate, self, 0.6)
end

function Act191WheelView:_setBallResult()
	local useLight = 1
	local lightTrans = self.hasBigReward and self.prizeLightTrans or self.getLightTrans

	for position, uids in pairs(self.ballPos2Uids) do
		local rotations = Act191WheelView.calBallRotations(position, #uids)

		for i, uid in ipairs(uids) do
			local item = self.wheelBallItemMap[uid]

			if item then
				item:setRotation(rotations[i])
				transformhelper.setLocalRotation(lightTrans[useLight], 0, 0, rotations[i])
				gohelper.setActive(lightTrans[useLight], true)

				useLight = useLight + 1
			end
		end
	end
end

function Act191WheelView:_dalayPlayRotate()
	self.anim:Play("rotate", 0, 0)
	TaskDispatcher.runDelay(self._delayPlayReward, self, 2.8)
end

function Act191WheelView:_delayPlayReward()
	for _, item in pairs(self.wheelBallItemMap) do
		item:showVX(true, self.hasBigReward)
	end

	local animName = self.hasBigReward and "prize" or "get"

	self.anim:Play(animName, 0, 0)
	TaskDispatcher.runDelay(self._delayAutoOpen, self, 2.5)
end

function Act191WheelView:_delayAutoOpen()
	self:_btnOpenResultOnClick()
end

function Act191WheelView:_showAddCoin()
	if self._coinTweenId then
		ZProj.TweenHelper.KillById(self._coinTweenId)

		self._coinTweenId = nil
	end

	local endCoin = self.gameInfo.coin

	if self.addCoin == 0 then
		self._txtCoin.text = endCoin

		return
	end

	if self.addEnhance2Coin > 0 then
		GameFacade.showToast(ToastEnum.Act191WheelEnhanceFull)
	end

	local startCoin = endCoin - self.addCoin

	self._txtCoin.text = startCoin
	self._coinTweenId = ZProj.TweenHelper.DOTweenFloat(startCoin, endCoin, 0.5, self.onCoinTweenUpdate, self.onCoinTweenDone, self, nil, EaseType.OutQuart)
end

function Act191WheelView:onCoinTweenUpdate(value)
	self._txtCoin.text = math.floor(value)
end

function Act191WheelView:onCoinTweenDone()
	self._coinTweenId = nil
	self._txtCoin.text = self.gameInfo.coin
end

function Act191WheelView:_resetWheelStatus()
	local useLight = 1
	local lightTrans = self.hasBigReward and self.prizeLightTrans or self.getLightTrans

	for _, item in pairs(self.wheelBallItemMap) do
		item:setRotation()
		item:showVX(false)
		gohelper.setActive(lightTrans[useLight], false)

		useLight = useLight + 1
	end

	self.anim:Play("open", 0, 1)
end

function Act191WheelView:onOpen()
	self:addEventCb(ViewMgr.instance, ViewEvent.OnCloseModalViewFinish, self.onCloseModalView, self)
	self:addEventCb(Activity191Controller.instance, Activity191Event.RefreshRouletteShop, self.refreshShop, self)
	self:addEventCb(Activity191Controller.instance, Activity191Event.RefreshRouletteWarehouse, self.refreshWarehouse, self)
	self:addEventCb(Activity191Controller.instance, Activity191Event.RefreshRouletteWheel, self.onRefreshRouletteWheel, self)
	self:addEventCb(Activity191Controller.instance, Activity191Event.CoinChange, self.onCoinChange, self)

	self.gameInfo = Activity191Model.instance:getActInfo().gameInfo
	self.rouletteInfo = self.gameInfo and self.gameInfo.rouletteInfo
	self.roulette = self.rouletteInfo and self.rouletteInfo.roulette

	self:refreshShop()
	self:refreshWarehouse()
	self:refreshWheel()
	self:refreshSelectLock()
	self.viewContainer.navigateView:setOverrideClose(self._overrideCloseFunc, self)
end

function Act191WheelView:_overrideCloseFunc()
	if self.selecting then
		self:_btnCancelOnClick()

		return
	end

	self:closeThis()
end

function Act191WheelView:onOpenFinish()
	self.anim.enabled = true
end

function Act191WheelView:onDestroyView()
	self._animEvent_ball:RemoveEventListener("ball_result")
	TaskDispatcher.cancelTask(self._dalayPlayRotate, self)
	TaskDispatcher.cancelTask(self._delayPlayReward, self)
	TaskDispatcher.cancelTask(self._delayAutoOpen, self)
	TaskDispatcher.cancelTask(self.refreshShop, self)

	if self._coinTweenId then
		ZProj.TweenHelper.KillById(self._coinTweenId)

		self._coinTweenId = nil
	end

	GameUtil.setActiveUIBlock("Act191WheelView", false, true)
end

function Act191WheelView:refreshCoinRelative()
	self._txtCoin.text = self.gameInfo.coin

	local cost = self:getFreshShopCost()
	local costStr = cost > self.gameInfo.coin and string.format("<#D97373>%d</color>", cost) or cost

	self._txtFreshCost.text = costStr

	gohelper.setActive(self._goFreeFresh, cost == 0)
	self:refreshRotateCost()
end

function Act191WheelView:updateShopInfo()
	local nodeInfo = self.gameInfo:getNodeDetailMo()

	self.shopInfo = nodeInfo and nodeInfo.rouletteShop
end

function Act191WheelView:refreshShop()
	self:updateShopInfo()

	if self.shopInfo then
		for k, v in ipairs(self.shopItemList) do
			local goodsMo = self.shopInfo.goods[k]

			if goodsMo then
				v:setData(goodsMo)
			end

			gohelper.setActive(v.go, goodsMo)
		end
	end

	self:refreshCoinRelative()
end

function Act191WheelView:refreshWarehouse()
	local parts = self.rouletteInfo.parts

	for i = 1, #parts do
		local partMo = parts[i]
		local item = self.warehouseItems[i]

		if not item then
			local go = gohelper.cloneInPlace(self._goWarehouseItem)

			item = MonoHelper.addNoUpdateLuaComOnceToGo(go, Act191WheelWarehouseItem, self)
			self.warehouseItems[i] = item
		end

		item:setData(partMo)
		gohelper.setActive(item.go, true)
	end

	for i = #parts + 1, #self.warehouseItems do
		gohelper.setActive(self.warehouseItems[i].go, false)
	end

	self:refreshCoinRelative()

	local txt = string.format("%d/%d", #parts, self.rouletteInfo:getWarehouseLimitCount())

	self._txtWarehouse.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("act191warehouse"), txt)

	gohelper.setActive(self._goWarehouseEmpty, #parts == 0)
end

function Act191WheelView:onRefreshRouletteWheel()
	self._outerChangedUids = self.roulette:popChangedUids(Activity191Enum.WheelPartType.Outer)
	self._innerChangedUids = self.roulette:popChangedUids(Activity191Enum.WheelPartType.Inner)
	self._ballChangedUids = self.roulette:popChangedUids(Activity191Enum.WheelPartType.Ball)

	self:refreshWheel()
end

function Act191WheelView:refreshWheel()
	local outerChanged = self._outerChangedUids
	local innerChanged = self._innerChangedUids

	self._outerChangedUids = nil
	self._innerChangedUids = nil

	self:refreshBall()

	local outerRings = self.roulette.outerRing

	for k, v in ipairs(outerRings) do
		local item = self.outerItems[k]

		if not item then
			local go = gohelper.cloneInPlace(self._goOuterItem)

			item = MonoHelper.addNoUpdateLuaComOnceToGo(go, Act191WheelOuterItem, self)
			self.outerItems[k] = item
		end

		item:setData(v)
		gohelper.setActive(item.go, true)

		if outerChanged and outerChanged[v.parts.uid] then
			item:playAdd()
		end
	end

	for i = #outerRings + 1, #self.outerItems do
		gohelper.setActive(self.outerItems[i].go, false)
	end

	local innerRings = self.roulette.innerRing

	for k, v in ipairs(innerRings) do
		local item = self.innerItems[k]

		if not item then
			local go = gohelper.cloneInPlace(self._goInnerItem)

			item = MonoHelper.addNoUpdateLuaComOnceToGo(go, Act191WheelInnerItem, self)
			self.innerItems[k] = item
		end

		item:setData(v)
		gohelper.setActive(item.go, true)

		if innerChanged and innerChanged[v.parts.uid] then
			item:playAdd()
		end
	end

	for i = #innerRings + 1, #self.innerItems do
		gohelper.setActive(self.innerItems[i].go, false)
	end
end

function Act191WheelView:refreshRotateCost()
	local freeNum = self.shopInfo.freeRotateNum

	if freeNum > 0 then
		self._txtFreeCount.text = freeNum
	else
		local cost = self:getRotateCost()
		local costStr = cost > self.gameInfo.coin and string.format("<#D97373>%d</color>", cost) or cost

		self._txtPayCost.text = costStr
	end

	gohelper.setActive(self._goPay, freeNum == 0)
	gohelper.setActive(self._goFree, freeNum > 0)
end

function Act191WheelView:refreshBall()
	local ballChanged = self._ballChangedUids

	self._ballChangedUids = nil

	local count = #self.roulette.balls

	for k, image in ipairs(self.slotBallImgs) do
		local spanMo = self.roulette.balls[k]

		if spanMo and spanMo.parts.config then
			local resName = spanMo.parts.config.res .. "_2"

			UISpriteSetMgr.instance:setAct1742Sprite(image, resName)

			if ballChanged and ballChanged[spanMo.parts.uid] then
				self.slotBallAnims[k]:Play("add", 0, 0)
			end
		end

		gohelper.setActive(image, spanMo)
	end

	local rotations = Act191WheelView.calBallRotations(7, count)

	self.wheelBallItemMap = {}

	for i = 1, #self.wheelBallItems do
		local item = self.wheelBallItems[i]

		if rotations[i] then
			local spanMo = self.roulette.balls[i]

			if spanMo and spanMo.parts.config then
				item:setData(rotations[i], spanMo.parts.config)

				self.wheelBallItemMap[spanMo.parts.uid] = item

				gohelper.setActive(item.go, true)

				if ballChanged and ballChanged[spanMo.parts.uid] then
					item:playAdd()
				end
			else
				gohelper.setActive(item.go, false)
			end
		else
			gohelper.setActive(item.go, false)
		end
	end

	gohelper.setActive(self._btnLockArea, self.roulette:hasLockBall())

	if not self.selecting then
		self:refreshSelectLock()
	end
end

function Act191WheelView:initBallItem()
	self.ballCntMax = tonumber(Activity191Config.instance:getRouletteConstValue(Activity191Enum.RouletteConst.BallCntMax))
	self.slotBallImgs = self:getUserDataTb_()
	self.slotBallAnims = self:getUserDataTb_()
	self.wheelBallItems = {}
	self.getLightTrans = self:getUserDataTb_()
	self.prizeLightTrans = self:getUserDataTb_()

	for i = 1, self.ballCntMax do
		local goBall = gohelper.findChild(self._btnBall.gameObject, "Balls/ball" .. i)

		self.slotBallImgs[i] = gohelper.findChildImage(goBall, "image_Ball")
		self.slotBallAnims[i] = gohelper.findComponentAnim(goBall)

		local go = gohelper.cloneInPlace(self._goOutBallItem)
		local item = MonoHelper.addNoUpdateLuaComOnceToGo(go, Act191WheelBallItem, self)

		self.wheelBallItems[i] = item

		local goGetLight = gohelper.cloneInPlace(self._goGetLight)
		local goPrizeLight = gohelper.cloneInPlace(self._goPrizeLight)

		self.getLightTrans[i] = goGetLight.transform
		self.prizeLightTrans[i] = goPrizeLight.transform
	end
end

function Act191WheelView:initShopItem()
	self.shopItemList = {}

	for i = 1, 6 do
		local go = gohelper.findChild(self._goShopItemRoot, "ShopItem" .. i)
		local item = MonoHelper.addNoUpdateLuaComOnceToGo(go, Act191WheelShopItem, self)

		self.shopItemList[i] = item
	end
end

function Act191WheelView:initSingleItem()
	self._goPreLightOuter = gohelper.findChild(self._goWheel, "PreLightLayer/PreLightOuter")
	self._goPreLightInner = gohelper.findChild(self._goWheel, "PreLightLayer/PreLightInner")

	local slotCnt = 360 / Activity191Enum.SectorAngle
	local baseAngle = -90 + Activity191Enum.SectorAngle / 2

	self.slotInnerList = {}
	self.slotOuterList = {}
	self.selectLightList = {}
	self.preLightInnerList = {}
	self.preLightOuterList = {}

	for i = 1, slotCnt do
		local angle = (i - 1) * Activity191Enum.SectorAngle + baseAngle
		local goInner = gohelper.cloneInPlace(self._goSlotInner)

		transformhelper.setLocalRotation(goInner.transform, 0, 0, angle)

		self.slotInnerList[i] = goInner

		local goOuter = gohelper.cloneInPlace(self._goSlotOuter)

		transformhelper.setLocalRotation(goOuter.transform, 0, 0, angle)

		self.slotOuterList[i] = goOuter

		local goSelectLight = gohelper.cloneInPlace(self._goSelectLight)

		transformhelper.setLocalRotation(goSelectLight.transform, 0, 0, angle)

		self.selectLightList[i] = goSelectLight

		local goPreLightInner = gohelper.cloneInPlace(self._goPreLightInner)

		transformhelper.setLocalRotation(goPreLightInner.transform, 0, 0, angle)

		self.preLightInnerList[i] = goPreLightInner

		local goPreLightOuter = gohelper.cloneInPlace(self._goPreLightOuter)

		transformhelper.setLocalRotation(goPreLightOuter.transform, 0, 0, angle)

		self.preLightOuterList[i] = goPreLightOuter
	end

	gohelper.setActive(self._goSlotInner, false)
	gohelper.setActive(self._goSlotOuter, false)
	gohelper.setActive(self._goSelectLight, false)
end

function Act191WheelView:getFreshShopCost()
	if self.shopInfo.freeRefreshNum > 0 then
		return 0
	end

	local freshNum = self.shopInfo.shopRefreshNum

	if not self.freshCostList then
		local costStr = Activity191Config.instance:getRouletteConstValue(Activity191Enum.RouletteConst.RefreshCost)

		self.freshCostList = GameUtil.splitString2(costStr, true)
	end

	for i = #self.freshCostList, 1, -1 do
		local freshArr = self.freshCostList[i]

		if freshArr[1] <= freshNum + 1 then
			return freshArr[2]
		end
	end

	logWarn("Act191WheelView getFreshShopCost 未命中RefreshCost档位，取最后一档兜底")

	local lastArr = self.freshCostList[#self.freshCostList]

	return lastArr and lastArr[2]
end

function Act191WheelView:getRotateCost()
	if self.shopInfo.freeRotateNum > 0 then
		return 0
	end

	local rotateCnt = self.shopInfo.rotateNum

	if not self.rotateCostList then
		local costStr = Activity191Config.instance:getRouletteConstValue(Activity191Enum.RouletteConst.RotateCost)

		self.rotateCostList = GameUtil.splitString2(costStr, true)
	end

	for i = #self.rotateCostList, 1, -1 do
		local rotateArr = self.rotateCostList[i]

		if rotateArr[1] <= rotateCnt + 1 then
			return rotateArr[2]
		end
	end

	logWarn("Act191WheelView getRotateCost 未命中RotateCost档位，取最后一档兜底")

	local lastArr = self.rotateCostList[#self.rotateCostList]

	return lastArr and lastArr[2]
end

function Act191WheelView:refreshJustWheel()
	local name = self.selecting and "wheel" or "back"

	self.anim:Play(name, 0, 0)
	gohelper.setActive(self._goSelectLockBtns, self.selecting)
	gohelper.setActive(self._goSelectTips, self.selecting)
	gohelper.setActive(self._btnSelectLock, self.selecting)
end

function Act191WheelView:refreshSelectLock()
	local beginPos = self.roulette.region.beginPos
	local endPos = self.roulette.region.endPos

	ZProj.UGUIHelper.SetGrayscale(self._btnMove.gameObject, beginPos == 0)
	gohelper.setActive(self._goLockFrame, beginPos ~= 0)
	gohelper.setActive(self._goBtnLockArea, beginPos ~= 0)

	if beginPos ~= 0 then
		local lockAreaAngle = (beginPos - 1) * Activity191Enum.SectorAngle - 90

		transformhelper.setLocalRotation(self._goLockFrame.transform, 0, 0, lockAreaAngle)
		transformhelper.setLocalRotation(self._goBtnLockArea.transform, 0, 0, lockAreaAngle)
	end

	if beginPos ~= 0 then
		local posSet = Activity191Helper.buildRingPosSet(beginPos, endPos)

		for i = 1, #self.selectLightList do
			gohelper.setActive(self.selectLightList[i], posSet[i])
		end
	else
		for i = 1, #self.selectLightList do
			gohelper.setActive(self.selectLightList[i], false)
		end
	end
end

function Act191WheelView:onCloseModalView(viewName)
	if viewName == ViewName.Act191WheelRecordsView then
		gohelper.setActive(self._goSelectRecords, false)
	elseif viewName == ViewName.Act191WheelGetView and self.addCoin ~= 0 then
		self:_showAddCoin()
	end
end

function Act191WheelView:setPutArea(partType, indexList)
	local lightList = partType == Activity191Enum.WheelPartType.Outer and self.preLightOuterList or self.preLightInnerList

	if indexList then
		local indexDic = GameUtil.listToDict(indexList)

		for i = 1, #lightList do
			gohelper.setActive(lightList[i], indexDic[i])
		end
	else
		for i = 1, #lightList do
			gohelper.setActive(lightList[i], false)
		end
	end
end

function Act191WheelView:freshShopReply(_, resultCode)
	self.freshing = false

	if resultCode == 0 then
		self.animShop:Play("switch", 0, 0)
		TaskDispatcher.runDelay(self.refreshShop, self, 0.16)
	end
end

function Act191WheelView:onCoinChange(value)
	local effectGo = value < 0 and self.effectCoinSub or self.effectCoinAdd

	gohelper.setActive(effectGo, false)
	gohelper.setActive(effectGo, true)
end

function Act191WheelView:setDragStatus(dragging, partType)
	if dragging then
		gohelper.setAsLastSibling(self._goWheel)

		local goRoot = partType == Activity191Enum.WheelPartType.Outer and self._goOuterRoot or self._goInnerRoot

		gohelper.setAsLastSibling(goRoot)
	end

	self:setPreLightVisible(partType, dragging)
end

function Act191WheelView:setCoinPreview(show, value)
	if show then
		self._txtreduce.text = value * -1
	end

	gohelper.setActive(self._txtreduce, show)
end

function Act191WheelView:initWheelGeometry()
	self._innerRadius = 235
	self._outerRadius = 432
	self._ballRadius = 500
end

function Act191WheelView:getWheelAreaByScreenPos(screenPos)
	local localPos = recthelper.screenPosToAnchorPos(screenPos, self._goWheel.transform)
	local x = localPos.x
	local y = localPos.y
	local radius = math.sqrt(x * x + y * y)

	if radius > self._ballRadius then
		return nil, nil
	end

	if radius > self._outerRadius then
		return Activity191Enum.WheelPartType.Ball, nil
	end

	local partType

	if radius > self._innerRadius then
		partType = Activity191Enum.WheelPartType.Outer
	else
		partType = Activity191Enum.WheelPartType.Inner
	end

	local angle = math.deg(math.atan2(y, x))

	if angle < 0 then
		angle = angle + 360
	end

	return partType, math.floor(angle / Activity191Enum.SectorAngle) + 1
end

function Act191WheelView:isScreenPosInWarehouse(screenPos)
	return recthelper.screenPosInRect(self._goWarehouse.transform, nil, screenPos.x, screenPos.y)
end

function Act191WheelView.calBallRotations(blockIndex, count)
	local angle = Activity191Enum.SectorAngle
	local middleRotation = (blockIndex - 1) * angle + angle / 2
	local singleRotation = angle / 4
	local rotations = {}

	for i = 1, count do
		rotations[i] = middleRotation + (i - (count + 1) / 2) * singleRotation - 90
	end

	return rotations
end

return Act191WheelView
