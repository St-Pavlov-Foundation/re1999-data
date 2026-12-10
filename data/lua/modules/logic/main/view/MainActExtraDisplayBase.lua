-- chunkname: @modules/logic/main/view/MainActExtraDisplayBase.lua

module("modules.logic.main.view.MainActExtraDisplayBase", package.seeall)

local MainActExtraDisplayBase = class("MainActExtraDisplayBase", BaseView)

function MainActExtraDisplayBase:onInitView()
	self._goright = gohelper.findChild(self.viewGO, "right")
	self._btnrolestory = gohelper.findChildButton(self.viewGO, "right/#btn_rolestory")
	self._simagerolestory = gohelper.findChildSingleImage(self.viewGO, "right/#btn_rolestory/#simage_rolestory")
	self._imagerolestory = gohelper.findChildImage(self.viewGO, "right/#btn_rolestory/#simage_rolestory")
	self._gorolestoryred = gohelper.findChild(self.viewGO, "right/#btn_rolestory/#go_activityreddot")
	self._txtrolestory = gohelper.findChildTextMesh(self.viewGO, "right/#btn_rolestory/txt")
	self._gorolestorynew = gohelper.findChild(self.viewGO, "right/#btn_rolestory/new")
	self._btnreactivity = gohelper.findChildButtonWithAudio(self.viewGO, "right/#btn_activityreprint")
	self._imagereactivity = gohelper.findChildImage(self.viewGO, "right/#btn_activityreprint/image_activityreprint")
	self._goreactivityred = gohelper.findChild(self.viewGO, "right/#btn_activityreprint/#go_activityreprintreddot")
	self._txtreactivity = gohelper.findChildTextMesh(self.viewGO, "right/#btn_activityreprint/txt")
	self._goreactivitynew = gohelper.findChild(self.viewGO, "right/#btn_activityreprint/new")
	self._goreactivitylocked = gohelper.findChild(self.viewGO, "right/#btn_activityreprint/#go_Locked")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function MainActExtraDisplayBase:addEvents()
	return
end

function MainActExtraDisplayBase:removeEvents()
	return
end

function MainActExtraDisplayBase:_editableInitView()
	local seasonActivityConfig = ActivityConfig.instance:getSesonActivityConfig()

	self._seasonActId = seasonActivityConfig and seasonActivityConfig.id or Season123Model.instance:getCurSeasonId() or Season166Model.instance:getCurSeasonId()

	local rougeActivityConfig = ActivityConfig.instance:getRougeActivityConfig()

	self._rougeActId = rougeActivityConfig and rougeActivityConfig.id
	self._douququActId = VersionActivity2_3Enum.ActivityId.Act174
	self._act178ActId = VersionActivity2_4Enum.ActivityId.Pinball

	self:_initActs()
end

function MainActExtraDisplayBase:_initActs()
	self._actHandler = {}
	self._actGetStartTimeHandler = {}
	self._actRefreshBtnHandler = {}

	self:_addActsHandler()
	self:_addRefreshsBtnHandler()
	self:_initDefaultHandler()
end

function MainActExtraDisplayBase:_addActsHandler()
	self:_addActHandler(ActivityEnum.MainViewActivityState.RoleStoryActivity, self._getRoleStoryActivityStatus, self._getRoleStoryActivityStartTime)
	self:_addActHandler(ActivityEnum.MainViewActivityState.Survival, self._getSurvivalStatus, self._getSurvivalStartTime)
	self:_addActHandler(ActivityEnum.MainViewActivityState.Reactivity, self._getReactivityStatus, self._getReactivityStartTime)
	self:_addActHandler(ActivityEnum.MainViewActivityState.SeasonActivity, self._getSeasonActivityStatus, self._getSeasonActivityStartTime)
	self:_addActHandler(ActivityEnum.MainViewActivityState.Rouge, self._getRougeStatus, self._getRougeStartTime)
	self:_addActHandler(ActivityEnum.MainViewActivityState.DouQuQu, self._getDouQuQuStatus, self._getDouQuQuStartTime)
	self:_addActHandler(ActivityEnum.MainViewActivityState.Act178, self._getAct178Status, self._getAct178StartTime)
	self:_addActHandler(ActivityEnum.MainViewActivityState.Act182, self._getAct182Status, self._getAct182StartTime)
	self:_addActHandler(ActivityEnum.MainViewActivityState.WeekWalkHeart, self._getWeekWalkHeartStatus, self._getWeekWalkHeartStartTime)
	self:_addActHandler(ActivityEnum.MainViewActivityState.Act191, self._getAct191Status, self._getAct191StartTime)
	self:_addActHandler(ActivityEnum.MainViewActivityState.Rouge2, self._getRouge2Status, self._getRouge2StartTime)
	self:_addActHandler(ActivityEnum.MainViewActivityState.Arcade, self._getArcadeStatus, self._getArcadeStartTime)
