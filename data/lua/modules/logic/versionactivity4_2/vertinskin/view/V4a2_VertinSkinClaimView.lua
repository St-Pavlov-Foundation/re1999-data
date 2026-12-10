-- chunkname: @modules/logic/versionactivity4_2/vertinskin/view/V4a2_VertinSkinClaimView.lua

module("modules.logic.versionactivity4_2.vertinskin.view.V4a2_VertinSkinClaimView", package.seeall)

local V4a2_VertinSkinClaimView = class("V4a2_VertinSkinClaimView", V4a2_VertinSkinBaseView)

function V4a2_VertinSkinClaimView:onInitView()
	self._btnClaim = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_Claim")
	self._goNormal = gohelper.findChild(self.viewGO, "#btn_Claim/#go_Normal")
	self._goReceived = gohelper.findChild(self.viewGO, "#btn_Claim/#go_Received")
end

function V4a2_VertinSkinClaimView:addEvents()
	self._btnClaim:AddClickListener(self._btnClaimOnClick, self)
	self:addEventCb(V4a2_VertinSkinController.instance, V4a2_VertinSkinEvent.TaskListUpdate, self.refreshUI, self)
end

function V4a2_VertinSkinClaimView:removeEvents()
	self._btnClaim:RemoveClickListener()
	self:removeEventCb(V4a2_VertinSkinController.instance, V4a2_VertinSkinEvent.TaskListUpdate, self.refreshUI, self)
end

function V4a2_VertinSkinClaimView:refreshUI()
	local skinMo = V4a2_VertinSkinModel.instance:getSkinTaskMo(self._actId)

	if not skinMo then
		return
	end

	local state = V4a2_VertinSkinHelper.getTaskDisplayState(skinMo, self._actId)

	gohelper.setActive(self._goNormal, state ~= V4a2_VertinSkinEnum.TaskState.Received)
	gohelper.setActive(self._goReceived, state == V4a2_VertinSkinEnum.TaskState.Received)

	if self._lastState and self._lastState ~= V4a2_VertinSkinEnum.TaskState.Received and state == V4a2_VertinSkinEnum.TaskState.Received then
		self:_playClaimFlow()
	end

	self._lastState = state
end

function V4a2_VertinSkinClaimView:_btnClaimOnClick()
	local skinMo = V4a2_VertinSkinModel.instance:getSkinTaskMo(self._actId)

	if not skinMo then
		return
	end

	V4a2_VertinSkinController.instance:requestClaimTask(skinMo)
end

function V4a2_VertinSkinClaimView:_playClaimFlow()
	self:clearFlowSequence()
	PopupController.instance:setPause(V4a2_VertinSkinEnum.PopPauseKey, true)

	local flowSequence = FlowSequence.New()

	flowSequence:addWork(DelayWork.New(V4a2_VertinSkinEnum.DelayTime.HasGetDelay))
	flowSequence:addWork(FunctionWork.New(function()
		PopupController.instance:setPause(V4a2_VertinSkinEnum.PopPauseKey, false)
	end))
	flowSequence:addWork(PopupViewFinishWork.New())

	self.flowSequence = flowSequence

	self.flowSequence:registerDoneListener(self._onFlowDone, self)
	self.flowSequence:start()
	UIBlockHelper.instance:startBlock(V4a2_VertinSkinEnum.UI_Block_Key, V4a2_VertinSkinEnum.DelayTime.ClaimAnimDelay)
end

function V4a2_VertinSkinClaimView:_onFlowDone()
	self.flowSequence = nil
end

function V4a2_VertinSkinClaimView:clearFlowSequence()
	if self.flowSequence then
		self.flowSequence:stop()

		self.flowSequence = nil
	end
end

function V4a2_VertinSkinClaimView:onDestroyView()
	V4a2_VertinSkinClaimView.super.onDestroyView(self)
	self:clearFlowSequence()
end

return V4a2_VertinSkinClaimView
