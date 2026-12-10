-- chunkname: @modules/logic/versionactivity4_2/enter/view/subview/VersionActivity4_2TacEnterView.lua

module("modules.logic.versionactivity4_2.enter.view.subview.VersionActivity4_2TacEnterView", package.seeall)

local VersionActivity4_2TacEnterView = class("VersionActivity4_2TacEnterView", BaseView)

function VersionActivity4_2TacEnterView:onInitView()
	self._txtLeftTime = gohelper.findChildText(self.viewGO, "#txt_LeftTime")
	self._btnstart = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_start")
	self._goreddot = gohelper.findChild(self.viewGO, "#btn_start/#go_reddot")
	self._gotopleft = gohelper.findChild(self.viewGO, "#go_topleft")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function VersionActivity4_2TacEnterView:addEvents()
	self._btnstart:AddClickListener(self._btnstartOnClick, self)
	self:addEventCb(ViewMgr.instance, ViewEvent.OnCloseView, self._onCloseView, self, LuaEventSystem.Low)
end

function VersionActivity4_2TacEnterView:removeEvents()
	self._btnstart:RemoveClickListener()
	self:removeEventCb(ViewMgr.instance, ViewEvent.OnCloseView, self._onCloseView, self)
end

function VersionActivity4_2TacEnterView:_btnstartOnClick()
	if self:checkIsActOpen() then
		self._animator:Play("close", 0, 0)
		self._animator:Update(0)
		TaskDispatcher.cancelTask(self.cancelTask, self)
		TaskDispatcher.runDelay(self.openTacOuterMainView, self, 0.167)
	end
end

function VersionActivity4_2TacEnterView:openTacOuterMainView()
	TacController.instance:openTacOuterMainView()
end

function VersionActivity4_2TacEnterView:_editableInitView()
	self._animator = self.viewGO:GetComponent(gohelper.Type_Animator)

	TaskRpc.instance:sendGetTaskInfoRequest({
		TaskEnum.TaskType.TacTask,
		TaskEnum.TaskType.TacLevel
	})
end

function VersionActivity4_2TacEnterView:onUpdateParam()
	return
end

function VersionActivity4_2TacEnterView:onOpen()
	self._animator:Play("open", 0, 0)
	self._animator:Update(0)
	AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_xianjing_qunxing_unfold)

	self.actId = VersionActivity4_2Enum.ActivityId.Tac

	local redDotIcon = RedDotController.instance:addRedDot(self._goreddot, RedDotEnum.DotNode.TacTask)

	redDotIcon:setRedDotTranScale(RedDotEnum.Style.Normal, 1.5, 1.5)
	self:refreshUI()
end

function VersionActivity4_2TacEnterView:refreshUI()
	self.isOpen = ActivityHelper.isOpen(self.actId)

	self:tickRefresh()
end

function VersionActivity4_2TacEnterView:tickRefresh()
	self:refreshRemainTime()
	TaskDispatcher.cancelTask(self.refreshRemainTime, self)
	TaskDispatcher.runRepeat(self.refreshRemainTime, self, 1)
end

function VersionActivity4_2TacEnterView:refreshRemainTime()
	local remainTime = ActivityHelper.getActivityRemainTimeStr(self.actId)

	self._txtLeftTime.text = remainTime
end

function VersionActivity4_2TacEnterView:checkIsActOpen()
	local status, toastId, toastParam = ActivityHelper.getActivityStatusAndToast(self.actId)

	if status ~= ActivityEnum.ActivityStatus.Normal then
		if toastId and toastId ~= 0 then
			GameFacade.showToast(toastId, toastParam)
		end

		return
	end

	return true
end

function VersionActivity4_2TacEnterView:_onCloseView(viewName)
	if viewName == ViewName.TacOuterMainView then
		self._animator:Play("open", 0, 0)
		self._animator:Update(0)

		local openViewList = ViewMgr.instance:getOpenViewNameList()

		if openViewList[#openViewList] ~= ViewName.TacPveRouteView and openViewList[#openViewList] ~= ViewName.TacPvpLoadingView then
			AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_xianjing_qunxing_unfold)
		end
	end
end

function VersionActivity4_2TacEnterView:onClose()
	return
end

function VersionActivity4_2TacEnterView:onDestroyView()
	TaskDispatcher.cancelTask(self.cancelTask, self)
	TaskDispatcher.cancelTask(self.refreshRemainTime, self)
end

return VersionActivity4_2TacEnterView
