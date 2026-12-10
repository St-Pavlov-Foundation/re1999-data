-- chunkname: @modules/logic/college/view/order/CollegeOrderInfoItem.lua

module("modules.logic.college.view.order.CollegeOrderInfoItem", package.seeall)

local CollegeOrderInfoItem = class("CollegeOrderInfoItem", LuaCompBase)

function CollegeOrderInfoItem:init(go)
	self._simagebg = gohelper.findChildSingleImage(go, "#image_bg")
	self._goEffectR = gohelper.findChild(go, "#image_bg/#R")
	self._goEffectSR = gohelper.findChild(go, "#image_bg/#SR")
	self._goEffectSSR = gohelper.findChild(go, "#image_bg/#SSR")
	self._txttitle = gohelper.findChildTextMesh(go, "#txt_title")
	self._txtdesc = gohelper.findChildTextMesh(go, "#txt_desc")
	self._goheroitem = gohelper.findChild(go, "#go_hero/#go_item")
	self._btnRefresh = gohelper.findChildButtonWithAudio(go, "#btn_refresh")
	self._goCostRow = gohelper.findChild(go, "#btn_refresh/#go_CostRow")
	self._goFinish = gohelper.findChild(go, "#go_finish")
	self._goRound = gohelper.findChild(go, "#go_round")
	self._goOper = gohelper.findChild(go, "#go_oper")
	self._goCondition = gohelper.findChild(go, "#go_oper/#go_condition")
	self._btnOk = gohelper.findChildButtonWithAudio(go, "#go_oper/#btn_ok")
	self._btnCancel = gohelper.findChildButtonWithAudio(go, "#go_oper/#btn_cancel")
	self._gocostRound = gohelper.findChild(go, "#go_round/#go_cost")
	self._txtcostRound = gohelper.findChildTextMesh(go, "#go_round/#go_cost/txt")
	self._gofinishRound = gohelper.findChild(go, "#go_round/#go_finish")
	self._txtfinishRound = gohelper.findChildTextMesh(go, "#go_round/#go_finish/txt")
	self._gocondiotion = gohelper.findChild(go, "#scroll_condition/Viewport/#go_condition/#go_item")
	self._gorewarditem = gohelper.findChild(go, "#scroll_reward/Viewport/#go_reward/#go_item")
	self._anim = gohelper.findComponentAnim(go)
	self._startAnimator = gohelper.findComponentAnim(gohelper.findChild(go, "#go_StartEffect"))
	self._costComp = CollegeResCostComp.Get(self._goCostRow, CollegeEnum.ItemCostColorType.Order)

	local buildingMo = CollegeModel.instance:getBuildingMoByType(CollegeEnum.BuildingType.Market)

	self._cost = GameUtil.splitString2(buildingMo.co.param, true, "&", ":") or {}

	self._costComp:onUpdateMO(self._cost)
end

function CollegeOrderInfoItem:addEventListeners()
	self._btnRefresh:AddClickListener(self._refreshOrder, self)
	self._btnOk:AddClickListener(self._startOrder, self)
	self._btnCancel:AddClickListener(self._cancelOrder, self)
	CollegeController.instance:registerCallback(CollegeEvent.OrderDispatcherSelect, self._onCharacterSelect, self)
end

function CollegeOrderInfoItem:removeEventListeners()
	self._btnRefresh:RemoveClickListener()
	self._btnOk:RemoveClickListener()
	self._btnCancel:RemoveClickListener()
	CollegeController.instance:unregisterCallback(CollegeEvent.OrderDispatcherSelect, self._onCharacterSelect, self)
end

