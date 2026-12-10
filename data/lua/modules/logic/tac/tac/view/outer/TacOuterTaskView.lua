-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterTaskView.lua

module("modules.logic.tac.tac.view.outer.TacOuterTaskView", package.seeall)

local TacOuterTaskView = class("TacOuterTaskView", BaseView)

function TacOuterTaskView:onInitView()
	self._simageFullBG = gohelper.findChildSingleImage(self.viewGO, "#simage_FullBG")
	self._txtLimitTime = gohelper.findChildText(self.viewGO, "Left/LimitTime/image_LimitTimeBG/#txt_LimitTime")
	self._scrollTaskList = gohelper.findChildScrollRect(self.viewGO, "#scroll_TaskList")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function TacOuterTaskView:addEvents()
	self:addEventCb(TacController.instance, TacOuterEvent.OnTaskRewardGetFinish, self._playGetRewardFinishAnim, self)
end

function TacOuterTaskView:removeEvents()
	self:removeEventCb(TacController.instance, TacOuterEvent.OnTaskRewardGetFinish, self._playGetRewardFinishAnim, self)
end

TacOuterTaskView.TaskMaskTime = 0.65
TacOuterTaskView.TaskGetAnimTime = 0.567

function TacOuterTaskView:_editableInitView()
	self._taskAnimRemoveItem = ListScrollAnimRemoveItem.Get(self.viewContainer.scrollView)

	self._taskAnimRemoveItem:setMoveInterval(0)
	self._taskAnimRemoveItem:setMoveAnimationTime(TacOuterTaskView.TaskMaskTime - TacOuterTaskView.TaskGetAnimTime)

	self.removeIndexTab = {}
end

function TacOuterTaskView:onUpdateParam()
	return
end

function TacOuterTaskView:onOpen()
	self._scrollTaskList.verticalNormalizedPosition = 1

	AudioMgr.instance:trigger(AudioEnum.Tower.play_ui_mission_open)

	self.actId = TacOuterModel.instance:getActivityId()

	self:refreshUI()
end

function TacOuterTaskView:refreshUI()
	self:refreshRemainTime()
	TaskDispatcher.cancelTask(self.refreshRemainTime, self)
	TaskDispatcher.runRepeat(self.refreshRemainTime, self, 1)
end

function TacOuterTaskView:refreshRemainTime()
	self._txtLimitTime.text = ActivityHelper.getActivityRemainTimeStr(self.actId)
end

function TacOuterTaskView:_playGetRewardFinishAnim(index)
	if index then
		self.removeIndexTab = {
			index
		}
	end

	TaskDispatcher.runDelay(self.delayPlayFinishAnim, self, TacOuterTaskView.TaskGetAnimTime)
end

function TacOuterTaskView:delayPlayFinishAnim()
	self._taskAnimRemoveItem:removeByIndexs(self.removeIndexTab)
end

function TacOuterTaskView:onClose()
	TaskDispatcher.cancelTask(self.delayPlayFinishAnim, self)
	TaskDispatcher.cancelTask(self.refreshRemainTime, self)
end

function TacOuterTaskView:onDestroyView()
	return
end

return TacOuterTaskView
