-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterTaskItem.lua

module("modules.logic.tac.tac.view.outer.TacOuterTaskItem", package.seeall)

local TacOuterTaskItem = class("TacOuterTaskItem", ListScrollCellExtend)

function TacOuterTaskItem:onInitView()
	self._gonormal = gohelper.findChild(self.viewGO, "#go_normal")
	self._txtnum = gohelper.findChildText(self.viewGO, "#go_normal/progress/#txt_num")
	self._txttotal = gohelper.findChildText(self.viewGO, "#go_normal/progress/#txt_num/#txt_total")
	self._txttaskdes = gohelper.findChildText(self.viewGO, "#go_normal/#txt_taskdes")
	self._goscrollRewards = gohelper.findChild(self.viewGO, "#go_normal/#scroll_rewards")
	self._gorewardContent = gohelper.findChild(self.viewGO, "#go_normal/#scroll_rewards/Viewport/#go_rewardContent")
	self._btnnormal = gohelper.findChildButtonWithAudio(self.viewGO, "#go_normal/#btn_notfinishbg")
	self._btncanget = gohelper.findChildButtonWithAudio(self.viewGO, "#go_normal/#btn_finishbg")
	self._gohasget = gohelper.findChild(self.viewGO, "#go_normal/#go_allfinish")
	self._gogetall = gohelper.findChild(self.viewGO, "#go_getall")
	self._btngetall = gohelper.findChildButtonWithAudio(self.viewGO, "#go_getall/#btn_getall")
	self._gojumpTxt = gohelper.findChild(self.viewGO, "#go_normal/#btn_notfinishbg/#go_jumpTxt")
	self._gonotFinishTxt = gohelper.findChild(self.viewGO, "#go_normal/#btn_notfinishbg/#go_notFinishTxt")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function TacOuterTaskItem:addEvents()
	self._btnnormal:AddClickListener(self._btnnormalOnClick, self)
	self._btncanget:AddClickListener(self._btncangetOnClick, self)
	self._btngetall:AddClickListener(self._btngetallOnClick, self)
	TacController.instance:registerCallback(TacOuterEvent.OnTacTaskGetAll, self.playFinishAnim, self)
end

function TacOuterTaskItem:removeEvents()
	self._btnnormal:RemoveClickListener()
	self._btncanget:RemoveClickListener()
	self._btngetall:RemoveClickListener()
	TacController.instance:unregisterCallback(TacOuterEvent.OnTacTaskGetAll, self.playFinishAnim, self)
end

TacOuterTaskItem.BlockKey = "TacOuterTaskItemRewardGetAnim"
TacOuterTaskItem.TaskMaskTime = 0.65

function TacOuterTaskItem:_btnnormalOnClick()
	if not self.jumpId or self.jumpId == 0 then
		return
	end

	GameFacade.jump(self.jumpId)
end

function TacOuterTaskItem:_btncangetOnClick()
	if not self.taskId and not self.mo.canGetAll then
		return
	end

	if self.mo.canGetAll then
		local canGetIdList = TacOuterTaskModel.instance:getAllCanGetList()

		TacController.instance:dispatchEvent(TacOuterEvent.OnTacTaskGetAll, canGetIdList)
	end

	self._animator:Play(UIAnimationName.Finish)
	UIBlockMgr.instance:startBlock(TacOuterTaskItem.BlockKey)
	TacController.instance:dispatchEvent(TacOuterEvent.OnTaskRewardGetFinish, self._index)
	TaskDispatcher.runDelay(self._onPlayActAniFinished, self, TacOuterTaskItem.TaskMaskTime)
end

function TacOuterTaskItem:_btngetallOnClick()
	self:_btncangetOnClick()
end

function TacOuterTaskItem:_onPlayActAniFinished()
	TaskDispatcher.cancelTask(self._onPlayActAniFinished, self)

	if self.mo.canGetAll then
		local canGetIdList = TacOuterTaskModel.instance:getAllCanGetList()

		TaskRpc.instance:sendFinishAllTaskRequest(TaskEnum.TaskType.TacTask, 0, canGetIdList, nil, nil, 0)
	else
		TaskRpc.instance:sendFinishTaskRequest(self.taskId)
	end

	UIBlockMgr.instance:endBlock(TacOuterTaskItem.BlockKey)
