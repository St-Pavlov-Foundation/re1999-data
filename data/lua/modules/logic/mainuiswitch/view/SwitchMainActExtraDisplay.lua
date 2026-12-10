-- chunkname: @modules/logic/mainuiswitch/view/SwitchMainActExtraDisplay.lua

module("modules.logic.mainuiswitch.view.SwitchMainActExtraDisplay", package.seeall)

local SwitchMainActExtraDisplay = class("SwitchMainActExtraDisplay", MainActExtraDisplayBase)

function SwitchMainActExtraDisplay:onOpen()
	local isHide = self.viewParam.hideExtraDisPlay

	self:hideExtraDisPlay(isHide)

	if isHide then
		return
	end

	if VersionValidator.instance:isInReviewing() then
		gohelper.setActive(self._goright, false)
	end

	SwitchMainActExtraDisplay.super.onOpen(self)
end

function SwitchMainActExtraDisplay:hideExtraDisPlay(isHide)
	gohelper.setActive(self._btnrolestory.gameObject, not isHide)
	gohelper.setActive(self._btnreactivity.gameObject, not isHide)
end

function SwitchMainActExtraDisplay:onClose()
	return
end

function SwitchMainActExtraDisplay:onDestroyView()
	SwitchMainActExtraDisplay.super.onDestroyView(self)
	self:removeEventCb(RoleStoryController.instance, RoleStoryEvent.ActStoryChange, self._onStoryChange, self)
	self:removeEventCb(RoleStoryController.instance, RoleStoryEvent.StoryNewChange, self._onStoryNewChange, self)
	self:removeEventCb(ActivityController.instance, ActivityEvent.RefreshActivityState, self.onRefreshActivityState, self)
	self:removeEventCb(RedDotController.instance, RedDotEvent.UpdateActTag, self.onRefreshActivityState, self)
	self:removeEventCb(ActivityController.instance, ActivityEvent.ChangeActivityStage, self.onRefreshActivityState, self)
end

return SwitchMainActExtraDisplay