end

function MainActExtraDisplayBase:_addRefreshsBtnHandler()
	self:_addRefreshBtnHandler(ActivityEnum.MainViewActivityState.RoleStoryActivity, self.refreshRoleStoryBtn)
	self:_addRefreshBtnHandler(ActivityEnum.MainViewActivityState.Survival, self.refreshSurvivalBtn)
	self:_addRefreshBtnHandler(ActivityEnum.MainViewActivityState.SeasonActivity, self.refreshSeasonBtn)
	self:_addRefreshBtnHandler(ActivityEnum.MainViewActivityState.Rouge, self.refreshRougeBtn)
	self:_addRefreshBtnHandler(ActivityEnum.MainViewActivityState.DouQuQu, self.refreshDouQuQuBtn)
	self:_addRefreshBtnHandler(ActivityEnum.MainViewActivityState.Act178, self.refreshAct178Btn)
	self:_addRefreshBtnHandler(ActivityEnum.MainViewActivityState.Act182, self.refreshAct182Btn)
	self:_addRefreshBtnHandler(ActivityEnum.MainViewActivityState.WeekWalkHeart, self.refreshWeekWalkHeartBtn)
	self:_addRefreshBtnHandler(ActivityEnum.MainViewActivityState.Act191, self.refreshAct191Btn)
	self:_addRefreshBtnHandler(ActivityEnum.MainViewActivityState.Rouge2, self.refreshRouge2Btn)
	self:_addRefreshBtnHandler(ActivityEnum.MainViewActivityState.Arcade, self.refreshArcadeBtn)
end

function MainActExtraDisplayBase:_initDefaultActHandler(id)
	local actCfg = ActivityConfig.instance:getActivityByExtraDisplayId(id)

	if actCfg and id >= ActivityEnum.MainViewActivityState.PartyGame then
		if not self._actHandler[id] then
			self._actHandler[id] = self._getCommonActStatus
		end

		if not self._actGetStartTimeHandler[id] then
			self._actGetStartTimeHandler[id] = self._getCommonActStartTime
		end

		if not self._actRefreshBtnHandler[id] then
			self._actRefreshBtnHandler[id] = self._refreshCommonActBtn
		end
	elseif not actCfg then
		logError(string.format("【H活动表 export_主界面活动外显】id:%s ,在【H活动表 export_活动】索引不到extraDisplayId为%s的活动", id, id))
	end
end

function MainActExtraDisplayBase:_initDefaultHandler()
	local tActivityConfig = ActivityConfig.instance
	local displayCfgList = tActivityConfig:getMainActExtraDisplayList()

	for _, cfg in pairs(displayCfgList) do
		local id = cfg.id

		self:_initDefaultActHandler(id)
	end
end

function MainActExtraDisplayBase:_addRefreshBtnHandler(id, handler)
	self._actRefreshBtnHandler[id] = handler
end

function MainActExtraDisplayBase:_addActHandler(id, getActStatusHandler, getStartTimeHandler)
	self._actHandler[id] = getActStatusHandler
	self._actGetStartTimeHandler[id] = getStartTimeHandler
end

function MainActExtraDisplayBase:_getSeasonActivityStatus()
	local seasonActId = self._seasonActId
	local status = seasonActId and ActivityHelper.getActivityStatus(seasonActId)

	return status == ActivityEnum.ActivityStatus.Normal
end

