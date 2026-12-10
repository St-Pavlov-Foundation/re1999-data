-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterMainView.lua

module("modules.logic.tac.tac.view.outer.TacOuterMainView", package.seeall)

local TacOuterMainView = class("TacOuterMainView", BaseView)

function TacOuterMainView:onInitView()
	self._txtLeftTime = gohelper.findChildText(self.viewGO, "#txt_LeftTime")
	self._btnTask = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_Task")
	self._btnTalent = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_Talent")
	self._gotalentLock = gohelper.findChild(self.viewGO, "#btn_Talent/#go_talentLock")
	self._btnRank = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_Rank")
	self._btnAchievement = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_Achievement")
	self._btnPlayerlevel = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_Playerlevel")
	self._golevelNormal = gohelper.findChild(self.viewGO, "#btn_Playerlevel/#go_levelNormal")
	self._simagebadgeIcon = gohelper.findChildSingleImage(self.viewGO, "#btn_Playerlevel/#go_levelNormal/bg/#simage_badgeicon")
	self._imagecirclefg = gohelper.findChildImage(self.viewGO, "#btn_Playerlevel/#go_levelNormal/image_circlebg/#image_circlefg")
	self._txtlevelNum = gohelper.findChildText(self.viewGO, "#btn_Playerlevel/#go_levelNormal/#txt_levelNum")
	self._imagelevel = gohelper.findChildImage(self.viewGO, "#btn_Playerlevel/#go_levelNormal/#image_level")
	self._txtlevelName = gohelper.findChildText(self.viewGO, "#btn_Playerlevel/#go_levelNormal/#txt_levelName")
	self._btnladder = gohelper.findChildButtonWithAudio(self.viewGO, "bottomright/#btn_ladder")
	self._goRankStr = gohelper.findChild(self.viewGO, "bottomright/#btn_ladder/#go_RankStr")
	self._txtRankStr = gohelper.findChildText(self.viewGO, "bottomright/#btn_ladder/#go_RankStr/#txt_RankStr")
	self._goRankNum = gohelper.findChild(self.viewGO, "bottomright/#btn_ladder/#go_RankNum")
	self._txtRankNum = gohelper.findChildText(self.viewGO, "bottomright/#btn_ladder/#go_RankNum/#txt_RankNum")
	self._btnladderGiveUp = gohelper.findChildButtonWithAudio(self.viewGO, "bottomright/#btn_ladder/#btn_ladderGiveUp")
	self._goladderBg = gohelper.findChild(self.viewGO, "bottomright/#btn_ladder/#btn_ladderGiveUp/bg")
	self._golocked = gohelper.findChild(self.viewGO, "bottomright/#btn_ladder/#go_locked")
	self._btnstart = gohelper.findChildButtonWithAudio(self.viewGO, "bottomright/#btn_start")
	self._btnGiveUp = gohelper.findChildButtonWithAudio(self.viewGO, "bottomright/#btn_start/#btn_GiveUp")
	self._goRound = gohelper.findChild(self.viewGO, "bottomright/#btn_start/#go_Round")
	self._txtcurRound = gohelper.findChildText(self.viewGO, "bottomright/#btn_start/#go_Round/#txt_curRound")
	self._gotopleft = gohelper.findChild(self.viewGO, "#go_topleft")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function TacOuterMainView:addEvents()
	self._btnTask:AddClickListener(self._btnTaskOnClick, self)
	self._btnTalent:AddClickListener(self._btnTalentOnClick, self)
	self._btnRank:AddClickListener(self._btnRankOnClick, self)
	self._btnAchievement:AddClickListener(self._btnAchievementOnClick, self)
	self._btnPlayerlevel:AddClickListener(self._btnPlayerlevelOnClick, self)
	self._btnladder:AddClickListener(self._btnladderOnClick, self)
	self._btnstart:AddClickListener(self._btnstartOnClick, self)
	self._btnGiveUp:AddClickListener(self._btnGiveUpOnClick, self)
	self._btnladderGiveUp:AddClickListener(self._btnladderGiveUpOnClick, self)
	self:addEventCb(TacController.instance, TacOuterEvent.OnPveAbandonReply, self.refreshUI, self)
	self:addEventCb(TacController.instance, TacOuterEvent.RefreshPvpInfo, self.refreshUI, self)
	self:addEventCb(TacController.instance, TacOuterEvent.GiveUpPvp, self.refreshUI, self)
	self:addEventCb(ViewMgr.instance, ViewEvent.OnCloseView, self._onCloseView, self, LuaEventSystem.Low)
