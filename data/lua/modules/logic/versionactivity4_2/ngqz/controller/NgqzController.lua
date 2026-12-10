-- chunkname: @modules/logic/versionactivity4_2/ngqz/controller/NgqzController.lua

module("modules.logic.versionactivity4_2.ngqz.controller.NgqzController", package.seeall)

local NgqzController = class("NgqzController", BaseController)

NgqzController.ResultViewBlockKey = "NgqzResultViewBlock"
NgqzController.CellMoveBlockKey = "NgqzCellMoveBlock"

function NgqzController:onInit()
	self:reInit()
end

function NgqzController:reInit()
	self:lockMoveInput(false)
	TaskDispatcher.cancelTask(self._openResultView, self)
	GameUtil.setActiveUIBlock(NgqzController.ResultViewBlockKey, false, true)
	GameUtil.setActiveUIBlock(NgqzController.CellMoveBlockKey, false, true)
end

function NgqzController:addConstEvents()
	self:addEventCb(DungeonController.instance, DungeonEvent.OnEndDungeonPush, self.onEndDungeonPush, self)
end

function NgqzController:startGame(activityId, gameId)
	NgqzModel.instance:initGame(activityId, gameId)
	ViewMgr.instance:openView(ViewName.NgqzGameView)
	ViewMgr.instance:openView(ViewName.NgqzGameEnterView)

	self.startTime = ServerTime.now()
end

function NgqzController:onMoveInput(direction)
	local gameMo = NgqzModel.instance:getGameMo()

	if gameMo and gameMo.isGameOver then
		return
	end

	if GuideController.instance:isAnyGuideRunning() then
		return
	end

	if NgqzModel.instance:movePlayer(direction) then
		self:checkGameResult()
		self:dispatchEvent(NgqzEvent.OnPlayerMoved, NgqzModel.instance:getGameMo().playerPos, direction)
	end
end

function NgqzController:onActionClick(action)
	local gameMo = NgqzModel.instance:getGameMo()

	if gameMo and gameMo.isGameOver then
		return
	end

	if NgqzModel.instance:executeAction(action) then
		self:checkGameResult()
	end
end

function NgqzController:onDragCell(fromX, fromY, toX, toY)
	local gameMo = NgqzModel.instance:getGameMo()

	if not gameMo or gameMo.isGameOver then
		return
	end

	gameMo:doDragBlock(fromX, fromY, toX, toY)
	self:checkGameResult()
	self:dispatchEvent(NgqzEvent.OnBoardChanged)
end

function NgqzController:checkGameResult()
	local gameMo = NgqzModel.instance:getGameMo()

	if not gameMo or gameMo.isGameOver then
		return
	end

	local state = gameMo:checkTaskState()

	if state == NgqzEnum.TaskState.Completed and NgqzTaskHelper.isPlayerAtExit(gameMo) then
		gameMo.isGameOver = true
		gameMo.isSuccess = true

		self:dispatchEvent(NgqzEvent.OnPlayerReachExit, gameMo.playerPos.x, gameMo.playerPos.y)
		self:reportGameEnd(StatEnum.Result.Success)
		GameUtil.setActiveUIBlock(NgqzController.ResultViewBlockKey, true, false)
		TaskDispatcher.runDelay(self._openResultView, self, NgqzEnum.ExitLeaveDuration)
	elseif state == NgqzEnum.TaskState.Failed then
		gameMo.isGameOver = true
		gameMo.isSuccess = false

		self:reportGameEnd(StatEnum.Result.Fail)
		ViewMgr.instance:openView(ViewName.NgqzResultView)
	end

	self:dispatchEvent(NgqzEvent.RefreshTaskProgress)
end

function NgqzController:_openResultView()
	GameUtil.setActiveUIBlock(NgqzController.ResultViewBlockKey, false, true)
	ViewMgr.instance:openView(ViewName.NgqzResultView)
end

function NgqzController:getActId()
	return VersionActivity4_2Enum.ActivityId.NuoGeQingZhi
