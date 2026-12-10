-- chunkname: @modules/logic/versionactivity4_2/vertinskin/view/V4a2_VertinSkinBaseView.lua

module("modules.logic.versionactivity4_2.vertinskin.view.V4a2_VertinSkinBaseView", package.seeall)

local V4a2_VertinSkinBaseView = class("V4a2_VertinSkinBaseView", BaseView)

function V4a2_VertinSkinBaseView:onInitView()
	self._simagePanelBG = gohelper.findChildSingleImage(self.viewGO, "bg/#simage_PanelBG")
	self._simageTitle = gohelper.findChildSingleImage(self.viewGO, "#simage_Title")
	self._goProp = gohelper.findChild(self.viewGO, "prop")
	self._simageProp = gohelper.findChildSingleImage(self.viewGO, "prop/Image_bgequip5/image_Prop")
	self._btnProp = gohelper.findChildButtonWithAudio(self.viewGO, "prop/Image_bgequip5")

	self._btnProp:AddClickListener(self.onPropClick, self)

	self._goHasGet = gohelper.findChild(self.viewGO, "prop/go_hasget")
	self._txtRemainTime = gohelper.findChildText(self.viewGO, "image_TimeBG/#txt_remainTime")
	self._goTimeBG = gohelper.findChild(self.viewGO, "image_TimeBG")
	self._txtTips = gohelper.findChildText(self.viewGO, "txt_Tips")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function V4a2_VertinSkinBaseView:addEvents()
	self:addEventCb(TaskController.instance, TaskEvent.OnFinishTask, self.onTaskFinish, self)
	self:addEventCb(V4a2_VertinSkinController.instance, V4a2_VertinSkinEvent.TaskListUpdate, self.onTaskListUpdate, self)
	self:addEventCb(TaskController.instance, TaskEvent.UpdateTaskList, self._onUpdateTaskList, self)
	self:addEventCb(TaskController.instance, TaskEvent.OnDeleteTask, self._onDeleteTask, self)
	TimeDispatcher.instance:registerCallback(TimeDispatcher.OnDailyRefresh, self.onDailyRefresh, self)
	self:addEventCb(ActivityController.instance, ActivityEvent.RefreshActivityState, self._onRefreshActivityState, self)
end

function V4a2_VertinSkinBaseView:removeEvents()
	self:removeEventCb(TaskController.instance, TaskEvent.OnFinishTask, self.onTaskFinish, self)
	self:removeEventCb(V4a2_VertinSkinController.instance, V4a2_VertinSkinEvent.TaskListUpdate, self.onTaskListUpdate, self)
	self:removeEventCb(TaskController.instance, TaskEvent.UpdateTaskList, self._onUpdateTaskList, self)
	self:removeEventCb(TaskController.instance, TaskEvent.OnDeleteTask, self._onDeleteTask, self)
	TimeDispatcher.instance:unregisterCallback(TimeDispatcher.OnDailyRefresh, self.onDailyRefresh, self)
	self:removeEventCb(ActivityController.instance, ActivityEvent.RefreshActivityState, self._onRefreshActivityState, self)
end

function V4a2_VertinSkinBaseView:onOpen()
	self:checkParam()
	V4a2_VertinSkinController.instance:prepareActivityData(self._actId)
	self:refreshUI()
end

function V4a2_VertinSkinBaseView:checkParam()
	if not self.viewParam or not self.viewParam.actId then
		logError("V4a2维尔汀皮肤 缺少活动id参数")

		return
	end

	self._actId = self.viewParam.actId
end

function V4a2_VertinSkinBaseView:refreshUI()
	self:refreshTime()
	TaskDispatcher.runRepeat(self.refreshTime, self, TimeUtil.OneSecond)
	self:refreshTaskSlot()
end

function V4a2_VertinSkinBaseView:refreshTaskSlot()
	self:refreshDesc()
	self:refreshProp()
end

function V4a2_VertinSkinBaseView:refreshDesc()
	if not self._txtTips then
		return
	end

	local skinMo = V4a2_VertinSkinModel.instance:getSkinTaskMo(self._actId)
	local langId = skinMo and V4a2_VertinSkinEnum.DropTaskTip[skinMo.id]

	if not langId then
		return
	end

	self._txtTips.text = luaLang(langId)
end

function V4a2_VertinSkinBaseView:refreshProp()
	local skinMo = V4a2_VertinSkinModel.instance:getSkinTaskMo(self._actId)
	local isGot = skinMo ~= nil and skinMo:isFinished()

	gohelper.setActive(self._goHasGet, isGot)
	ZProj.UGUIHelper.SetGrayscale(self._simageProp.gameObject, false)

	local itemList = skinMo and V4a2_VertinSkinHelper.getRewardItemList(skinMo)
	local reward = itemList and itemList[1]

	if reward then
		local _, icon = ItemModel.instance:getItemConfigAndIcon(reward.materilType, reward.materilId, true)

		if not string.nilorempty(icon) then
			self._simageProp:LoadImage(icon)
		end
	end

	local isClaimable = skinMo ~= nil and V4a2_VertinSkinHelper.getTaskDisplayState(skinMo, self._actId) == V4a2_VertinSkinEnum.TaskState.Claimable

	self:_refreshReadyToClaim(isClaimable)