end

function TacOuterMainView:removeEvents()
	self._btnTask:RemoveClickListener()
	self._btnTalent:RemoveClickListener()
	self._btnRank:RemoveClickListener()
	self._btnAchievement:RemoveClickListener()
	self._btnPlayerlevel:RemoveClickListener()
	self._btnladder:RemoveClickListener()
	self._btnstart:RemoveClickListener()
	self._btnGiveUp:RemoveClickListener()
	self._btnladderGiveUp:RemoveClickListener()
	self:removeEventCb(TacController.instance, TacOuterEvent.OnPveAbandonReply, self.refreshUI, self)
	self:removeEventCb(TacController.instance, TacOuterEvent.RefreshPvpInfo, self.refreshUI, self)
	self:removeEventCb(TacController.instance, TacOuterEvent.GiveUpPvp, self.refreshUI, self)
	self:removeEventCb(ViewMgr.instance, ViewEvent.OnCloseView, self._onCloseView, self)
end

function TacOuterMainView:_btnstartOnClick()
	if self.isClickBtn then
		return
	end

	self.isClickBtn = true

	self._viewAnim:Play("close", 0, 0)
	self._viewAnim:Update(0)
	AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_xianjing_game_start)
	TaskDispatcher.cancelTask(self.enterPve, self)
	TaskDispatcher.runDelay(self.enterPve, self, 1.16)
	TacStatHelper.instance:sendButtonClick("TacOuterMainView", TacEnum.ButtonName.Pve)
end

function TacOuterMainView:enterPve()
	TacStatHelper.instance:initGameStartTime()

	local isFighting = self.fightingData and self.fightingData.sceneId and self.fightingData.sceneId > 0

	if isFighting then
		TeamAutoChessRpc.instance:sendGetTeamAutoChessSceneRequest()
	else
		TacController.instance:openTacOuterBeginView()
	end

	TacOuterModel.instance:setPlayMode(TacEnum.PlayMode.Pve)

	self.isClickBtn = false
end

function TacOuterMainView:_btnTaskOnClick()
	TacController.instance:openTacOuterTaskView()
	TacStatHelper.instance:sendButtonClick("TacOuterMainView", TacEnum.ButtonName.Task)
end

function TacOuterMainView:_btnTalentOnClick()
	if not self.isTalentUnlock then
		GameFacade.showToast(ToastEnum.TacTalentUnlock)

		return
	end

	TacController.instance:openTacOuterTalentEditView()
	TacStatHelper.instance:sendButtonClick("TacOuterMainView", TacEnum.ButtonName.TalentEdit)
end

function TacOuterMainView:_btnAchievementOnClick()
	return
end

function TacOuterMainView:_btnPlayerlevelOnClick()
	TacController.instance:openTacOuterLevelView()
	TacStatHelper.instance:sendButtonClick("TacOuterMainView", TacEnum.ButtonName.Level)
end

function TacOuterMainView:_btnladderOnClick()
	TacStatHelper.instance:sendButtonClick("TacOuterMainView", TacEnum.ButtonName.Pvp)

	local pvpInfo = TacOuterModel.instance:getCurPvpInfo()

	if not pvpInfo.isUnlock then
		local pvpUnlockDiffId = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.PvpUnlockDiff, true)
		local diffConfig = TacOuterConfig.instance:getDifficultyConfig(pvpUnlockDiffId)

		GameFacade.showToast(ToastEnum.TacPvpUnlock, diffConfig.name)

		return
	end

	if self.isClickBtn then
		return
	end

	self.isClickBtn = true

	self._viewAnim:Play("close", 0, 0)
	self._viewAnim:Update(0)
	AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_xianjing_game_start)
	TaskDispatcher.cancelTask(self.enterPvp, self)
	TaskDispatcher.runDelay(self.enterPvp, self, 1.16)