end

function TacOuterTaskItem:_editableInitView()
	self.rewardItemTab = self:getUserDataTb_()
	self._animator = self.viewGO:GetComponent(typeof(UnityEngine.Animator))
	self._scrollrewards = self._goscrollRewards:GetComponent(gohelper.Type_LimitedScrollRect)
end

function TacOuterTaskItem:onUpdateMO(mo)
	if mo == nil then
		return
	end

	self.mo = mo
	self._scrollrewards.parentGameObject = self._view._csListScroll.gameObject

	if self.mo.canGetAll then
		gohelper.setActive(self._gonormal, false)
		gohelper.setActive(self._gogetall, true)
	else
		gohelper.setActive(self._gonormal, true)
		gohelper.setActive(self._gogetall, false)
		self:refreshNormal()
	end
end

function TacOuterTaskItem:refreshNormal()
	self.taskId = self.mo.id
	self.config = self.mo.config
	self.jumpId = self.config.jumpId

	local taskDesc = self.config.desc

	self._txtnum.text = Mathf.Min(self.mo.progress, self.config.maxProgress)
	self._txttotal.text = self.config.maxProgress
	self._txttaskdes.text = taskDesc

	gohelper.setActive(self._gojumpTxt, self.jumpId and self.jumpId > 0)
	gohelper.setActive(self._gonotFinishTxt, not self.jumpId or self.jumpId == 0)
	self:refreshReward()
	self:refreshState()
end

function TacOuterTaskItem:refreshReward()
	local config = self.mo.config
	local rewards = DungeonConfig.instance:getRewardItems(tonumber(config.bonus)) or {}
	local itemList = {}

	for index, reward in ipairs(rewards) do
		itemList[index] = {
			isIcon = true,
			materilType = reward[1],
			materilId = reward[2],
			quantity = reward[3]
		}
	end

	IconMgr.instance:getCommonPropItemIconList(self, self.onItemShow, itemList, self._gorewardContent)

	self._scrollrewards.horizontalNormalizedPosition = 0
end

function TacOuterTaskItem:onItemShow(itemIcon, data, index)
	itemIcon:onUpdateMO(data)
	itemIcon:setConsume(true)
	itemIcon:showStackableNum2()
	itemIcon:isShowEffect(true)
	itemIcon:setAutoPlay(true)
	itemIcon:setCountFontSize(48)
end

function TacOuterTaskItem:refreshState()
	if TacOuterTaskModel.instance:isTaskFinished(self.mo) then
		gohelper.setActive(self._gohasget, true)
		gohelper.setActive(self._btnnormal.gameObject, false)
		gohelper.setActive(self._btncanget.gameObject, false)
	elseif self.mo.hasFinished then
		gohelper.setActive(self._gohasget, false)
		gohelper.setActive(self._btnnormal.gameObject, false)
		gohelper.setActive(self._btncanget.gameObject, true)
	else
		gohelper.setActive(self._gohasget, false)
		gohelper.setActive(self._btnnormal.gameObject, true)
		gohelper.setActive(self._btncanget.gameObject, false)
	end
end

function TacOuterTaskItem:getAnimator()
	return self._animator
end

function TacOuterTaskItem:playFinishAnim(canGetIdList)
	if canGetIdList and #canGetIdList > 0 then
		local needPlayFinish = tabletool.indexOf(canGetIdList, self.mo.id)

		if self.mo.canGetAll or needPlayFinish then
			self._animator:Play("finish", 0, 0)
			self._animator:Update(0)
		end
	end
end

function TacOuterTaskItem:onDestroyView()
	if self.rewardItemTab then
		for _, item in pairs(self.rewardItemTab) do
			if item.itemIcon then
				item.itemIcon:onDestroy()

				item.itemIcon = nil
			end
		end

		self.rewardItemTab = nil
	end

	TaskDispatcher.cancelTask(self._onPlayActAniFinished, self)
	UIBlockMgr.instance:endBlock(TacOuterTaskItem.BlockKey)
end

return TacOuterTaskItem