end

function V4a2_VertinSkinBaseView:_refreshReadyToClaim(isClaimable)
	return
end

function V4a2_VertinSkinBaseView:_refreshDescrVisible()
	return
end

function V4a2_VertinSkinBaseView:onPropClick()
	local skinMo = V4a2_VertinSkinModel.instance:getSkinTaskMo(self._actId)
	local isClaimable = skinMo ~= nil and V4a2_VertinSkinHelper.getTaskDisplayState(skinMo, self._actId) == V4a2_VertinSkinEnum.TaskState.Claimable

	if isClaimable then
		V4a2_VertinSkinController.instance:requestClaimTask(skinMo)

		return
	end

	self:_showPropDetailTip(skinMo)
end

function V4a2_VertinSkinBaseView:_showPropDetailTip(skinMo)
	local reward

	if skinMo then
		local itemList = V4a2_VertinSkinHelper.getRewardItemList(skinMo)

		reward = itemList and itemList[1]
	else
		local candidate

		for _, config in ipairs(V4a2_VertinSkinConfig.instance:getExternalTaskConfigList(self._actId)) do
			if not candidate or config.id < candidate.id then
				candidate = config
			end
		end

		if candidate then
			local itemList = V4a2_VertinSkinHelper.getRewardItemList({
				config = candidate
			})

			reward = itemList and itemList[1]
		end
	end

	if not reward then
		return
	end

	V4a2_VertinSkinHelper.showRewardTip({
		reward.materilType,
		reward.materilId
	})
end

function V4a2_VertinSkinBaseView:onDailyRefresh()
	V4a2_VertinSkinController.instance:onDailyRefresh(self._actId)
end

function V4a2_VertinSkinBaseView:onTaskFinish()
	V4a2_VertinSkinController.instance:onTaskFinish(self._actId)
end

function V4a2_VertinSkinBaseView:onTaskListUpdate()
	self:refreshTaskSlot()
	self:refreshTime()
end

function V4a2_VertinSkinBaseView:refreshTime()
	self:_refreshDescrVisible()

	local firstMo = self:_getFirstPropTaskMo()

	if not firstMo or firstMo:isLock() then
		gohelper.setActive(self._goTimeBG, false)
		TaskDispatcher.cancelTask(self.refreshTime, self)

		return
	end

	local endTime = Act251Model.instance:getTaskOfflineTime(firstMo.id)
	local remainTime = endTime - ServerTime.now()

	if remainTime <= 0 then
		gohelper.setActive(self._goTimeBG, false)
		TaskDispatcher.cancelTask(self.refreshTime, self)
		self:refreshTaskSlot()

		return
	end

	gohelper.setActive(self._goTimeBG, true)

	self._txtRemainTime.text = TimeUtil.SecondToActivityTimeFormat(remainTime)

	TaskDispatcher.runRepeat(self.refreshTime, self, TimeUtil.OneSecond)
end

function V4a2_VertinSkinBaseView:_onRefreshActivityState(actId)
	if actId and actId ~= self._actId then
		return
	end

	self:refreshTaskSlot()
	self:refreshTime()
end

function V4a2_VertinSkinBaseView:_getFirstPropTaskConfig()
	local candidate

	for _, config in ipairs(V4a2_VertinSkinConfig.instance:getExternalTaskConfigList(self._actId)) do
		if not candidate or config.id < candidate.id then
			candidate = config
		end
	end

	return candidate
end

function V4a2_VertinSkinBaseView:_getFirstPropTaskMo()
	local candidate = self:_getFirstPropTaskConfig()

	if not candidate then
		return nil
	end

	return V4a2_VertinSkinModel.instance:getTaskMo(self._actId, candidate.id)
end

function V4a2_VertinSkinBaseView:_isFirstPropTaskExpired()
	if not ActivityModel.instance:getActMO(self._actId) then
		return false
	end

	local candidate = self:_getFirstPropTaskConfig()

	if not candidate then
		return false
	end

	local offlineTime = Act251Model.instance:getTaskOfflineTime(candidate.id)

	return offlineTime > 0 and offlineTime <= ServerTime.now()
end

function V4a2_VertinSkinBaseView:_onUpdateTaskList(msg)
	local taskIds = {}

	for _, taskInfo in ipairs(msg and msg.taskInfo or {}) do
		table.insert(taskIds, taskInfo.id)
	end

	self:_checkTaskPush(taskIds)
end

function V4a2_VertinSkinBaseView:_onDeleteTask(msg)
	self:_checkTaskPush(msg and msg.taskIds)
end

function V4a2_VertinSkinBaseView:_checkTaskPush(taskIds)
	if not V4a2_VertinSkinHelper.isTaskPushRelated(self._actId, taskIds) then
		return
	end

	V4a2_VertinSkinController.instance:onTaskDataPush(self._actId)
end

function V4a2_VertinSkinBaseView:onClose()
	return
end

function V4a2_VertinSkinBaseView:onDestroyView()
	if self._btnProp then
		self._btnProp:RemoveClickListener()
	end

	TaskDispatcher.cancelTask(self.refreshTime, self)
end

return V4a2_VertinSkinBaseView