function MainActExtraDisplayBase:_getSeasonActivityStartTime()
	local seasonActId = self._seasonActId

	return seasonActId and ActivityModel.instance:getActStartTime(seasonActId)
end

function MainActExtraDisplayBase:_getReactivityStatus()
	local reactivityActId = ReactivityController.instance:getCurReactivityId()
	local define = reactivityActId and ReactivityEnum.ActivityDefine[reactivityActId]
	local storeActId = define and define.storeActId
	local reactivityStatus = storeActId and ActivityHelper.getActivityStatus(storeActId)

	return reactivityStatus == ActivityEnum.ActivityStatus.Normal
end

function MainActExtraDisplayBase:_getReactivityStartTime()
	local reactivityActId = ReactivityController.instance:getCurReactivityId()
	local define = ReactivityEnum.ActivityDefine[reactivityActId]
	local storeActId = define and define.storeActId
	local reactivityMo = storeActId and ActivityModel.instance:getActMO(storeActId)

	return reactivityMo and reactivityMo:getRealStartTimeStamp() * 1000
end

function MainActExtraDisplayBase:_getRoleStoryActivityStatus()
	local storyId = RoleStoryModel.instance:getCurActStoryId()
	local hasStory = storyId and storyId > 0 or false

	return hasStory
end

function MainActExtraDisplayBase:_getRoleStoryActivityStartTime()
	local storyId = RoleStoryModel.instance:getCurActStoryId()
	local hasStory = storyId and storyId > 0 or false
	local storyMo = hasStory and RoleStoryModel.instance:getMoById(storyId)

	return storyMo and storyMo:getActTime() * 1000
end

function MainActExtraDisplayBase:_getRougeStatus()
	local actId = self._rougeActId
	local status = actId and ActivityHelper.getActivityStatus(actId)

	return status == ActivityEnum.ActivityStatus.Normal
end

function MainActExtraDisplayBase:_getRougeStartTime()
	local actId = self._rougeActId
	local actMo = ActivityModel.instance:getActMO(actId)

	return actMo and actMo:getRealStartTimeStamp() * 1000
end

function MainActExtraDisplayBase:_getSurvivalStatus()
	local curVersionActivityId = SurvivalModel.instance:getCurVersionActivityId()
	local actId = curVersionActivityId
	local status = actId and ActivityHelper.getActivityStatus(actId)

	return status == ActivityEnum.ActivityStatus.Normal
end

function MainActExtraDisplayBase:_getSurvivalStartTime()
	local curVersionActivityId = SurvivalModel.instance:getCurVersionActivityId()
	local actId = curVersionActivityId
	local actMo = ActivityModel.instance:getActMO(actId)

	return actMo and actMo:getRealStartTimeStamp() * 1000
end

function MainActExtraDisplayBase:_getDouQuQuStatus()
	local actId = self._douququActId
	local status = actId and ActivityHelper.getActivityStatus(actId)

	return status == ActivityEnum.ActivityStatus.Normal
end

function MainActExtraDisplayBase:_getDouQuQuStartTime()
	local actId = self._douququActId
	local actMo = ActivityModel.instance:getActMO(actId)

	return actMo and actMo:getRealStartTimeStamp() * 1000
end

function MainActExtraDisplayBase:_getAct178Status()
	local actId = self._act178ActId
	local status = actId and ActivityHelper.getActivityStatus(actId)

	return status == ActivityEnum.ActivityStatus.Normal
end

function MainActExtraDisplayBase:_getAct178StartTime()
	local actId = self._act178ActId
	local actMo = ActivityModel.instance:getActMO(actId)

	return actMo and actMo:getRealStartTimeStamp() * 1000
end

function MainActExtraDisplayBase:_getAct182Status()
	local actId = self:_getBindActivityId(ActivityEnum.MainViewActivityState.Act182)
	local status = actId and ActivityHelper.getActivityStatus(actId)

	return status == ActivityEnum.ActivityStatus.Normal
end

function MainActExtraDisplayBase:_getAct182StartTime()
	local actId = self:_getBindActivityId(ActivityEnum.MainViewActivityState.Act182)
	local actMo = ActivityModel.instance:getActMO(actId)

	return actMo and actMo:getRealStartTimeStamp() * 1000
end

