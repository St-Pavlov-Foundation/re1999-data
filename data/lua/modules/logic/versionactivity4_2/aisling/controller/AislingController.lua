-- chunkname: @modules/logic/versionactivity4_2/aisling/controller/AislingController.lua

module("modules.logic.versionactivity4_2.aisling.controller.AislingController", package.seeall)

local AislingController = class("AislingController", BaseController)

function AislingController:onInit()
	return
end

function AislingController:onInitFinish()
	return
end

function AislingController:addConstEvents()
	self:addEventCb(DungeonController.instance, DungeonEvent.OnEndDungeonPush, self.onEndDungeonPush, self)
end

function AislingController:onEndDungeonPush(msg)
	if self._curEpisodeCo and msg.episodeId == self._curEpisodeCo.fightEpisodeId then
		self:finishEpisodeLevel(self._curEpisodeCo.episodeId)
	end
end

function AislingController:reInit()
	self._curEpisodeCo = nil
	self._pausedBeforeModal = nil
	self._statStartTime = nil
	self._statSent = nil

	self:closeBlackCurtain()

	self._gameViewPrepared = false
	self._startViewPrepared = false

	self:removeEventCb(ViewMgr.instance, ViewEvent.OnOpenViewFinish, self._onOpenViewFinish, self)

	self._settleWaitingStory = nil
end

function AislingController:getAct220AislingInfo(cb, cbObj)
	local actId = AislingModel.instance:getActId()

	Activity220Rpc.instance:sendGetAct220InfoRequest(actId, cb, cbObj)
end

function AislingController:enterEpisodeLevelView()
	self:getAct220AislingInfo(self._openEpisodeLevelViewAfterGetInfo, self)
end

function AislingController:_openEpisodeLevelViewAfterGetInfo(cmd, resultCode, msg)
	if resultCode ~= 0 then
		return
	end

	local curActId = AislingModel.instance:getActId()
	local activityMo = ActivityModel.instance:getActMO(curActId)

	if activityMo and msg.activityId == curActId then
		local storyId = activityMo.config and activityMo.config.storyId

		if storyId and storyId > 0 and not StoryModel.instance:isStoryFinished(storyId) then
			local storyParam = {}

			storyParam.mark = true

			StoryController.instance:playStory(storyId, storyParam, self.openEpisodeLevelView, self)
		else
			self:openEpisodeLevelView()
		end
	end
end

function AislingController:openEpisodeLevelView()
	ViewMgr.instance:openView(ViewName.AislingLevelView)
end

function AislingController:openTaskView()
	local actId = AislingModel.instance:getActId()

	ViewMgr.instance:openView(ViewName.AislingTaskView, {
		actId = actId
	})
end

function AislingController:clickEpisodeLevel(episodeId, index)
	local actId = AislingModel.instance:getActId()
	local act220MO = Activity220Model.instance:getById(actId)
	local episodeMO = act220MO and act220MO:getEpisodeInfo(episodeId)

	if not episodeMO then
		GameFacade.showToast(ToastEnum.DungeonIsLockNormal)

		return
	end

	local episodeCfg = episodeMO.config
	local storyBefore = episodeCfg.storyBefore
	local param = {
		episodeCfg = episodeCfg
	}

	if storyBefore and storyBefore > 0 then
		local storyParam = {}

		storyParam.mark = true

		StoryController.instance:playStory(storyBefore, storyParam, self._afterPlayLevelBeforeStory, self, param)
	else
		self:_afterPlayLevelBeforeStory(param)
	end

	RoleActivityController.instance:dispatchEvent(RoleActivityEvent.StoryItemClick, index)
end

function AislingController:_afterPlayLevelBeforeStory(param)
	local cfg = param and param.episodeCfg

	if not cfg then
		return
	end

	local episodeId220 = cfg.episodeId

	if cfg.fightEpisodeId ~= 0 then
		self._curEpisodeCo = cfg

		local episodeConfig = DungeonConfig.instance:getEpisodeCO(cfg.fightEpisodeId)

		if not episodeConfig then
			logError("副本表_关卡表不存在关卡配置" .. cfg.fightEpisodeId)

			return
		end

		local chapterId = episodeConfig.chapterId
		local battleId = episodeConfig.battleId

		if chapterId and episodeConfig.id and battleId > 0 then
			DungeonFightController.instance:enterFightByBattleId(chapterId, episodeConfig.id, battleId)
		end
	elseif cfg.gameId ~= 0 then
		self:startGame(episodeId220)
	else
		self:finishEpisodeLevel(episodeId220)
	end