function CollegeOrderInfoItem:updateInfo(orderMo, index, started)
	if started or self._index ~= index then
		self._startAnimator:Play(started and "leveup" or "idle", 0, 0)
	end

	self._conditionIds = {}

	if not string.nilorempty(orderMo.co.conditions) then
		self._conditionIds = string.splitToNumber(orderMo.co.conditions, "#")
	end

	gohelper.setActive(self._goEffectR, orderMo.co.rarity == 2)
	gohelper.setActive(self._goEffectSR, orderMo.co.rarity == 3)
	gohelper.setActive(self._goEffectSSR, orderMo.co.rarity == 4)

	self._exDict = {}
	self._index = index
	self._orderMo = orderMo
	self._txttitle.text = orderMo.co.name
	self._txtdesc.text = orderMo.co.desc

	self._simagebg:LoadImage(ResUrl.getCollegeSingleBg("college_order_info_bg" .. orderMo.co.rarity, "order"))

	local datas = {}

	for i = 1, orderMo.co.num do
		table.insert(datas, i)
	end

	self.nowSelectHeros = {}
	self.heroItems = {}

	gohelper.CreateObjList(self, self._createHeroItem, datas, nil, self._goheroitem)
	gohelper.setActive(self._btnRefresh, orderMo.state == CollegeEnum.OrderState.None)
	gohelper.setActive(self._gocostRound, orderMo.state == CollegeEnum.OrderState.None)
	gohelper.setActive(self._gofinishRound, orderMo.state == CollegeEnum.OrderState.Doing)
	gohelper.setActive(self._goRound, orderMo.state ~= CollegeEnum.OrderState.Done)
	gohelper.setActive(self._goOper, orderMo.state ~= CollegeEnum.OrderState.Done)
	gohelper.setActive(self._goFinish, orderMo.state == CollegeEnum.OrderState.Done)
	gohelper.setActive(self._btnCancel, orderMo.state == CollegeEnum.OrderState.Doing)
	self:refreshCondition()

	self._heroUidToMatchOrderIndex = {}

	if orderMo.state == CollegeEnum.OrderState.None then
		self._txtcostRound.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("college_order_costround"), orderMo.co.finishRound)

		self:buildOrderMatchCache()
	elseif orderMo.state == CollegeEnum.OrderState.Doing then
		local curRound = CollegeModel.instance:getSceneMo().prop.round

		self._txtfinishRound.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("college_order_finishround"), orderMo.finishRound - curRound)
	end

	self:refreshReward()
	self:_refreshHeroItems()
end

function CollegeOrderInfoItem:buildOrderMatchCache()
	if not self._conditionIds[1] then
		return
	end

	for i, v in ipairs(CollegeModel.instance:getSceneMo().characterBox.characters) do
		if not v.inLocationStatus and not v.inOrder then
			for index, vv in ipairs(self._conditionIds) do
				if CollegeOrderConditionHelper.isMatchCond(vv, v) then
					if not self._heroUidToMatchOrderIndex[v.uid] then
						self._heroUidToMatchOrderIndex[v.uid] = {}
					end

					table.insert(self._heroUidToMatchOrderIndex[v.uid], index)
				end
			end
		end
	end
end

function CollegeOrderInfoItem:refreshCondition()
	local isNoStart = self._orderMo.state == CollegeEnum.OrderState.None
	local isConditionDone = true
	local datas = {}

	for i, v in ipairs(self._conditionIds) do
		local done, desc = CollegeOrderConditionHelper.getCondition(v, isNoStart, self.nowSelectHeros)

		table.insert(datas, {
			desc = desc,
			done = done
		})

		isConditionDone = isConditionDone and done
	end

	gohelper.setActive(self._goCondition, isNoStart and not isConditionDone)
	gohelper.setActive(self._btnOk, isNoStart and isConditionDone)
	gohelper.CreateObjList(self, self._createConditionItem, datas, nil, self._gocondiotion)

	return isConditionDone
end

