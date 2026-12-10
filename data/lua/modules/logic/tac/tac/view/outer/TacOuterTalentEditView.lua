-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterTalentEditView.lua

module("modules.logic.tac.tac.view.outer.TacOuterTalentEditView", package.seeall)

local TacOuterTalentEditView = class("TacOuterTalentEditView", BaseView)

function TacOuterTalentEditView:onInitView()
	self._btnCheck = gohelper.findChildButtonWithAudio(self.viewGO, "root/#btn_Check")
	self._gocurrency = gohelper.findChild(self.viewGO, "root/#go_currency")
	self._goactorContent = gohelper.findChild(self.viewGO, "root/#go_actorContent")
	self._goactorItem = gohelper.findChild(self.viewGO, "root/#go_actorContent/#go_actorItem")
	self._gotalentItem = gohelper.findChild(self.viewGO, "root/#go_talentItem")
	self._btnrandom = gohelper.findChildButtonWithAudio(self.viewGO, "root/#btn_random")
	self._txtcost = gohelper.findChildText(self.viewGO, "root/#btn_random/#txt_cost")
	self._imagecostIcon = gohelper.findChildSingleImage(self.viewGO, "root/#btn_random/#image_costIcon")
	self._gotopleft = gohelper.findChild(self.viewGO, "#go_topleft")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function TacOuterTalentEditView:addEvents()
	self._btnCheck:AddClickListener(self._btnCheckOnClick, self)
	self._btnrandom:AddClickListener(self._btnrandomOnClick, self)
	self:addEventCb(TacController.instance, TacOuterEvent.RefreshTalentSlotLockState, self.refreshCost, self)
	self:addEventCb(TacController.instance, TacOuterEvent.RefreshTalentInfo, self.refreshCost, self)
end

function TacOuterTalentEditView:removeEvents()
	self._btnCheck:RemoveClickListener()
	self._btnrandom:RemoveClickListener()
	self:removeEventCb(TacController.instance, TacOuterEvent.RefreshTalentSlotLockState, self.refreshCost, self)
	self:removeEventCb(TacController.instance, TacOuterEvent.RefreshTalentInfo, self.refreshCost, self)
end

function TacOuterTalentEditView:_btnCheckOnClick()
	local actorIdList = {}

	for _, actorCoData in ipairs(self.actorCoDataList) do
		table.insert(actorIdList, actorCoData.config.id)
	end

	local param = {
		actorIdList = actorIdList
	}

	TacController.instance:openTacOuterTalentView(param)
end

function TacOuterTalentEditView:_btnrandomOnClick()
	if not self.clickBtn then
		return
	end

	local activityId = TacOuterModel.instance:getActivityId()
	local curActorItem = self.actorItemMap[self.curSelectActorIndex]
	local currencyMO = CurrencyModel.instance:getCurrency(self.talentCoinId)
	local quantity = currencyMO and currencyMO.quantity or 0

	if quantity < self.curCostNum then
		GameFacade.showToast(ToastEnum.TacTalentCoinNotEnough)

		return
	end

	self.clickBtn = false

	Activity249Rpc.instance:sendAct249RefreshTalentRequest(activityId, curActorItem.config.id)
	TaskDispatcher.cancelTask(self.setCanClickBtn, self)
	TaskDispatcher.runDelay(self.setCanClickBtn, self, 0.5)
end

function TacOuterTalentEditView:setCanClickBtn()
	self.clickBtn = true
end

function TacOuterTalentEditView:_btnActorItemOnClick(actorItem)
	if self.curSelectActorIndex == actorItem.index then
		return
	end

	self.curSelectActorIndex = actorItem.index
	self.anim.enabled = true

	self.anim:Play("switch", 0, 0)
	self.anim:Update(0)
	TaskDispatcher.cancelTask(self.refreshSelectActorItem, self)
	TaskDispatcher.runDelay(self.refreshSelectActorItem, self, 0.16)
end

function TacOuterTalentEditView:_editableInitView()
	self.actorItemMap = self:getUserDataTb_()
	self.actorMaxNum = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.ActorMaxNum, true)
	self.actorItemPrefabUrl = self.viewContainer:getSetting().otherRes[2]
	self.actorGroupItem = self.viewContainer:getResInst(self.actorItemPrefabUrl, self._goactorContent, "actorItem")

	gohelper.setActive(self.actorGroupItem, false)

	local talentCostStr = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.TalentCost)
	local talentCostData = string.splitToNumber(talentCostStr, "#")

	self.talentCoinId = talentCostData[1]
	self.talentCostNum = talentCostData[2]

	gohelper.setActive(self._goactorItem, false)

	self.viewAbLoader = self.viewContainer._abLoader
	self.curSelectActorIndex = 0

	local talentItemPrefabUrl = self.viewContainer:getSetting().otherRes[1]

	self.talentItemGO = self.viewContainer:getResInst(talentItemPrefabUrl, self._gotalentItem, "talentItem")

	local talentLockCostRateDataStr = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.TalentLockCostRate)

	self.lockCostRateDataList = GameUtil.splitString2(talentLockCostRateDataStr, true)
	self.anim = self.viewGO:GetComponent(typeof(UnityEngine.Animator))
	self.randomBtnAnim = self._btnrandom.gameObject:GetComponent(typeof(UnityEngine.Animator))
end

function TacOuterTalentEditView:onUpdateParam()
	return
end

function TacOuterTalentEditView:onOpen()
	local currencyCO = CurrencyConfig.instance:getCurrencyCo(self.talentCoinId)

	self._imagecostIcon:LoadImage(ResUrl.getCurrencyItemIcon(currencyCO.icon))

	self.clickBtn = true

	self:refreshUI()
end