end

function AislingController:startGame(episodeId)
	if not AislingModel.instance:initGame(episodeId) then
		logError(string.format("[AislingController] 玩法初始化失败, episodeId:%s", tostring(episodeId)))

		return
	end

	self:openBlackCurtain()
	ViewMgr.instance:openView(ViewName.AislingGameView, {
		episodeId = episodeId
	})
	self:dispatchEvent(AislingEvent.OnGameStarted, episodeId)
	self:_resetStatSegment()
end

function AislingController:openBlackCurtain()
	self._blackCurtainOpened = true
	self._gameViewPrepared = false
	self._startViewPrepared = false

	ViewMgr.instance:openView(ViewName.AislingBlackView)
	TaskDispatcher.runDelay(self.closeBlackCurtain, self, AislingEnum.BlackCurtainTimeout)
end

function AislingController:onGameViewPrepared()
	self._gameViewPrepared = true

	self:_tryCloseBlackCurtain()
end

function AislingController:onStartViewPrepared()
	self._startViewPrepared = true

	self:_tryCloseBlackCurtain()
end

function AislingController:_tryCloseBlackCurtain()
	if not self._blackCurtainOpened or not self._gameViewPrepared then
		return
	end

	if not self._startViewPrepared and not ViewMgr.instance:isOpenFinish(ViewName.AislingStartView) then
		return
	end

	self:closeBlackCurtain()
end

function AislingController:closeBlackCurtain()
	TaskDispatcher.cancelTask(self.closeBlackCurtain, self)

	if not self._blackCurtainOpened then
		return
	end

	self._blackCurtainOpened = false

	ViewMgr.instance:closeView(ViewName.AislingBlackView)
	GuideController.instance:dispatchEvent(GuideEvent.TriggerActive, GuideEnum.EventTrigger.AislingGuideStart)
end

function AislingController:onDirectionInput(direction)
	if not AislingModel.instance:getGameMo() then
		return
	end

	AislingModel.instance:setPlayerDirection(direction)
end

function AislingController:startPlay()
	if not AislingModel.instance:getGameMo() then
		return
	end

	AislingModel.instance:startPlay()
end

function AislingController:resetGame()
	self:sendGameStat(StatEnum.AislingGameResult.Reset)

	if not AislingModel.instance:resetGame() then
		return false
	end

	self:_resetStatSegment()
	self:dispatchEvent(AislingEvent.OnGameReset)

	return true
end

function AislingController:tryResetGame()
	self:_showProgressConfirm(AislingEnum.ResetConfirmMsgId, self._onResetConfirmed)
end

function AislingController:tryExitGame()
	self:_showProgressConfirm(AislingEnum.ExitConfirmMsgId, self._onExitConfirmed)
end

function AislingController:tryRestartGame()
	self:_showProgressConfirm(AislingEnum.RestartConfirmMsgId, self._onRestartConfirmed)
end

function AislingController:_showProgressConfirm(msgId, confirmCallback)
	local gameMo = AislingModel.instance:getGameMo()

	if not gameMo then
		return
	end

	self._pausedBeforeModal = gameMo:isPaused()

	self:setGamePaused(true)
	GameFacade.showMessageBox(msgId, MsgBoxEnum.BoxType.Yes_No, confirmCallback, self._onProgressConfirmCanceled, nil, self, self)
end

function AislingController:_onResetConfirmed()
	if not self:resetGame() then
		self:setGamePaused(false)
	end
end

function AislingController:_onExitConfirmed()
	self:exitGame()
end

function AislingController:_onRestartConfirmed()
	self:restartGame()
end

function AislingController:_onProgressConfirmCanceled()
	self:setGamePaused(self._pausedBeforeModal)
end

function AislingController:setGamePaused(paused)
	local gameMo = AislingModel.instance:getGameMo()

	if gameMo then
		gameMo:setPaused(paused)
	end
end

function AislingController:openExitTipView()
	ViewMgr.instance:openView(ViewName.AislingExitTipView)
end

function AislingController:exitGame()
	self:sendGameStat(StatEnum.AislingGameResult.Exit)
	ViewMgr.instance:closeView(ViewName.AislingGameView)
	ViewMgr.instance:closeView(ViewName.AislingExitTipView)
	ViewMgr.instance:closeView(ViewName.AislingStartView)
end

function AislingController:restartGame()
	ViewMgr.instance:closeView(ViewName.AislingExitTipView)
	ViewMgr.instance:closeView(ViewName.AislingResultView)
	self:resetGame()
