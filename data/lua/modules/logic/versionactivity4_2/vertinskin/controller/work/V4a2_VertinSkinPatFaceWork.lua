-- chunkname: @modules/logic/versionactivity4_2/vertinskin/controller/work/V4a2_VertinSkinPatFaceWork.lua

module("modules.logic.versionactivity4_2.vertinskin.controller.work.V4a2_VertinSkinPatFaceWork", package.seeall)

local V4a2_VertinSkinPatFaceWork = class("V4a2_VertinSkinPatFaceWork", PatFaceWorkBase)

function V4a2_VertinSkinPatFaceWork:checkCanPat()
	local actId = V4a2_VertinSkinConfig.instance:getConstActivityId()

	if ActivityHelper.getActivityStatus(actId) == ActivityEnum.ActivityStatus.Expired then
		return false
	end

	if V4a2_VertinSkinHelper.isPanelPoppedToday(actId) then
		return false
	end

	return true
end

function V4a2_VertinSkinPatFaceWork:startPat()
	self:_startBlock()
	TaskRpc.instance:sendGetTaskInfoRequest({
		TaskEnum.TaskType.VertinSkin
	}, self._onGetTaskInfo, self)
end

function V4a2_VertinSkinPatFaceWork:_onGetTaskInfo(cmd, resultCode, msg)
	if self._stopped then
		self:_endBlock()

		return
	end

	local actId = V4a2_VertinSkinConfig.instance:getConstActivityId()

	V4a2_VertinSkinModel.instance:initTaskList(actId)

	if V4a2_VertinSkinHelper.checkPanelPopup(actId) then
		ViewMgr.instance:registerCallback(ViewEvent.OnOpenViewFinish, self._onOpenViewFinish, self)
		ViewMgr.instance:registerCallback(ViewEvent.OnCloseViewFinish, self.onCloseViewFinish, self)
		V4a2_VertinSkinController.instance:openPanelView(actId)
		V4a2_VertinSkinHelper.markPanelPoppedToday(actId)

		return
	end

	self:_endBlock()
	self:patComplete()
end

function V4a2_VertinSkinPatFaceWork:_onOpenViewFinish(viewName)
	if self._patViewName == viewName then
		self:_endBlock()
	end
end

function V4a2_VertinSkinPatFaceWork:onCloseViewFinish(viewName)
	if string.nilorempty(self._patViewName) or self._patViewName == viewName then
		self:_endBlock()
		self:patComplete()
	end
end

function V4a2_VertinSkinPatFaceWork:clearWork()
	self._stopped = true

	self:_endBlock()
	ViewMgr.instance:unregisterCallback(ViewEvent.OnOpenViewFinish, self._onOpenViewFinish, self)
	ViewMgr.instance:unregisterCallback(ViewEvent.OnCloseViewFinish, self.onCloseViewFinish, self)
end

function V4a2_VertinSkinPatFaceWork:_startBlock()
	if self:_isBlock() then
		return
	end

	UIBlockMgr.instance:startBlock()
end

function V4a2_VertinSkinPatFaceWork:_endBlock()
	if not self:_isBlock() then
		return
	end

	UIBlockMgr.instance:endBlock()
end

function V4a2_VertinSkinPatFaceWork:_isBlock()
	return UIBlockMgr.instance:isBlock() and true or false
end

return V4a2_VertinSkinPatFaceWork