function MainActExtraDisplayBase:_getWeekWalkHeartStatus()
	local actId = self:_getBindActivityId(ActivityEnum.MainViewActivityState.WeekWalkHeart)
	local status = actId and ActivityHelper.getActivityStatus(actId)

	return status == ActivityEnum.ActivityStatus.Normal
end

function MainActExtraDisplayBase:_getWeekWalkHeartStartTime()
	local actId = self:_getBindActivityId(ActivityEnum.MainViewActivityState.WeekWalkHeart)
	local actMo = ActivityModel.instance:getActMO(actId)

	return actMo and actMo:getRealStartTimeStamp() * 1000
end

function MainActExtraDisplayBase:_getAct191Status()
	local actId = self:_getBindActivityId(ActivityEnum.MainViewActivityState.Act191)
	local status = actId and ActivityHelper.getActivityStatus(actId)

	return status == ActivityEnum.ActivityStatus.Normal
end

function MainActExtraDisplayBase:_getAct191StartTime()
	local actId = self:_getBindActivityId(ActivityEnum.MainViewActivityState.Act191)
	local actMo = ActivityModel.instance:getActMO(actId)

	return actMo and actMo:getRealStartTimeStamp() * 1000
end

function MainActExtraDisplayBase:_getRouge2Status()
	local actId = self:_getBindActivityId(ActivityEnum.MainViewActivityState.Rouge2)
	local status = actId and ActivityHelper.getActivityStatus(actId)

	return status == ActivityEnum.ActivityStatus.Normal
end

function MainActExtraDisplayBase:_getRouge2StartTime()
	local actId = self:_getBindActivityId(ActivityEnum.MainViewActivityState.Rouge2)
	local actMo = ActivityModel.instance:getActMO(actId)

	return actMo and actMo:getRealStartTimeStamp() * 1000
end

function MainActExtraDisplayBase:_getArcadeStatus()
	local actId = self:_getBindActivityId(ActivityEnum.MainViewActivityState.Arcade)
	local status = actId and ActivityHelper.getActivityStatus(actId)

	return status == ActivityEnum.ActivityStatus.Normal
end

function MainActExtraDisplayBase:_getArcadeStartTime()
	local actId = self:_getBindActivityId(ActivityEnum.MainViewActivityState.Arcade)
	local actMo = ActivityModel.instance:getActMO(actId)

	return actMo and actMo:getRealStartTimeStamp() * 1000
end

function MainActExtraDisplayBase:_getCommonActStatus(id)
	local actId = self:_getBindActivityId(id)
	local status = actId and ActivityHelper.getActivityStatus(actId)

	return status == ActivityEnum.ActivityStatus.Normal
end

function MainActExtraDisplayBase:_getCommonActStartTime(id)
	local actId = self:_getBindActivityId(id)
	local actMo = ActivityModel.instance:getActMO(actId)

	return actMo and actMo:getRealStartTimeStamp() * 1000
end

function MainActExtraDisplayBase:_onStoryChange()
	self:onRefreshActivityState()
end

function MainActExtraDisplayBase:_onStoryNewChange()
	self:refreshRoleStoryRed()
end

function MainActExtraDisplayBase:_roleStoryLoadImage(path, callback, callbackTarget)
	if string.nilorempty(path) then
		logError("MainActExtraDisplayBase:_roleStoryLoadImage path nil")

		return
	end

	self._simagerolestory:LoadImage(path, callback, callbackTarget)
end

function MainActExtraDisplayBase:refreshRougeBtn()
	gohelper.setActive(self._btnrolestory, true)

	local activityConfig = ActivityConfig.instance:getRougeActivityConfig()

	self:_roleStoryLoadImage(activityConfig.extraDisplayIcon, self.onLoadImage, self)

	self._txtrolestory.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("mainview_rougeactextradisplay"), activityConfig.tabName)
end

function MainActExtraDisplayBase:refreshDouQuQuBtn()
	gohelper.setActive(self._btnrolestory, true)

	local activityConfig = ActivityConfig.instance:getActivityCo(self._douququActId)

	self:_roleStoryLoadImage(activityConfig.extraDisplayIcon, self.onLoadImage, self)

	self._txtrolestory.text = ""
