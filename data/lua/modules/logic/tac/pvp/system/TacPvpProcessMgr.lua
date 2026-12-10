-- chunkname: @modules/logic/tac/pvp/system/TacPvpProcessMgr.lua

module("modules.logic.tac.pvp.system.TacPvpProcessMgr", package.seeall)

local TacPvpProcessMgr = class("TacPvpProcessMgr", QComponent)

function TacPvpProcessMgr:onInitData()
	self._matchCallbackId = nil
	self._adjustLineupCallbackId = nil
	self._pvpInfoCallbackId = nil
	self._matchEntryFinishedEvent = "TacPvpProcessMgr.MatchEntryFinished"
	self.isPreparing = false
	self._formationReady = false
	self._settleDuelReplied = false
	self._battleResultClosed = false
	self._matchingActors = {}
	self._boardUnitAttrs = nil
end

function TacPvpProcessMgr:onInitialize()
	self._runner = self:addComponentByObject(QBPRunner.New(QBPEnum.ExecutionFailurePolicy.StopRunner, self._onFlowFailed, self))

	local battleWorld = self.world.battleWorld
	local mapMgr = battleWorld.mapMgr

	self._sceneAnimatorPlayer = SLFramework.AnimatorPlayer.Get(mapMgr.sceneAnimator.gameObject)

	mapMgr:setSceneAnimation("open")
	self:_loadMatchingLineup(TacBattleAssetEnum.CampId.Player, false)
	gohelper.setActive(mapMgr.gridBackgroundGo, false)
end

function TacPvpProcessMgr:onEnable()
	self:addEventCb(self.world.battleWorld, TacBattleEvent.OnBattleEnd_TacBattle, self._onBattleEnd, self)
	self:addEventCb(TacController.instance, TacOuterEvent.OnPvpSettleDuelReply, self._onSettleReply, self)
	self:addEventCb(TacController.instance, TacOuterEvent.GiveUpPvp, TacController.instance.exitGame, TacController.instance)

	local entrySequence = QBPNode_Sequence.New()

	entrySequence:addNode(QBPNode_EventWait.New(GameSceneMgr.instance, SceneEventName.EnterSceneFinish))
	self:_appendPrepareViews(entrySequence)
	entrySequence:addNode(QBPNode_Action.New(self, self._finishSceneLoading))
	self:_runSequence(entrySequence)
end

function TacPvpProcessMgr:onUnregister()
	self:_stopMatchingRun()
	self._sceneAnimatorPlayer:Stop()
	self.world.battleWorld.mapMgr:stopMapTransition()

	if self._matchCallbackId then
		Activity249Rpc.instance:removeCallbackById(self._matchCallbackId)

		self._matchCallbackId = nil
	end

	if self._adjustLineupCallbackId then
		Activity249Rpc.instance:removeCallbackById(self._adjustLineupCallbackId)

		self._adjustLineupCallbackId = nil
	end

	if self._pvpInfoCallbackId then
		Activity249Rpc.instance:removeCallbackById(self._pvpInfoCallbackId)

		self._pvpInfoCallbackId = nil
	end

	self._settleDuelReplied = false
	self._battleResultClosed = false
end

function TacPvpProcessMgr:onRelease()
	self._sceneAnimatorPlayer = nil
	self._matchingActors = nil
	self._boardUnitAttrs = nil
	self._runner = nil

	TacPvpProcessMgr.super.onRelease(self)
end

function TacPvpProcessMgr:canStartBattle()
	local battleWorld = self.world.battleWorld
	local playerCamp = battleWorld:getCamp(TacBattleAssetEnum.CampId.Player)
	local enemyCamp = battleWorld:getCamp(TacBattleAssetEnum.CampId.Enemy)

	return self.isPreparing and self._formationReady and #playerCamp.previewActors > 0 and #enemyCamp.previewActors > 0
end

function TacPvpProcessMgr:startBattle()
	self.isPreparing = false
	self._formationReady = false

	local lineup = self.world.battleWorld:getCamp(TacBattleAssetEnum.CampId.Player).lineup
	local boardUnits = lineup:makeBoardUnits(TacBattleAssetEnum.CampId.Player)

	self._adjustLineupCallbackId = Activity249Rpc.instance:sendAct249PvpAdjustLineupRequest(TacEnum.ActivityId, self.world.pvpHandler.duelMo.duelId, boardUnits, self._onAdjustLineupReply, self)
