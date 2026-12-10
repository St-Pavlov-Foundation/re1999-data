-- chunkname: @modules/logic/versionactivity4_2/orangewhite/view/OrangeWhiteTaskView.lua

module("modules.logic.versionactivity4_2.orangewhite.view.OrangeWhiteTaskView", package.seeall)

local OrangeWhiteTaskView = class("OrangeWhiteTaskView", BaseView)

OrangeWhiteTaskView.EquipPreviewId = 1454

function OrangeWhiteTaskView:onInitView()
	self._simageFullBG = gohelper.findChildSingleImage(self.viewGO, "#simage_FullBG")
	self._simageicon = gohelper.findChildSingleImage(self.viewGO, "Left/dec/#simage_icon")
	self._txttask = gohelper.findChildText(self.viewGO, "Left/tips/#txt_task")
	self._btncanget = gohelper.findChildButtonWithAudio(self.viewGO, "Left/Btn/#btn_canget")
	self._gohasget = gohelper.findChild(self.viewGO, "Left/Btn/#go_hasget")
	self._golock = gohelper.findChild(self.viewGO, "Left/Btn/#go_lock")
	self._btnequippreview = gohelper.findChildButtonWithAudio(self.viewGO, "Left/#btn_equip_preview")
	self._scrollTaskList = gohelper.findChildScrollRect(self.viewGO, "#scroll_TaskList")
	self._golefttop = gohelper.findChild(self.viewGO, "#go_lefttop")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function OrangeWhiteTaskView:addEvents()
	self._btncanget:AddClickListener(self._btncangetOnClick, self)
	self._btnequippreview:AddClickListener(self._btnequippreviewOnClick, self)
end

function OrangeWhiteTaskView:removeEvents()
	self._btncanget:RemoveClickListener()
	self._btnequippreview:RemoveClickListener()
end

function OrangeWhiteTaskView:_btncangetOnClick()
	local prizeTaskMo = OrangeWhiteTaskListModel.instance:getGrandPrizeTaskMo()

	TaskRpc.instance:sendFinishTaskRequest(prizeTaskMo.config.id)
end

function OrangeWhiteTaskView:_btnequippreviewOnClick()
	EquipController.instance:openEquipView({
		equipId = OrangeWhiteTaskView.EquipPreviewId
	})
end

function OrangeWhiteTaskView:_onFinishTask()
	self:_updateTask()
end

function OrangeWhiteTaskView:_onAllTaskFinish()
	self:_updateTask()
end

function OrangeWhiteTaskView:_editableInitView()
	self:addEventCb(TaskController.instance, TaskEvent.OnFinishTask, self._onFinishTask, self)
	self:addEventCb(TaskController.instance, TaskEvent.SuccessGetBonus, self._onFinishTask, self)
	self:addEventCb(OrangeWhiteController.instance, OrangeWhiteEvent.OnClickAllTaskFinish, self._onAllTaskFinish, self)
end

function OrangeWhiteTaskView:_updateTask()
	OrangeWhiteTaskListModel.instance:refreshList()
	self:_updateProgress()
end

function OrangeWhiteTaskView:_updateProgress()
	local prizeTaskMo = OrangeWhiteTaskListModel.instance:getGrandPrizeTaskMo()
	local value1 = OrangeWhiteTaskListModel.instance:getGetRewardTaskCount()
	local value2 = 6

	self._txttask.text = GameUtil.getSubPlaceholderLuaLangTwoParam(luaLang("sonnet_task_progress"), value1, value2)

	local canGet = value2 <= value1
	local prizeHasFinished = prizeTaskMo and prizeTaskMo.finishCount > 0

	gohelper.setActive(self._btncanget, canGet and not prizeHasFinished)
	gohelper.setActive(self._gohasget, canGet and prizeHasFinished)
	gohelper.setActive(self._golock, not canGet)
end

function OrangeWhiteTaskView:onOpen()
	OrangeWhiteTaskListModel.instance:setTaskList()
	self:_updateProgress()
end

function OrangeWhiteTaskView:onClose()
	return
end

function OrangeWhiteTaskView:onDestroyView()
	return
end

return OrangeWhiteTaskView