end

function MainActExtraDisplayBase:refreshSurvivalBtn()
	gohelper.setActive(self._btnrolestory, true)

	local curVersionActivityId = SurvivalModel.instance:getCurVersionActivityId()
	local activityConfig = ActivityConfig.instance:getActivityCo(curVersionActivityId)

	self:_roleStoryLoadImage(activityConfig.extraDisplayIcon, self.onLoadImage, self)

	self._txtrolestory.text = ""
end

function MainActExtraDisplayBase:refreshAct178Btn()
	gohelper.setActive(self._btnrolestory, true)

	local activityConfig = ActivityConfig.instance:getActivityCo(self._act178ActId)

	self:_roleStoryLoadImage(activityConfig.extraDisplayIcon, self.onLoadImage, self)

	self._txtrolestory.text = ""
end

function MainActExtraDisplayBase:refreshAct182Btn()
	gohelper.setActive(self._btnrolestory, true)

	local actId = self:_getBindActivityId(ActivityEnum.MainViewActivityState.Act182)
	local activityConfig = ActivityConfig.instance:getActivityCo(actId)

	self:_roleStoryLoadImage(activityConfig.extraDisplayIcon, self.onLoadImage, self)

	self._txtrolestory.text = ""
end

function MainActExtraDisplayBase:refreshWeekWalkHeartBtn()
	gohelper.setActive(self._btnrolestory, true)

	local actId = self:_getBindActivityId(ActivityEnum.MainViewActivityState.WeekWalkHeart)
	local activityConfig = ActivityConfig.instance:getActivityCo(actId)

	self:_roleStoryLoadImage(activityConfig.extraDisplayIcon, self.onLoadImage, self)

	local config = ActivityConfig.instance:getActivityCo(ActivityEnum.Activity.WeekWalkHeartShow)

	self._txtrolestory.text = config.name
end

function MainActExtraDisplayBase:refreshAct191Btn()
	gohelper.setActive(self._btnrolestory, true)

	local actId = self:_getBindActivityId(ActivityEnum.MainViewActivityState.Act191)
	local activityConfig = ActivityConfig.instance:getActivityCo(actId)

	self:_roleStoryLoadImage(activityConfig.extraDisplayIcon, self.onLoadImage, self)

	self._txtrolestory.text = ""
end

function MainActExtraDisplayBase:refreshRouge2Btn()
	gohelper.setActive(self._btnrolestory, true)

	local actId = self:_getBindActivityId(ActivityEnum.MainViewActivityState.Rouge2)
	local activityConfig = ActivityConfig.instance:getActivityCo(actId)

	self:_roleStoryLoadImage(activityConfig.extraDisplayIcon, self.onLoadImage, self)

	self._txtrolestory.text = ""

	local activityCo = ActivityConfig.instance:getActivityCo(actId)

	RedDotController.instance:addRedDot(self._gorolestoryred, activityCo.redDotId)

	local hasNew = ActivityStageHelper.checkOneActivityStageHasChange(actId)

	gohelper.setActive(self._gorolestorynew, hasNew)
	gohelper.setActive(self._gorolestoryred, not hasNew)
end

function MainActExtraDisplayBase:refreshArcadeBtn()
	gohelper.setActive(self._btnrolestory, true)

	local actId = self:_getBindActivityId(ActivityEnum.MainViewActivityState.Arcade)
	local activityConfig = ActivityConfig.instance:getActivityCo(actId)

	self:_roleStoryLoadImage(activityConfig.extraDisplayIcon, self.onLoadImage, self)

	self._txtrolestory.text = ""

	local activityCo = ActivityConfig.instance:getActivityCo(actId)

	RedDotController.instance:addRedDot(self._gorolestoryred, activityCo.redDotId)

	local hasNew = ActivityStageHelper.checkOneActivityStageHasChange(actId)

	gohelper.setActive(self._gorolestorynew, hasNew)
	gohelper.setActive(self._gorolestoryred, not hasNew)
end