function TacOuterTalentEditView:refreshUI()
	self:createAndRefreshActorItem()
	self:refreshSelectActorItem()
	self:refreshCost()
end

function TacOuterTalentEditView:createAndRefreshActorItem()
	self.actorCoDataList = TacOuterModel.instance:getActorCoDataList()

	for index, actorData in ipairs(self.actorCoDataList) do
		local actorItem = self.actorItemMap[index]

		if not actorItem then
			actorItem = {
				index = index,
				pos = gohelper.findChild(self.viewGO, "root/#go_actorContent/pos/pos" .. index)
			}
			actorItem.go = gohelper.clone(self._goactorItem, actorItem.pos, "actorItem")
			actorItem.goMesh = gohelper.findChild(actorItem.go, "Mesh")
			actorItem.goRole = gohelper.clone(self.actorGroupItem, actorItem.goMesh, "actorGroupItem")
			actorItem.rolecomp = MonoHelper.addNoUpdateLuaComOnceToGo(actorItem.goRole, TacOuterActorGroupItemComp)
			actorItem.txtName = gohelper.findChildText(actorItem.go, "txt_name")
			actorItem.goSelect = gohelper.findChild(actorItem.go, "go_select")
			actorItem.goLock = gohelper.findChild(actorItem.go, "go_locked")
			actorItem.btnClick = gohelper.findChildButtonWithAudio(actorItem.go, "btn_click")

			actorItem.btnClick:AddClickListener(self._btnActorItemOnClick, self, actorItem)

			self.actorItemMap[actorItem.index] = actorItem
		end

		gohelper.setActive(actorItem.go, true)
		gohelper.setActive(actorItem.goRole, true)

		actorItem.config = actorData.config
		actorItem.actorData = actorData

		if not self.curSelectActorIndex or self.curSelectActorIndex == 0 then
			self.curSelectActorIndex = index
		end

		actorItem.txtName.text = actorData.config.name

		gohelper.setActive(actorItem.goLock, not actorData.isUnlock)

		local roleData = {
			level = 1,
			id = actorItem.config.id
		}

		actorItem.rolecomp:initItem(roleData, false, self.viewAbLoader)
		actorItem.rolecomp:setLimitHeight(TacEnum.ActorHeight.TalentEditSlot)
	end
end

function TacOuterTalentEditView:refreshSelectActorItem()
	for index, actorItem in ipairs(self.actorItemMap) do
		gohelper.setActive(actorItem.goSelect, index == self.curSelectActorIndex)
	end

	local curActorItem = self.actorItemMap[self.curSelectActorIndex]

	if not self.talentItemComp then
		local paramData = {
			isEdit = true,
			actorId = curActorItem.config.id,
			actorGroupItem = self.actorGroupItem,
			viewAbLoader = self.viewContainer._abLoader
		}

		self.talentItemComp = MonoHelper.addLuaComOnceToGo(self.talentItemGO, TacOuterTalentItem, paramData)
	end

	self.talentItemComp:setIsEnemy(false)
	self.talentItemComp:setPlayMode(TacEnum.PlayMode.None)
	self.talentItemComp:refreshUI(curActorItem.config.id)

	local curActorItem = self.actorItemMap[self.curSelectActorIndex]

	gohelper.setActive(self._btnrandom.gameObject, curActorItem.actorData.isUnlock)
	self:refreshCost()
end

function TacOuterTalentEditView:refreshCost(needPlayCostAnim)
	self.talentItemComp:refreshSlotItem()

	local curActorItem = self.actorItemMap[self.curSelectActorIndex]
	local talentInfoMo = TacOuterModel.instance:getTalentInfo(curActorItem.config.id)
	local curLockSlotNum = talentInfoMo and #talentInfoMo.lockedSlotList or 0
	local curCostRate = 1

	for _, rateData in ipairs(self.lockCostRateDataList) do
		local lockNum = rateData[1]
		local costRate = rateData[2]

		if curLockSlotNum == lockNum then
			curCostRate = costRate

			break
		elseif lockNum < curLockSlotNum then
			curCostRate = costRate
		end
	end

	if needPlayCostAnim then
		self.randomBtnAnim:Play("num", 0, 0)
		self.randomBtnAnim:Update(0)

		local lastCostNum = -tonumber(self._txtcost.text)

		self.curCostNum = curCostRate * self.talentCostNum
		self.costNumTweenId = ZProj.TweenHelper.DOTweenFloat(lastCostNum, self.curCostNum, 0.33, self.onCostNumFrameCallback, self.onCostNumTweenDone, self, nil, EaseType.Linear)
	else
		self.curCostNum = curCostRate * self.talentCostNum
		self._txtcost.text = string.format("-%d", self.curCostNum)
	end
end

function TacOuterTalentEditView:onCostNumFrameCallback(value)
	self._txtcost.text = string.format("-%d", value)
end

function TacOuterTalentEditView:onCostNumTweenDone()
	if self.costNumTweenId then
		ZProj.TweenHelper.KillById(self.costNumTweenId)

		self.costNumTweenId = nil
	end

	self._txtcost.text = string.format("-%d", self.curCostNum)
end

function TacOuterTalentEditView:onClose()
	return
end

function TacOuterTalentEditView:onDestroyView()
	for index, actorItem in ipairs(self.actorItemMap) do
		actorItem.btnClick:RemoveClickListener()
	end

	TaskDispatcher.cancelTask(self.refreshSelectActorItem, self)
	TaskDispatcher.cancelTask(self.setCanClickBtn, self)

	if self.costNumTweenId then
		ZProj.TweenHelper.KillById(self.costNumTweenId)

		self.costNumTweenId = nil
	end

	self._imagecostIcon:UnLoadImage()
end

return TacOuterTalentEditView
