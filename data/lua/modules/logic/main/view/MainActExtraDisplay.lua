-- chunkname: @modules/logic/main/view/MainActExtraDisplay.lua

module("modules.logic.main.view.MainActExtraDisplay", package.seeall)

local MainActExtraDisplay = class("MainActExtraDisplay", MainActExtraDisplayBase)

function MainActExtraDisplay:addEvents()
	self._btnrolestory:AddClickListener(self._btnrolestoryOnClick, self)
	self._btnreactivity:AddClickListener(self._btnreactivityOnClick, self)
	self:addEventCb(PCInputController.instance, PCInputEvent.NotifyEnterCurActivity, self.OnNotifyEnterCurActivity, self)
end

function MainActExtraDisplay:removeEvents()
	self._btnrolestory:RemoveClickListener()
	self._btnreactivity:RemoveClickListener()
	self:removeEventCb(PCInputController.instance, PCInputEvent.NotifyEnterCurActivity, self.OnNotifyEnterCurActivity, self)
end

function MainActExtraDisplay:_btnreactivityOnClick()
	local actId = ReactivityController.instance:getCurReactivityId()

	if GameBranchMgr.instance:isOnVer(2, 9) then
		ActivityStageHelper.recordOneActivityStage(actId)

		if SettingsModel.instance:isOverseas() then
			ViewMgr.instance:openView(ViewName.VersionActivity3_0_v2a1_ReactivityEnterview)
		else
			ViewMgr.instance:openView(ViewName.V2a3_ReactivityEnterview)
		end
	else
		self:_getEnterController():openVersionActivityEnterViewIfNotOpened(nil, nil, actId, true)
	end
end

function MainActExtraDisplay:OnNotifyEnterCurActivity()
	if self._btnreactivity.gameObject.activeSelf then
		self:_btnreactivityOnClick()
	end

	self:_btnrolestoryOnClick()
end

function MainActExtraDisplay:_btnrolestoryOnClick()
	local handler = self._actClickHandler[self.activityShowState]

	if handler then
		handler(self, self.activityShowState)
	end
end

function MainActExtraDisplay:_onRoleStoryClick()
	AudioMgr.instance:trigger(AudioEnum.UI.UI_Rolesopen)

	local storyId = RoleStoryModel.instance:getCurActStoryId()

	if not storyId or storyId == 0 then
		return
	end

	local cfg = RoleStoryConfig.instance:getStoryById(storyId)

	self:_getEnterController():openVersionActivityEnterViewIfNotOpened(nil, nil, cfg.activityId)
end

function MainActExtraDisplay:_onSeasonClick()
	AudioMgr.instance:trigger(AudioEnum.UI.UI_Common_Click)

	local actId = self._seasonActId

	self:_getEnterController():openVersionActivityEnterViewIfNotOpened(nil, nil, actId)
end

function MainActExtraDisplay:_onRougeClick()
	AudioMgr.instance:trigger(AudioEnum.UI.UI_Common_Click)
	RougeController.instance:openRougeMainView()
end

function MainActExtraDisplay:_onSurvivalClick()
	AudioMgr.instance:trigger(AudioEnum.UI.UI_Common_Click)

	local curVersionActivityId = SurvivalModel.instance:getCurVersionActivityId()

	self:_getEnterController():openVersionActivityEnterViewIfNotOpened(nil, nil, curVersionActivityId)
end

function MainActExtraDisplay:_onDouQuQuClick()
	AudioMgr.instance:trigger(AudioEnum.UI.UI_Common_Click)

	local actId = self._douququActId

	self:_getEnterController():openVersionActivityEnterViewIfNotOpened(nil, nil, actId)
end

function MainActExtraDisplay:_onAct178Click()
	AudioMgr.instance:trigger(AudioEnum.UI.UI_Common_Click)

	local actId = self._act178ActId

	self:_getEnterController():openVersionActivityEnterViewIfNotOpened(nil, nil, actId)
end

function MainActExtraDisplay:_onAct182Click()
	AudioMgr.instance:trigger(AudioEnum.UI.UI_Common_Click)

	local actId = self:_getBindActivityId(ActivityEnum.MainViewActivityState.Act182)

	self:_getEnterController():openVersionActivityEnterViewIfNotOpened(nil, nil, actId)
end

