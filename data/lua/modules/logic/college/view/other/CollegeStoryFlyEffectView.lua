-- chunkname: @modules/logic/college/view/other/CollegeStoryFlyEffectView.lua

module("modules.logic.college.view.other.CollegeStoryFlyEffectView", package.seeall)

local CollegeStoryFlyEffectView = class("CollegeStoryFlyEffectView", BaseView)
local StartPosition = Vector2.New(0, 0)
local flyType = {
	Buff = 2,
	Story = 1
}

function CollegeStoryFlyEffectView:onInitView()
	self._goMilestoneEntry = gohelper.findChild(self.viewGO, "Left/Btns/#btn_progress/bg")
	self._tranBuffEntry = gohelper.findChild(self.viewGO, "Left/Btns/#btn_buff/clickarea").transform
	self._tranMilestoneEntry = self._goMilestoneEntry.transform
	self._trans = self:getUserDataTb_()
	self._trans[flyType.Story] = self._tranMilestoneEntry
	self._trans[flyType.Buff] = self._tranBuffEntry
	self._goFlyEffects = self:getUserDataTb_()
	self._ignoreViewList = {
		ViewName.CollegeToastView,
		ViewName.CollegeCurrencyTipsView,
		ViewName.ToastView,
		ViewName.GMToolView,
		ViewName.GMToolView2,
		ViewName.MessageBoxView,
		ViewName.TopMessageBoxView,
		ViewName.GuideView,
		ViewName.GuideView2,
		ViewName.GuideStepEditor
	}
end

function CollegeStoryFlyEffectView:addEvents()
	self:addEventCb(CollegeController.instance, CollegeEvent.OnFlyStoryEffect, self._onFlyStoryEffect, self)
	self:addEventCb(CollegeController.instance, CollegeEvent.OnFlyBuffEffect, self._onFlyBuffEffect, self)
end

function CollegeStoryFlyEffectView:removeEvents()
	return
end

function CollegeStoryFlyEffectView:_onFlyBuffEffect()
	self:flyEffectTo(flyType.Buff)
end

function CollegeStoryFlyEffectView:_onFlyStoryEffect()
	TaskDispatcher.cancelTask(self._tryFlyStoryEffect, self)
	TaskDispatcher.runDelay(self._tryFlyStoryEffect, self, 0.3)
end

function CollegeStoryFlyEffectView:_tryFlyStoryEffect()
	local isTop = ViewHelper.instance:checkViewOnTheTop(self.viewName, self._ignoreViewList)

	if not isTop or not CollegeModel.instance:isViewVisible(self.viewName) then
		return
	end

	self:flyEffectTo(flyType.Story)
end

function CollegeStoryFlyEffectView:flyEffectTo(type)
	local flyEffect = self:getFlyEffect(type)
	local endPosition = recthelper.rectToRelativeAnchorPos(self._trans[type].position, flyEffect.transform)

	flyEffect.startPosition = StartPosition
	flyEffect.endPosition = endPosition

	flyEffect:StartFlying()
end

function CollegeStoryFlyEffectView:getFlyEffect(type)
	if not self._goFlyEffects[type] then
		local goFlyEffect = self:getResInst(CollegeEnum.PrefabPath.FlyEffect, self.viewGO, "#go_FlyEffect")

		gohelper.setActive(goFlyEffect, true)

		self._goFlyEffects[type] = gohelper.findChildComponent(goFlyEffect, "fly", typeof(UnityEngine.UI.UIFlying))
	end

	return self._goFlyEffects[type]
end

function CollegeStoryFlyEffectView:onClose()
	TaskDispatcher.cancelTask(self._tryFlyStoryEffect, self)
end

return CollegeStoryFlyEffectView