end

function TacOuterMainView:enterPvp()
	self.isClickBtn = false

	TacStatHelper.instance:initGameStartTime()

	local model = TacOuterModel.instance
	local pvpState = model:getPvpState()

	if pvpState == TacEnum.PvpState.None then
		TacController.instance:openTacOuterRecordLoadView()
	else
		if pvpState == TacEnum.PvpState.Match and not model.useRecordSlotId then
			TacController.instance:openTacOuterRecordLoadView()

			return
		end

		TacController.instance:enterPvp({
			isContinue = true,
			slotId = model.useRecordSlotId
		})
	end

	TacOuterModel.instance:setPlayMode(TacEnum.PlayMode.Pvp)
end

function TacOuterMainView:_btnladderGiveUpOnClick()
	GameFacade.showMessageBox(MessageBoxIdDefine.TacGiveUpFightingConfirm, MsgBoxEnum.BoxType.Yes_No, self.giveUpPvp, nil, nil, self)
end

function TacOuterMainView:giveUpPvp()
	local pvpDuelMo = TacOuterModel.instance:getPvpDuelMo()
	local duelId = pvpDuelMo and pvpDuelMo.duelId or 0
	local pvpState = TacOuterModel.instance:getPvpState()

	if pvpState ~= TacEnum.PvpState.None then
		Activity249Rpc.instance:sendGiveUpAct249PvpRequest(self.activityId, duelId, self.sendGetPvpInfoRequest, self)
	end
end

function TacOuterMainView:_btnGiveUpOnClick()
	GameFacade.showMessageBox(MessageBoxIdDefine.TacGiveUpFightingConfirm, MsgBoxEnum.BoxType.Yes_No, self._giveUpFightingRequest, nil, nil, self)
end

function TacOuterMainView:_giveUpFightingRequest()
	TacStatHelper.instance:sendPveSettlement(TacEnum.FightSettleState.Reset)
	TeamAutoChessRpc.instance:sendTeamAutoChessAbandonPveRequest(self.refreshUI, self)
end

function TacOuterMainView:_btnRankOnClick()
	if self.isClickBtn then
		return
	end

	self.isClickBtn = true

	Activity249Rpc.instance:sendGetAct249PvpRankRequest(self.activityId, self.openRankView, self)
	TacStatHelper.instance:sendButtonClick("TacOuterMainView", TacEnum.ButtonName.Rank)
end

function TacOuterMainView:openRankView()
	TacController.instance:openTacOuterRankView()

	self.isClickBtn = false
end

function TacOuterMainView:_editableInitView()
	gohelper.setActive(self._btnAchievement.gameObject, false)

	self._gotaskReddot = gohelper.findChild(self.viewGO, "#btn_Task/go_reddot")
	self._viewAnim = self.viewGO:GetComponent(typeof(UnityEngine.Animator))
	self.talentUnlockDiffId = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.TalentUnlockDiff, true)
end

function TacOuterMainView:onUpdateParam()
	return
end

function TacOuterMainView:onOpen()
	TacOuterModel.instance:setResultLevelUpLeaveGame(false)
	TacOuterModel.instance:setPlayMode(TacEnum.PlayMode.None)

	self.activityId = TacOuterModel.instance:getActivityId()

	local redDotIcon = RedDotController.instance:addRedDot(self._gotaskReddot, RedDotEnum.DotNode.TacTask)

	redDotIcon:setRedDotTranScale(RedDotEnum.Style.Normal, 1.5, 1.5)
	TacController.instance:sendCanGetLevelTaskList()
	self:sendGetPvpInfoRequest()
	self:refreshUI()
end

function TacOuterMainView:sendGetPvpInfoRequest()
	local pvpInfo = TacOuterModel.instance:getCurPvpInfo()

	if pvpInfo.isUnlock then
		Activity249Rpc.instance:sendGetAct249PvpInfoRequest(self.activityId)
	end