function MainActExtraDisplay:_onWeekWalkHeartClick()
	AudioMgr.instance:trigger(AudioEnum.UI.UI_Common_Click)

	local actId = ActivityEnum.Activity.WeekWalkHeartShow

	self:_getEnterController():openVersionActivityEnterViewIfNotOpened(nil, nil, actId)
end

function MainActExtraDisplay:_onAct191Click()
	AudioMgr.instance:trigger(AudioEnum.UI.UI_Common_Click)

	local actId = self:_getBindActivityId(ActivityEnum.MainViewActivityState.Act191)

	self:_getEnterController():openVersionActivityEnterViewIfNotOpened(nil, nil, actId)
end

function MainActExtraDisplay:_onActRouge2Click()
	AudioMgr.instance:trigger(AudioEnum.UI.UI_Common_Click)

	local actId = self:_getBindActivityId(ActivityEnum.MainViewActivityState.Rouge2)

	self:_getEnterController():openVersionActivityEnterViewIfNotOpened(nil, nil, actId, true)
end

function MainActExtraDisplay:_onActArcadeClick()
	AudioMgr.instance:trigger(AudioEnum.UI.UI_Common_Click)

	local actId = self:_getBindActivityId(ActivityEnum.MainViewActivityState.Arcade)

	self:_getEnterController():openVersionActivityEnterViewIfNotOpened(nil, nil, actId)
end

function MainActExtraDisplay:_onCommonActClick(id)
	AudioMgr.instance:trigger(AudioEnum.UI.UI_Common_Click)

	local actId = self:_getBindActivityId(id)

	self:_getEnterController():openVersionActivityEnterViewIfNotOpened(nil, nil, actId)
end

function MainActExtraDisplay:_getEnterController()
	local enterView = self.viewContainer:getMainActivityEnterView()

	return enterView:getCurEnterController()
end

function MainActExtraDisplay:_initActs()
	self._actHandler = {}
	self._actGetStartTimeHandler = {}
	self._actClickHandler = {}
	self._actRefreshBtnHandler = {}

	self:_addActsHandler()
	self:_addClicksHandler()
	self:_addRefreshsBtnHandler()
	self:_initDefaultHandler()
end

function MainActExtraDisplay:_addClicksHandler()
	self:_addClickHandler(ActivityEnum.MainViewActivityState.RoleStoryActivity, self._onRoleStoryClick)
	self:_addClickHandler(ActivityEnum.MainViewActivityState.Survival, self._onSurvivalClick)
	self:_addClickHandler(ActivityEnum.MainViewActivityState.SeasonActivity, self._onSeasonClick)
	self:_addClickHandler(ActivityEnum.MainViewActivityState.Rouge, self._onRougeClick)
	self:_addClickHandler(ActivityEnum.MainViewActivityState.DouQuQu, self._onDouQuQuClick)
	self:_addClickHandler(ActivityEnum.MainViewActivityState.Act178, self._onAct178Click)
	self:_addClickHandler(ActivityEnum.MainViewActivityState.Act182, self._onAct182Click)
	self:_addClickHandler(ActivityEnum.MainViewActivityState.WeekWalkHeart, self._onWeekWalkHeartClick)
	self:_addClickHandler(ActivityEnum.MainViewActivityState.Act191, self._onAct191Click)
	self:_addClickHandler(ActivityEnum.MainViewActivityState.Rouge2, self._onActRouge2Click)
	self:_addClickHandler(ActivityEnum.MainViewActivityState.Arcade, self._onActArcadeClick)
end

function MainActExtraDisplay:_initDefaultActHandler(id)
	local actCfg = ActivityConfig.instance:getActivityByExtraDisplayId(id)

	if actCfg and id >= ActivityEnum.MainViewActivityState.PartyGame then
		if not self._actHandler[id] then
			self._actHandler[id] = self._getCommonActStatus
		end

		if not self._actGetStartTimeHandler[id] then
			self._actGetStartTimeHandler[id] = self._getCommonActStartTime
		end

		if not self._actClickHandler[id] then
			self._actClickHandler[id] = self._onCommonActClick
		end

		if not self._actRefreshBtnHandler[id] then
			self._actRefreshBtnHandler[id] = self._refreshCommonActBtn
		end
	elseif not actCfg then
		logError(string.format("【H活动表 export_主界面活动外显】id:%s ,在【H活动表 export_活动】索引不到extraDisplayId为%s的活动", id, id))
	end
end

function MainActExtraDisplay:_addClickHandler(id, handler)
	self._actClickHandler[id] = handler
end

return MainActExtraDisplay