end

function TacPvpProcessMgr:_runSequence(sequence)
	self._runner:execute({
		QBPNode_Start.New(sequence)
	})
end

function TacPvpProcessMgr:_appendPrepareViews(sequence, openLoadingView)
	local opening = QBPNode_Parallel.New()

	if openLoadingView then
		opening:addNode(QBPNode_WaitOpenView.New(ViewName.TacPvpLoadingView))
	end

	opening:addNode(QBPNode_WaitOpenView.New(ViewName.TacPvpView))
	opening:addNode(QBPNode_WaitOpenView.New(ViewName.TacBattleView))
	sequence:addNode(opening)
end

function TacPvpProcessMgr:_finishSceneLoading()
	local loadingView = ViewMgr.instance:getContainer(ViewName.TacPvpLoadingView).loadingView

	loadingView:playSceneTransition(self._playSceneOpen, self)
end

function TacPvpProcessMgr:_playSceneOpen(duration)
	local battleWorld = self.world.battleWorld
	local mapMgr = battleWorld.mapMgr

	battleWorld.camera:playTransitionCamera()
	gohelper.setActive(mapMgr.gridBackgroundGo, true)
	self._sceneAnimatorPlayer:Play("open", nil, nil)

	duration = math.max(duration, GameUtil.getMotionDuration(mapMgr.sceneAnimator, "sence_open"))

	local sequence = QBPNode_Sequence.New()

	sequence:addNode(QBPNode_WaitDelay.New(duration))
	sequence:addNode(QBPNode_Action.New(self._sceneAnimatorPlayer, self._sceneAnimatorPlayer.Stop))
	sequence:addNode(QBPNode_Action.New(mapMgr, mapMgr.playMapTransition))
	sequence:addNode(QBPNode_Action.New(self, self._startMatch))
	self:_runSequence(sequence)
end

function TacPvpProcessMgr:_startMatch()
	local battleWorld = self.world.battleWorld

	battleWorld:getCamp(TacBattleAssetEnum.CampId.Player):setPreviewVisible(true)

	if #self._matchingActors > 0 then
		battleWorld.audioSystem:playRunAudio()
	end

	local pvpState = TacOuterModel.instance:getPvpState()

	if pvpState == TacEnum.PvpState.HeroGroup or pvpState == TacEnum.PvpState.Fight then
		self:_showMatchResult()
	else
		self._matchCallbackId = Activity249Rpc.instance:sendAct249PvpStartMatchRequest(TacEnum.ActivityId, self.world.pvpHandler.slotId, self._onMatchReply, self)
	end
end

function TacPvpProcessMgr:_onMatchReply(cmd, resultCode)
	self._matchCallbackId = nil

	if resultCode ~= 0 then
		TacController.instance:exitGame()

		return
	end

	self:_showMatchResult()
end

function TacPvpProcessMgr:_showMatchResult()
	local handler = self.world.pvpHandler

	if not handler:updateDuel() then
		TacController.instance:exitGame()

		return
	end

	self:_stopMatchingRun()
	self:_loadMatchingLineup(TacBattleAssetEnum.CampId.Player, true)
	self:_loadMatchingLineup(TacBattleAssetEnum.CampId.Enemy, false)
	self.world.battleWorld.prewarmSystem:startGradual()

	local loadingView = ViewMgr.instance:getContainer(ViewName.TacPvpLoadingView).loadingView

	loadingView:playMatchResult(self._playPlayerVS, self)
end

function TacPvpProcessMgr:_playPlayerVS()
	ViewMgr.instance:closeView(ViewName.TacPvpLoadingView, true)

	local battleView = ViewMgr.instance:getContainer(ViewName.TacBattleView).battleView
	local entry = QBPNode_Parallel.New()

	entry:addNode(QBPNode_EventWait.New(self, self._matchEntryFinishedEvent))
	entry:addNode(QBPNode_Action.New(self, self._playMatchEntry))

	local opening = QBPNode_Parallel.New()

	opening:addNode(battleView:createPlayerVSOpenFlow())
	opening:addNode(entry)

	local sequence = QBPNode_Sequence.New()

	sequence:addNode(opening)
	sequence:addNode(QBPNode_Action.New(self, self._enterDuel))
	self:_runSequence(sequence)
end