function CollegeOrderInfoItem:_createConditionItem(obj, data, index)
	local desc = gohelper.findChildTextMesh(obj, "#txt_desc")
	local icon = gohelper.findChildImage(obj, "#image_icon")
	local txtindex = gohelper.findChildTextMesh(obj, "#image_icon/#txt_Num")
	local color = data.done and "057e7e" or "ab2e39"

	desc.text = string.format("<color=#%s>%s</color>", color, data.desc)

	UISpriteSetMgr.instance:setCollegeSprite(icon, data.done and "college_order_conditionicon1" or "college_order_conditionicon2")

	txtindex.text = string.format("<color=#%s>%d</color>", data.done and "f6edcc" or "9d313c", index)
end

function CollegeOrderInfoItem:refreshReward()
	local exReward = self._orderMo.state ~= CollegeEnum.OrderState.None and self._orderMo.extraReward or self._exDict
	local datas = {}
	local showItemDict = {}

	if not string.nilorempty(self._orderMo.co.reward) then
		local arr = string.split(self._orderMo.co.reward, "|")

		for i, v in ipairs(arr) do
			local arr2 = string.split(v, "#")
			local type = arr2[1]

			if type == "item" then
				local arr3 = GameUtil.splitString2(arr2[2], true, "&", ":")

				for _, vv in ipairs(arr3) do
					showItemDict[vv[1]] = true

					table.insert(datas, {
						type = type,
						id = vv[1],
						num = vv[2],
						addCount = exReward[vv[1]] and exReward[vv[1]].count
					})
				end
			elseif type == "skill" then
				local arr3 = string.splitToNumber(arr2[2], ",")

				for _, vv in ipairs(arr3) do
					table.insert(datas, {
						type = type,
						id = vv
					})
				end
			end
		end
	end

	for k, v in pairs(exReward) do
		if not showItemDict[k] then
			table.insert(datas, {
				num = 0,
				type = "item",
				id = k,
				addCount = v.count
			})
		end
	end

	gohelper.CreateObjList(self, self._createRewardItem, datas, nil, self._gorewarditem)
end

function CollegeOrderInfoItem:_createRewardItem(obj, data, index)
	local desc = gohelper.findChildTextMesh(obj, "#txt_desc")

	if data.type == "skill" then
		local co = lua_college_skill.configDict[data.id]

		desc.text = CollegeHelper.instance:replaceColor(co and co.desc or "error" .. tostring(data.id))
	elseif data.type == "item" then
		local co = lua_college_item.configDict[data.id]
		local normalDesc = string.format("<sprite name=\"%s\">%s<color=#a57800>%+d</color>", data.id, co.name, data.num)
		local exDesc = ""

		if data.addCount then
			exDesc = string.format("<color=#0e8b43>(%+d)</color>", data.addCount)
		end

		desc.text = normalDesc .. exDesc
	end
end

function CollegeOrderInfoItem:_createHeroItem(obj, data, index)
	self.heroItems[index] = self:getUserDataTb_()
	self.heroItems[index].goadd = gohelper.findChild(obj, "#go_add")
	self.heroItems[index].golock = gohelper.findChild(obj, "#go_lock")
	self.heroItems[index].imagehero = gohelper.findChildSingleImage(obj, "#simage_head")
	self.heroItems[index].click = gohelper.findChildButtonWithAudio(obj, "#btn_click")
	self.heroItems[index].orderIndex = gohelper.findChild(obj, "#go_orderindex")
	self.heroItems[index].orderIndexItem = gohelper.findChild(obj, "#go_orderindex/#go_item")

	self:addClickCb(self.heroItems[index].click, self._onClickHeroItem, self, index)
end