function MainActExtraDisplayBase:_refreshCommonActBtn(id)
	gohelper.setActive(self._btnrolestory, true)

	local actId = self:_getBindActivityId(id)
	local activityConfig = ActivityConfig.instance:getActivityCo(actId)

	self:_roleStoryLoadImage(activityConfig.extraDisplayIcon, self.onLoadImage, self)

	self._txtrolestory.text = ""

	local activityCo = ActivityConfig.instance:getActivityCo(actId)

	RedDotController.instance:addRedDot(self._gorolestoryred, activityCo.redDotId)

	local hasNew = ActivityStageHelper.checkOneActivityStageHasChange(actId)

	gohelper.setActive(self._gorolestorynew, hasNew)
	gohelper.setActive(self._gorolestoryred, not hasNew)
end

function MainActExtraDisplayBase:onLoadImage()
	self._imagerolestory:SetNativeSize()
end

function MainActExtraDisplayBase:refreshSeasonBtn()
	gohelper.setActive(self._btnrolestory, true)

	local activityConfig = ActivityConfig.instance:getSesonActivityConfig()

	self:_roleStoryLoadImage(activityConfig.extraDisplayIcon, self.onLoadImage, self)

	self._txtrolestory.text = activityConfig.name

	local actId = self._seasonActId
	local activityCo = ActivityConfig.instance:getActivityCo(actId)

	RedDotController.instance:addRedDot(self._gorolestoryred, activityCo.redDotId)

	local hasNew = ActivityStageHelper.checkOneActivityStageHasChange(actId)

	gohelper.setActive(self._gorolestorynew, hasNew)
	gohelper.setActive(self._gorolestoryred, not hasNew)
end

function MainActExtraDisplayBase:refreshRoleStoryBtn()
	local storyId = RoleStoryModel.instance:getCurActStoryId()
	local hasStory = storyId > 0

	gohelper.setActive(self._btnrolestory, hasStory)

	if hasStory then
		local co = RoleStoryConfig.instance:getStoryById(storyId)

		self:_roleStoryLoadImage(string.format("singlebg/dungeon/rolestory_singlebg/%s.png", co.main_pic), self.onLoadImage, self)

		local storyName = co.mainviewName

		if string.nilorempty(storyName) then
			storyName = co.name
		end

		self._txtrolestory.text = storyName

		RedDotController.instance:addRedDot(self._gorolestoryred, RedDotEnum.DotNode.NecrologistStory)
	end

	self:refreshRoleStoryRed()
end

function MainActExtraDisplayBase:refreshRoleStoryRed()
	if self.activityShowState ~= ActivityEnum.MainViewActivityState.RoleStoryActivity then
		return
	end

	local storyId = RoleStoryModel.instance:getCurActStoryId()
	local hasStory = storyId > 0

	if not hasStory then
		return
	end

	local storyMo = RoleStoryModel.instance:getMoById(storyId)
	local actId = storyMo.cfg.activityId
	local hasNew = ActivityStageHelper.checkOneActivityStageHasChange(actId)

	gohelper.setActive(self._gorolestorynew, hasNew)
	gohelper.setActive(self._gorolestoryred, not hasNew)
end

function MainActExtraDisplayBase:refreshReactivityBtn()
	local actId = ReactivityController.instance:getCurReactivityId()
	local status = actId and ActivityHelper.getActivityStatusAndToast(actId)
	local reactivityShow = self.activityShowState == ActivityEnum.MainViewActivityState.Reactivity

	gohelper.setActive(self._btnreactivity, reactivityShow)

	if reactivityShow then
		local actCo = ActivityConfig.instance:getActivityCo(actId)

		self._txtreactivity.text = actCo and actCo.name or ""

		local hasNew = status == ActivityEnum.ActivityStatus.Normal and ActivityStageHelper.checkOneActivityStageHasChange(actId)

		gohelper.setActive(self._goreactivityred, not hasNew)
		gohelper.setActive(self._goreactivitynew, hasNew)
		gohelper.setActive(self._goreactivitylocked, status == ActivityEnum.ActivityStatus.NotUnlock)
		self:addReactivityRed()
	end
end

function MainActExtraDisplayBase:addReactivityRed()
	local actId = ReactivityController.instance:getCurReactivityId()

	if actId then
		local actCo = ActivityConfig.instance:getActivityCo(actId)

		if actCo and actCo.redDotId > 0 then
			RedDotController.instance:addRedDot(self._goreactivityred, actCo.redDotId)
		end
	end