end

function TacOuterMainView:refreshUI()
	self.isClickBtn = false

	local pvpInfo = TacOuterModel.instance:getCurPvpInfo()

	gohelper.setActive(self._goRankStr, pvpInfo.rankRate and pvpInfo.rankRate > 0)

	self._txtRankStr.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("tac_rank"), pvpInfo.rankRate and pvpInfo.rankRate / 10 or 0)

	gohelper.setActive(self._goRankNum, pvpInfo.rankRate and pvpInfo.rankRate > 0)
	gohelper.setActive(self._goladderBg, pvpInfo.rankRate and pvpInfo.rankRate > 0)

	self._txtRankNum.text = pvpInfo.maxWins or 0

	TacOuterModel.instance:setTempMaxWins(pvpInfo.maxWins)

	self.fightingData = TacOuterModel.instance:getFightingData()

	local isFighting = self.fightingData and self.fightingData.sceneId and self.fightingData.sceneId > 0

	gohelper.setActive(self._btnGiveUp.gameObject, isFighting)
	gohelper.setActive(self._goRound, isFighting)

	if self.fightingData and self.fightingData.completedNodeCount then
		local curNode = Mathf.Min(self.fightingData.completedNodeCount + 1, self.fightingData.totalNodeCount)

		self._txtcurRound.text = string.format("%d/%d", curNode, self.fightingData.totalNodeCount)
	end

	local levelInfo = TacOuterModel.instance:getLevelInfo()
	local curLevel = levelInfo.level or 1
	local maxExp = TacOuterModel.instance:getCurFullExp(curLevel)
	local curExp = Mathf.Min(TacOuterModel.instance:getCurExp(), maxExp)

	self._txtlevelNum.text = string.format("%d/%d", curExp, maxExp)
	self._imagecirclefg.fillAmount = curExp / maxExp

	UISpriteSetMgr.instance:setTacIconSprite(self._imagelevel, "tac_result_level_" .. curLevel)

	local levelConfig = TacOuterConfig.instance:getPlayLevelConfig(curLevel)

	self._txtlevelName.text = levelConfig.name

	gohelper.setActive(self._golocked, not pvpInfo.isUnlock)

	local pvpState = TacOuterModel.instance:getPvpState()

	gohelper.setActive(self._btnladderGiveUp.gameObject, pvpInfo.isUnlock and pvpState ~= TacEnum.PvpState.None)
	self:tickRefresh()
	self._simagebadgeIcon:LoadImage(ResUrl.getTacSingleBg("tac_player_level" .. curLevel))

	local unlockDiffList = TacOuterModel.instance:getUnlockDiffList()

	self.isTalentUnlock = tabletool.indexOf(unlockDiffList, self.talentUnlockDiffId)

	gohelper.setActive(self._gotalentLock, not self.isTalentUnlock)
end

function TacOuterMainView:tickRefresh()
	self:refreshRemainTime()
	TaskDispatcher.cancelTask(self.refreshRemainTime, self)
	TaskDispatcher.runRepeat(self.refreshRemainTime, self, 1)
end

function TacOuterMainView:refreshRemainTime()
	local remainTime = ActivityHelper.getActivityRemainTimeStr(self.activityId)

	self._txtLeftTime.text = remainTime
end

function TacOuterMainView:_onCloseView(viewName)
	if viewName == ViewName.TacOuterRecordLoadView or viewName == ViewName.TacOuterBeginView then
		self._viewAnim:Play("open", 0, 0)
		self._viewAnim:Update(0)
	end
end

function TacOuterMainView:onClose()
	return
end

function TacOuterMainView:onDestroyView()
	TaskDispatcher.cancelTask(self.enterPvp, self)
	TaskDispatcher.cancelTask(self.enterPve, self)
	TaskDispatcher.cancelTask(self.refreshRemainTime, self)
	self._simagebadgeIcon:UnLoadImage()
end

return TacOuterMainView
