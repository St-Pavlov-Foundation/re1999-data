-- chunkname: @modules/logic/versionactivity4_2/enter/view/subview/VersionActivity4_2AislingEnterView.lua

module("modules.logic.versionactivity4_2.enter.view.subview.VersionActivity4_2AislingEnterView", package.seeall)

local VersionActivity4_2AislingEnterView = class("VersionActivity4_2AislingEnterView", VersionActivityEnterBaseSubView)

function VersionActivity4_2AislingEnterView:onInitView()
	self._txtDescr = gohelper.findChildText(self.viewGO, "Left/#txt_Descr")
	self._txtLimitTime = gohelper.findChildText(self.viewGO, "Left/image_LimitTimeBG/#txt_LimitTime")
	self._btnEnter = gohelper.findChildButtonWithAudio(self.viewGO, "Right/#btn_Enter")
	self._goEnterRedDot = gohelper.findChild(self.viewGO, "Right/#btn_Enter/#go_reddot")
	self._btnLocked = gohelper.findChildButtonWithAudio(self.viewGO, "Right/#btn_Locked")
	self._txtUnLocked = gohelper.findChildText(self.viewGO, "Right/#btn_Locked/#txt_UnLocked")
	self._btnTrial = gohelper.findChildButtonWithAudio(self.viewGO, "Right/#go_Try/#btn_Trial")
	self._btnitem = gohelper.findChildButtonWithAudio(self.viewGO, "Right/#go_Try/#go_Tips/#btn_item")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function VersionActivity4_2AislingEnterView:addEvents()
	self._btnEnter:AddClickListener(self._btnEnterOnClick, self)
	self._btnLocked:AddClickListener(self._btnLockedOnClick, self)
	self._btnTrial:AddClickListener(self._btnTrialOnClick, self)
	self._btnitem:AddClickListener(self._btnitemOnClick, self)
end

function VersionActivity4_2AislingEnterView:removeEvents()
	self._btnEnter:RemoveClickListener()
	self._btnLocked:RemoveClickListener()
	self._btnTrial:RemoveClickListener()
	self._btnitem:RemoveClickListener()
end

function VersionActivity4_2AislingEnterView:_btnEnterOnClick()
	self:_enterLevelView()
end

function VersionActivity4_2AislingEnterView:_btnLockedOnClick()
	local status, toastId, paramList = ActivityHelper.getActivityStatusAndToast(self.actId)

	if status == ActivityEnum.ActivityStatus.NotUnlock and toastId then
		GameFacade.showToastWithTableParam(toastId, paramList)
	end
end

function VersionActivity4_2AislingEnterView:_btnTrialOnClick()
	if ActivityHelper.getActivityStatus(self.actId) == ActivityEnum.ActivityStatus.Normal then
		local episodeId = self.actCo.tryoutEpisode

		if episodeId <= 0 then
			logError("没有配置对应的试用关卡")

			return
		end

		local episodeCo = DungeonConfig.instance:getEpisodeCO(episodeId)

		if episodeCo then
			DungeonFightController.instance:enterFight(episodeCo.chapterId, episodeId)
		end
	else
		self:_btnLockedOnClick()
	end
end

function VersionActivity4_2AislingEnterView:_btnitemOnClick()
	return
end

function VersionActivity4_2AislingEnterView:_editableInitView()
	self._animator = self.viewGO:GetComponent(gohelper.Type_Animator)
end

function VersionActivity4_2AislingEnterView:onOpen()
	self.actId = self.viewContainer.activityId
	self.actCo = ActivityConfig.instance:getActivityCo(self.actId)
	RoleActivityEnum.LevelView[self.actId] = ViewName.AislingLevelView
	self._txtDescr.text = self.actCo.actDesc
	self._txtUnLocked.text = OpenHelper.getActivityUnlockTxt(self.actCo.openId)

	RedDotController.instance:addRedDot(self._goEnterRedDot, RedDotEnum.DotNode.Activity220Task, self.actId)
	VersionActivity4_2AislingEnterView.super.onOpen(self)
end

function VersionActivity4_2AislingEnterView:_enterLevelView()
	local condition = self.actCo.confirmCondition

	if string.nilorempty(condition) then
		AislingController.instance:enterEpisodeLevelView()

		return
	end

	local strs = string.split(condition, "=")
	local openId = tonumber(strs[2])
	local userid = PlayerModel.instance:getPlayinfo().userId
	local key = PlayerPrefsKey.EnterRoleActivity .. self.actId .. userid
	local hasTiped = PlayerPrefsHelper.getNumber(key, 0) == 1

	if OpenModel.instance:isFunctionUnlock(openId) or hasTiped then
		AislingController.instance:enterEpisodeLevelView()

		return
	end

	local openCO = OpenConfig.instance:getOpenCo(openId)
	local dungeonDisplay = DungeonConfig.instance:getEpisodeDisplay(openCO.episodeId)
	local dungeonName = DungeonConfig.instance:getEpisodeCO(openCO.episodeId).name
	local name = dungeonDisplay .. dungeonName

	GameFacade.showMessageBox(MessageBoxIdDefine.RoleActivityOpenTip, MsgBoxEnum.BoxType.Yes_No, function()
		PlayerPrefsHelper.setNumber(key, 1)
		AislingController.instance:enterEpisodeLevelView()
	end, nil, nil, nil, nil, nil, name)
end

function VersionActivity4_2AislingEnterView:everySecondCall()
	self:_refreshTime()
	self:_freshLockStatus()
end

function VersionActivity4_2AislingEnterView:_freshLockStatus()
	local status = ActivityHelper.getActivityStatus(self.actId)

	gohelper.setActive(self._btnEnter.gameObject, status ~= ActivityEnum.ActivityStatus.NotUnlock)
	gohelper.setActive(self._btnLocked.gameObject, status == ActivityEnum.ActivityStatus.NotUnlock)
end

function VersionActivity4_2AislingEnterView:_refreshTime()
	local actInfoMo = ActivityModel.instance:getActivityInfo()[self.actId]

	if actInfoMo then
		local offsetSecond = actInfoMo:getRealEndTimeStamp() - ServerTime.now()

		gohelper.setActive(self._txtLimitTime.gameObject, offsetSecond > 0)

		if offsetSecond > 0 then
			local dateStr = TimeUtil.SecondToActivityTimeFormat(offsetSecond)

			self._txtLimitTime.text = dateStr
		end
	end
end

return VersionActivity4_2AislingEnterView