end

function AislingController:backToMainScene()
	ViewMgr.instance:closeAllViews({
		ViewName.MainView
	})
	MainController.instance:enterMainScene()
end

function AislingController:onGameWin()
	local gameMo = AislingModel.instance:getGameMo()

	if not gameMo then
		return
	end

	self:sendGameStat(StatEnum.AislingGameResult.Success)
	self:dispatchEvent(AislingEvent.OnGameWin, gameMo:getEpisodeId())
	self:openResultView(true)
end

function AislingController:onGameFailed()
	self:sendGameStat(StatEnum.AislingGameResult.Fail)
	self:dispatchEvent(AislingEvent.OnGameFailed)
	self:openResultView(false)
end

function AislingController:openResultView(isWin)
	local gameMo = AislingModel.instance:getGameMo()

	if not gameMo then
		logError("[AislingController] 打开结算界面失败, 本局模型不存在")

		return
	end

	local levelCo = gameMo:getLevelCo()

	ViewMgr.instance:openView(ViewName.AislingResultView, {
		isWin = isWin,
		episodeId = gameMo:getEpisodeId(),
		score = gameMo:getScore(),
		exitScore = levelCo and levelCo.exitScore or 0
	})
end

function AislingController:quitGame()
	ViewMgr.instance:closeView(ViewName.AislingResultView)
	ViewMgr.instance:closeView(ViewName.AislingGameView)
end

function AislingController:_resetStatSegment()
	self._statStartTime = ServerTime.now()
	self._statSent = false
end

function AislingController:sendGameStat(operationType)
	local gameMo = AislingModel.instance:getGameMo()
	local episodeId = gameMo and gameMo:getEpisodeId()

	if not episodeId then
		return
	end

	if self._statSent then
		return
	end

	self._statSent = true

	local nowTime = ServerTime.now()
	local useTime = math.max(0, nowTime - (self._statStartTime or nowTime))

	StatController.instance:track(StatEnum.EventName.AislingGame, {
		[StatEnum.EventProperties.AislingGameEpisode] = tostring(episodeId),
		[StatEnum.EventProperties.AislingGameOperationType] = operationType,
		[StatEnum.EventProperties.AislingGameUseTime] = useTime,
		[StatEnum.EventProperties.AislingGameAmount] = gameMo:getBeanCount()
	})
end

function AislingController:finishEpisodeLevel(episodeId)
	if not episodeId then
		return
	end

	local actId = AislingModel.instance:getActId()

	if ViewMgr.instance:isOpen(ViewName.AislingGameView) and self:hasClearStory(episodeId) then
		self:_waitStoryViewOpen()
		Activity220Controller.instance:onGameFinished(actId, episodeId)

		return
	end

	ViewMgr.instance:closeView(ViewName.AislingGameView)
	Activity220Controller.instance:onGameFinished(actId, episodeId)
end

function AislingController:hasClearStory(episodeId)
	if not episodeId then
		return false
	end

	local episodeCfg = Activity220Config.instance:getEpisodeConfig(AislingModel.instance:getActId(), episodeId)
	local storyClear = episodeCfg and episodeCfg.storyClear

	return storyClear ~= nil and storyClear ~= 0
end

function AislingController:_waitStoryViewOpen()
	if self._settleWaitingStory then
		return
	end

	self._settleWaitingStory = true

	GameSceneMgr.instance:dispatchEvent(SceneEventName.SetLoadingTypeOnce, GameLoadingState.LoadingBlackView2)
	GameSceneMgr.instance:dispatchEvent(SceneEventName.OpenLoading, SceneType.Main)
	GameSceneMgr.instance:dispatchEvent(SceneEventName.WaitViewOpenCloseLoading, ViewName.StoryFrontView)
	self:addEventCb(ViewMgr.instance, ViewEvent.OnOpenViewFinish, self._onOpenViewFinish, self)
end

function AislingController:_onOpenViewFinish(viewName)
	if not self._settleWaitingStory or viewName ~= ViewName.StoryFrontView then
		return
	end

	self._settleWaitingStory = nil

	self:removeEventCb(ViewMgr.instance, ViewEvent.OnOpenViewFinish, self._onOpenViewFinish, self)
	ViewMgr.instance:closeView(ViewName.AislingResultView)
	ViewMgr.instance:closeView(ViewName.AislingGameView)
	GameSceneMgr.instance:dispatchEvent(SceneEventName.CloseLoading, SceneType.Main)
end

AislingController.instance = AislingController.New()

return AislingController