function TacPvpProcessMgr:_playMatchEntry()
	local battleWorld = self.world.battleWorld

	battleWorld:getCamp(TacBattleAssetEnum.CampId.Enemy):setPreviewVisible(true)

	local actors = {}

	for _, campId in ipairs(battleWorld.campIds) do
		local camp = battleWorld:getCamp(campId)

		for _, actor in ipairs(camp.previewActors) do
			table.insert(actors, actor)
		end
	end

	self:_stopMatchingRun()
	battleWorld.battleEntry:playEntry(actors, 2, self._onMatchEntryFinish, self)
end

function TacPvpProcessMgr:_onMatchEntryFinish()
	self.world.battleWorld.mapMgr:stopMapTransition()
	self:dispatchEvent(self._matchEntryFinishedEvent)
end

function TacPvpProcessMgr:_loadMatchingLineup(campId, visible)
	local battleWorld = self.world.battleWorld
	local camp = battleWorld:getCamp(campId)
	local mapMgr = battleWorld.mapMgr

	camp:loadLineup(self.world.pvpHandler.lineups[campId], visible)

	for _, chess in ipairs(camp.previewChess) do
		local x, y, z

		if campId == TacBattleAssetEnum.CampId.Player then
			x, y, z = battleWorld.formationBoard:getFormationPosition(chess.gridIds)
		else
			x, y, z = chess.x + mapMgr.referenceWorldWidth, chess.y, chess.z
		end

		local dx, dy, dz = x - chess.x, y - chess.y, z - chess.z

		for _, actor in ipairs(chess.actors) do
			actor.data:setPosition(actor.data.x + dx, actor.data.y + dy, actor.data.z + dz)
			actor:setRunPresentationEnabled(true)
			table.insert(self._matchingActors, actor)
			actor.gameObject:tickPresentation()
			actor.animComponent:nativeUpdateAnimation(0)
		end
	end

	if visible and #camp.previewActors > 0 then
		battleWorld.audioSystem:playRunAudio()
	end
end

function TacPvpProcessMgr:_stopMatchingRun()
	for _, actor in ipairs(self._matchingActors) do
		actor:setRunPresentationEnabled(false)
	end

	tabletool.clear(self._matchingActors)
	self.world.battleWorld.audioSystem:stopRunAudio()
end

function TacPvpProcessMgr:_enterDuel()
	local battleWorld = self.world.battleWorld
	local pvpView = ViewMgr.instance:getContainer(ViewName.TacPvpView)._pvpView

	self.isPreparing = TacOuterModel.instance:getPvpState() ~= TacEnum.PvpState.Fight
	self._formationReady = false

	local sequence = QBPNode_Sequence.New()

	if self.isPreparing then
		battleWorld.camera:restoreCamera(true)
		battleWorld.mapMgr:setPreview(true)
		battleWorld.mapMgr:setSceneAnimation("open_grid_2")

		local opening = QBPNode_Parallel.New()

		opening:addNode(pvpView:createFormationOpenFlow())
		opening:addNode(QBPNode_Animator.New(battleWorld.mapMgr.sceneAnimator.gameObject, "open_grid_2"))
		sequence:addNode(opening)
		sequence:addNode(QBPNode_Action.New(self, self._onFormationOpenFinish))
	else
		battleWorld.camera:playBattleCamera()
		TacController.instance:playBgm(3)
		sequence:addNode(QBPNode_Action.New(pvpView, pvpView.showDuel))
		sequence:addNode(QBPNode_Action.New(self, self._enterBattle))
	end

	self:_runSequence(sequence)
end

function TacPvpProcessMgr:_onFormationOpenFinish()
	self._formationReady = true

	ViewMgr.instance:getContainer(ViewName.TacPvpView)._pvpView:showDuel()
	TacController.instance:dispatchEvent(TacOuterEvent.OnPvpFormationReady)
end

function TacPvpProcessMgr:_onAdjustLineupReply(cmd, resultCode)
	self._adjustLineupCallbackId = nil

	if resultCode ~= 0 then
		return
	end

	self.world.battleWorld.camera:playBattleCamera()
	self._sceneAnimatorPlayer:Play("close_grid_2", self._enterBattle, self)
end

function TacPvpProcessMgr:_enterBattle()
	local formation = self.world.formation

	self._boardUnitAttrs = {}

	for _, chess in ipairs(formation.deployedChess) do
		table.insert(self._boardUnitAttrs, formation:makeBoardUnitAttr(chess.gridIds[1], chess.actors[1]))
	end

	self.world.battleWorld:startBattle({}, self._onBattleResultClose, self)