end

function MainActExtraDisplayBase:checkShowActivityEnter()
	local showState = ActivityEnum.MainViewActivityState.None

	self._curActDisplayConfig = nil

	local lastStartTime = 0
	local actList = ActivityConfig.instance:getMainActExtraDisplayList()

	for i, v in ipairs(actList) do
		local handler = self._actHandler[v.id]

		if not handler then
			logError("MainActExtraDisplayBase 活动没有对应的handler id:" .. tostring(v.id))
		end

		if handler and handler(self, v.id) then
			local getStartTimeHandler = self._actGetStartTimeHandler[v.id]
			local time = getStartTimeHandler(self, v.id)

			if lastStartTime <= time then
				lastStartTime = time
				showState = v.id
				self._curActDisplayConfig = v
			end
		end
	end

	self.activityShowState = showState

	recthelper.setAnchorY(self._goright.transform, self.activityShowState == ActivityEnum.MainViewActivityState.None and 0 or -40)

	if SLFramework.FrameworkSettings.IsEditor then
		logNormal("MainActExtraDisplayBase:checkShowActivityEnter showState:" .. tostring(showState))
	end
end

function MainActExtraDisplayBase:check2_0DungeonReddot()
	local status = ActivityHelper.getActivityStatus(VersionActivity2_0Enum.ActivityId.Dungeon)

	if status == ActivityEnum.ActivityStatus.Normal then
		Activity161Controller.instance:checkHasUnDoElement()
	end
end

function MainActExtraDisplayBase:_getCurBindActivityId()
	return self:_getBindActivityId(self.activityShowState)
end

function MainActExtraDisplayBase:_getBindActivityId(showState)
	local config = ActivityConfig.instance:getActivityByExtraDisplayId(showState)

	return config and config.id
end

function MainActExtraDisplayBase:onRefreshActivityState()
	self:checkShowActivityEnter()
	self:refreshReactivityBtn()
	self:_refreshBtns()
	self:check2_0DungeonReddot()
end

function MainActExtraDisplayBase:_refreshBtns()
	gohelper.setActive(self._btnrolestory, false)

	if not self._curActDisplayConfig then
		return
	end

	local handler = self._actRefreshBtnHandler[self.activityShowState]

	if handler then
		handler(self, self.activityShowState)
	end
end

function MainActExtraDisplayBase:_addEventCb()
	self:addEventCb(RoleStoryController.instance, RoleStoryEvent.ActStoryChange, self._onStoryChange, self)
	self:addEventCb(RoleStoryController.instance, RoleStoryEvent.StoryNewChange, self._onStoryNewChange, self)
	self:addEventCb(ActivityController.instance, ActivityEvent.RefreshActivityState, self.onRefreshActivityState, self)
	self:addEventCb(RedDotController.instance, RedDotEvent.UpdateActTag, self.onRefreshActivityState, self)
	self:addEventCb(ActivityController.instance, ActivityEvent.ChangeActivityStage, self.onRefreshActivityState, self)
end

function MainActExtraDisplayBase:onOpen()
	self:_addEventCb()
	self:onRefreshActivityState()
	self:showKeyTips()
end

function MainActExtraDisplayBase:showKeyTips()
	self._keytipsReactivity = gohelper.findChild(self._btnreactivity.gameObject, "#go_pcbtn")
	self._keytipsRoleStory = gohelper.findChild(self._btnrolestory.gameObject, "#go_pcbtn")

	PCInputController.instance:showkeyTips(self._keytipsReactivity, PCInputModel.Activity.MainActivity, PCInputModel.MainActivityFun.curActivity)
	PCInputController.instance:showkeyTips(self._keytipsRoleStory, PCInputModel.Activity.MainActivity, PCInputModel.MainActivityFun.curActivity)
end

function MainActExtraDisplayBase:onClose()
	return
end

function MainActExtraDisplayBase:onDestroyView()
	if self._simagerolestory then
		self._simagerolestory:UnLoadImage()
	end
end

return MainActExtraDisplayBase