function CollegeOrderInfoItem:_refreshHeroItems()
	for index, heroItem in ipairs(self.heroItems) do
		local uid = self.nowSelectHeros[index] or self._orderMo.slotCharacterUid[index]

		gohelper.setActive(heroItem.goadd, not uid and self._orderMo.state == CollegeEnum.OrderState.None)
		gohelper.setActive(heroItem.golock, not uid and self._orderMo.state ~= CollegeEnum.OrderState.None)
		gohelper.setActive(heroItem.imagehero, uid)
		gohelper.setActive(heroItem.orderIndex, false)

		if uid then
			local heroMo = CollegeModel.instance:getSceneMo().characterBox.charactersMap[uid]

			if heroMo then
				CollegeIconHelper.setActorIcon(heroMo.co.id, heroItem.imagehero)
			end

			if self._heroUidToMatchOrderIndex[uid] then
				gohelper.setActive(heroItem.orderIndex, true)
				gohelper.CreateObjList(self, self._createOrderIndex, self._heroUidToMatchOrderIndex[uid], nil, heroItem.orderIndexItem)
			end
		end
	end
end

function CollegeOrderInfoItem:_createOrderIndex(obj, data, index)
	local txt = gohelper.findChildTextMesh(obj, "#txt_index")

	txt.text = tostring(data)
end

function CollegeOrderInfoItem:_onClickHeroItem(index)
	if self._orderMo.state ~= CollegeEnum.OrderState.None then
		return
	end

	ViewMgr.instance:openView(ViewName.CollegeOrderDispatchView, {
		selectMos = self.nowSelectHeros,
		slotIndex = index,
		orderMo = self._orderMo,
		heroUidToMatchOrderIndex = self._heroUidToMatchOrderIndex,
		conditionIds = self._conditionIds
	})
end

function CollegeOrderInfoItem:_onCharacterSelect(selectUidList)
	self.nowSelectHeros = selectUidList

	self:_refreshHeroItems()

	if self:refreshCondition() then
		CollegeRpc.instance:sendCollegeBuildingOrderReviewReward(self._index - 1, selectUidList, self._onRecvPreview, self)
	else
		self._exDict = {}

		self:refreshReward()
	end
end

function CollegeOrderInfoItem:_onRecvPreview(cmd, resultCode, msg)
	if resultCode == 0 then
		self._exDict = GameUtil.rpcInfosToMap(msg.extraReward, CollegeBagItemMo, "id", self._exDict)

		self:refreshReward()
	end
end

function CollegeOrderInfoItem:_refreshOrder()
	if not CollegeModel.instance:isEnoughItemsTb(self._cost) then
		GameFacade.showToast(ToastEnum.CollegeItemNotEnough)

		return
	end

	CollegeModel.instance:setMsgLock(true)
	CollegeRpc.instance:sendCollegeBuildingRefreshOrder(self._index - 1, self._onMsgRecv, self)
end

function CollegeOrderInfoItem:_onMsgRecv(cmd, resultCode, msg)
	if resultCode == 0 then
		CollegeAudioHelper.instance:playAudio(CollegeAudioEnum.RefreshMarketOrder)
		self._anim:Play("switch", 0, 0)
		TaskDispatcher.runDelay(self._delayUpdateInfo, self, 0.16)
		UIBlockHelper.instance:startBlock("CollegeOrderInfoItem_switch", 0.16)
	else
		CollegeModel.instance:setMsgLock(false)
	end
end

function CollegeOrderInfoItem:_delayUpdateInfo()
	CollegeModel.instance:setMsgLock(false)
end

function CollegeOrderInfoItem:_startOrder()
	CollegeRpc.instance:sendCollegeBuildingStartOrder(self._index - 1, self.nowSelectHeros)
end

function CollegeOrderInfoItem:_cancelOrder()
	GameFacade.showMessageBox(MessageBoxIdDefine.CollegeOrderCancel, MsgBoxEnum.BoxType.Yes_No, self._sendCancelOrder, nil, nil, self)
end

function CollegeOrderInfoItem:_sendCancelOrder()
	CollegeRpc.instance:sendCollegeBuildingCancelOrder(self._index - 1)
end

function CollegeOrderInfoItem:onDestroy()
	TaskDispatcher.cancelTask(self._delayUpdateInfo, self)
end

return CollegeOrderInfoItem