end

function TacPvpProcessMgr:_onBattleEnd(result)
	if not self._boardUnitAttrs then
		return
	end

	local fightResult = result.winnerCampId == TacBattleAssetEnum.CampId.Player and TacEnum.FightResult.Win or TacEnum.FightResult.Lose

	if fightResult == TacEnum.FightResult.Lose then
		local handler = self.world.pvpHandler

		handler.hp = math.max(0, handler.hp - TacOuterConfig.instance:getConstValue(TacEnum.ConstId.PvpLoseHp, true))
	end

	self._settleDuelReplied = false
	self._battleResultClosed = false

	Activity249Rpc.instance:sendAct249PvpSettleDuelRequest(TacEnum.ActivityId, self.world.pvpHandler.duelMo.duelId, fightResult, self._boardUnitAttrs)

	self._boardUnitAttrs = nil
end

function TacPvpProcessMgr:_onSettleReply(resultCode)
	if resultCode ~= 0 then
		TacController.instance:exitGame()

		return
	end

	self._settleDuelReplied = true

	self:_tryRequestPvpInfo()
end

function TacPvpProcessMgr:_onBattleResultClose()
	self._battleResultClosed = true

	self:_tryRequestPvpInfo()
end

function TacPvpProcessMgr:_tryRequestPvpInfo()
	if not self._settleDuelReplied or not self._battleResultClosed then
		return
	end

	self._settleDuelReplied = false
	self._battleResultClosed = false
	self._pvpInfoCallbackId = Activity249Rpc.instance:sendGetAct249PvpInfoRequest(TacEnum.ActivityId, self._onPvpInfoReply, self)
end

function TacPvpProcessMgr:_onPvpInfoReply(cmd, resultCode)
	self._pvpInfoCallbackId = nil

	if resultCode ~= 0 then
		TacController.instance:exitGame()

		return
	end

	local model = TacOuterModel.instance
	local handler = self.world.pvpHandler

	if model:getPvpDuelMo() then
		handler:updateDuel()
	end

	local levelInfo = model:getLevelInfo()
	local fightResultParam = model:getFightResultParam()
	local continueMatch = handler.hp > 0 and model.pvpState == TacEnum.PvpState.Match

	ViewMgr.instance:closeView(ViewName.TacBattleView)
	ViewMgr.instance:closeView(ViewName.TacPvpView)

	local sequence = QBPNode_Sequence.New()

	sequence:addNode(QBPNode_OpenViewWaitClose.New(ViewName.TacOuterPvpResultView, {
		canContinue = continueMatch
	}))

	if levelInfo.level > fightResultParam.lastLevel then
		sequence:addNode(QBPNode_OpenViewWaitClose.New(ViewName.TacOuterLevelUpgradeView, {
			level = levelInfo.level
		}))
	end

	if continueMatch then
		sequence:addNode(QBPNode_Action.New(self, self._continueMatch))
	else
		sequence:addNode(QBPNode_Action.New(TacController.instance, TacController.instance.exitGame))
	end

	self:_runSequence(sequence)
end

function TacPvpProcessMgr:_continueMatch()
	TacController.instance:playBgm(1)

	self.isPreparing = false
	self._formationReady = false

	local battleWorld = self.world.battleWorld

	self.world.pvpHandler.lineups[TacBattleAssetEnum.CampId.Player] = battleWorld:getCamp(TacBattleAssetEnum.CampId.Player).lineup

	battleWorld:clearBattle()
	battleWorld:getCamp(TacBattleAssetEnum.CampId.Enemy):clear()
	battleWorld.camera:playTransitionCamera()
	battleWorld.mapMgr:playMapTransition()
	self:_loadMatchingLineup(TacBattleAssetEnum.CampId.Player, true)

	local sequence = QBPNode_Sequence.New()

	self:_appendPrepareViews(sequence, true)
	sequence:addNode(QBPNode_Action.New(self, self._startMatch))
	self:_runSequence(sequence)
end

function TacPvpProcessMgr:_onFlowFailed()
	logError("[TAC PVP] 玩法流程异常，退出当前对局")
	TacController.instance:exitGame()
end

return TacPvpProcessMgr