end

function NgqzController:lockMoveInput(lock, needBlock)
	self._isLockMove = lock

	GameUtil.setActiveUIBlock(NgqzController.CellMoveBlockKey, lock and needBlock, not lock)
end

function NgqzController:isMoveInputLocked()
	return self._isLockMove
end

function NgqzController:onEndDungeonPush(msg)
	local actId = self:getActId()
	local characterCo = DungeonConfig.instance:getChapterCO(msg.chapterId)

	if characterCo and msg.star > 0 and characterCo.actId == actId then
		self.recordEpisodeId = Activity220Config.instance:get220EpisodeIdByFightEpisodeId(actId, msg.episodeId)
	end
end

function NgqzController:onGameFinish()
	if self._curEpisodeCo then
		self:finishEpisodeLevel(self._curEpisodeCo.episodeId)
	end
end

function NgqzController:enterEpisodeLevelView()
	local actId = self:getActId()

	Activity220Rpc.instance:sendGetAct220InfoRequest(actId, self._openEpisodeLevelViewAfterGetInfo, self)
end

function NgqzController:_openEpisodeLevelViewAfterGetInfo(cmd, resultCode, msg)
	if resultCode ~= 0 then
		return
	end

	local actId = self:getActId()
	local activityMo = ActivityModel.instance:getActMO(actId)

	if activityMo and msg.activityId == actId then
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

function NgqzController:openEpisodeLevelView()
	ViewMgr.instance:openView(ViewName.NgqzLevelView)
end

function NgqzController:clickEpisodeLevel(episodeId)
	local actId = self:getActId()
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
end

function NgqzController:_afterPlayLevelBeforeStory(param)
	local cfg = param and param.episodeCfg

	if not cfg then
		return
	end

	self._curEpisodeCo = cfg

	local episodeId220 = cfg.episodeId

	if cfg.fightEpisodeId ~= 0 then
		local episodeConfig = DungeonConfig.instance:getEpisodeCO(cfg.fightEpisodeId)

		if not episodeConfig then
			logError("副本表_关卡表不存在关卡配置" .. cfg.fightEpisodeId)

			return
		end

		local chapterId = episodeConfig.chapterId
		local battleId = episodeConfig.battleId

		if chapterId and episodeConfig.id and battleId > 0 then
			DungeonFightController.instance:enterFightByBattleId(chapterId, episodeConfig.id, battleId)

			local fightParam = FightModel.instance:getFightParam()

			if fightParam then
				fightParam:setShowSettlement(false)
			end
		end
	elseif cfg.gameId ~= 0 then
		self:startGame(cfg.activityId, cfg.gameId)
	else
		self:finishEpisodeLevel(episodeId220)
	end
end

function NgqzController:finishEpisodeLevel(episodeId)
	if not episodeId then
		return
	end

	local actId = self:getActId()

	Activity220Controller.instance:onGameFinished(actId, episodeId)
end

function NgqzController:checkLastFight()
	if self.recordEpisodeId then
		self:finishEpisodeLevel(self.recordEpisodeId)

		self.recordEpisodeId = nil
	end
end

function NgqzController:reportGameEnd(result)
	local useTime = ServerTime.now() - self.startTime
	local episodeId = self._curEpisodeCo and self._curEpisodeCo.episodeId
	local gameMo = NgqzModel.instance:getGameMo()
	local dragCount = gameMo and gameMo.dragCount or 0

	StatController.instance:track(StatEnum.EventName.NgqzGame, {
		[StatEnum.EventProperties.EpisodeId] = tostring(episodeId),
		[StatEnum.EventProperties.UseTime] = useTime,
		[StatEnum.EventProperties.OperationType] = StatEnum.Result2Cn[result],
		[StatEnum.EventProperties.Used_Times] = dragCount or 0
	})

	self.startTime = ServerTime.now()
end

NgqzController.instance = NgqzController.New()

return NgqzController
