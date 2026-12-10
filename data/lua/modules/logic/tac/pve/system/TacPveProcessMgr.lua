-- chunkname: @modules/logic/tac/pve/system/TacPveProcessMgr.lua

module("modules.logic.tac.pve.system.TacPveProcessMgr", package.seeall)

local TacPveProcessMgr = class("TacPveProcessMgr", QComponent)

function TacPveProcessMgr:onInitialize()
	TacPveProcessMgr.super.onInitialize(self)

	local mapMgr = self.world.battleWorld.mapMgr

	mapMgr:setSceneAnimation(self.world.pveHandler.isContinue and "grid_1" or "open")
	gohelper.setActive(mapMgr.gridBackgroundGo, self.world.pveHandler.isContinue)

	self._sceneAnimatorPlayer = SLFramework.AnimatorPlayer.Get(mapMgr.sceneAnimator.gameObject)
	self._runner = self:addComponentByObject(QBPRunner.New(QBPEnum.ExecutionFailurePolicy.StopRunner, self._onFlowFailed, self))
	self._entryNode = nil
	self._nextRoundBranch = nil
	self._routeActors = {}
	self.currentRound = self.world.pveHandler.curLevel or 1
	self.totalRound = #TacPveConfig.instance:getRouteNodes(self.world.pveHandler.difficultyId)
	self.isInBattle = false
	self._isSceneEntered = false
	self._isInitialRound = true
	self._beginBattleCallbackId = nil
	self._startBattleBlockKey = "TacPveStartBattle"
	self._startBattleBlockTimeout = 5
	self._routeViewClosedEvent = "TacPveProcessMgr.RouteViewClosed"
	self._battleResultClosedEvent = "TacPveProcessMgr.BattleResultClosed"
	self._levelUpgradeParam = {}
	self._levelBeforeResult = nil
	self._hasShownFormation = false
end

function TacPveProcessMgr:onEnable()
	self:addEventCb(TacController.instance, TacOuterEvent.OnPveAbandonReply, TacController.instance.exitGame, TacController.instance)
	self:addEventCb(self.world.battleWorld, TacBattleEvent.OnBattleEnd_TacBattle, self._onBattleEnd, self)
	self:addEventCb(self.world, TacPveEvent.OnFormationChange_TacPve, self._onFormationChange, self)
	self:addEventCb(self.world, TacPveEvent.OnRecruitChange_TacPve, self._onRecruitChange, self)
	self:addEventCb(ViewMgr.instance, ViewEvent.OnCloseViewFinish, self._onCloseViewFinish, self)
	self:_buildFlow()
	self._runner:execute({
		QBPNode_Start.New(self._entryNode)
	})
end

function TacPveProcessMgr:onUnregister()
	self:_stopPendingTransition()
end

function TacPveProcessMgr:onRelease()
	self._sceneAnimatorPlayer = nil
	self._routeActors = nil
	self._entryNode = nil
	self._nextRoundBranch = nil
	self._runner = nil

	TacPveProcessMgr.super.onRelease(self)
end

function TacPveProcessMgr:canStartBattle()
	if self.isInBattle or self._beginBattleCallbackId then
		return false
	end

	return self.world.battleWorld:getCamp(TacBattleAssetEnum.CampId.Enemy).lineup ~= nil
end

function TacPveProcessMgr:startBattle()
	UIBlockHelper.instance:startBlock(self._startBattleBlockKey, self._startBattleBlockTimeout, ViewName.TacPveView)

	self._beginBattleCallbackId = self.world.rpc:beginBattle(self._onBeginBattleReply, self)
end

function TacPveProcessMgr:canSkipToNode(targetRound)
	if not self._isSceneEntered or not targetRound or targetRound < 1 or targetRound % 1 ~= 0 then
		return false
	end

	if self.isInBattle or self._beginBattleCallbackId then
		return false
	end

	if not self.world.pveHandler.isGM and targetRound <= self.currentRound then
		return false
	end

	if self.world.encounter:isSelectionPending() or self.world.rpc:isSavingBattleEventReward() then
		return false
	end

	return true
end

function TacPveProcessMgr:skipToNode(targetRound)
	self:_resetActiveRound()

	self._isInitialRound = false

	self:_updateNodeResultsForSkip(targetRound)

	if not self.world.pveHandler.isGM and targetRound > self.totalRound then
		TacOuterModel.instance:cleanSettlementMo()
	end

	self.currentRound = targetRound

	self._runner:execute({
		QBPNode_Start.New(self._nextRoundBranch)
	})

	if targetRound > self.totalRound then
		GameFacade.showToastString("已跳过剩余节点")
	else
		GameFacade.showToastString("已执行跳转，目标节点 " .. targetRound)
	end
end

function TacPveProcessMgr:_buildFlow()
	local advanceRoundNode = QBPNode_Action.New(self, self._advanceRound)
	local battleBranch = self:_createBattleBranch(advanceRoundNode)
	local resultBranch = self:_createResultBranch()
	local encounterWaitNode = QBPNode_EventWait.New(self.world, TacPveEvent.OnEncounterSelectFinish_TacPve)
	local roundTypeBranch = QBPNode_Bool.New({
		encounterWaitNode
	}, {
		battleBranch
	}, self, self._isEncounterRound)
	local roundBranch = self:_createRoundBranch(roundTypeBranch)
	local skipRoundBranch = QBPNode_Bool.New({
		advanceRoundNode
	}, {
		roundBranch
	}, self, self._shouldSkipRound)
	local nextRoundBranch = QBPNode_Bool.New({
		skipRoundBranch
	}, {
		resultBranch
	}, self, self._hasNextRound)
	local sceneLoadedNode = QBPNode_EventWait.New(GameSceneMgr.instance, SceneEventName.EnterSceneFinish)
	local sceneEnteredNode = QBPNode_Action.New(self, self._onEnterSceneFinish)

	sceneLoadedNode:next(sceneEnteredNode)
	sceneEnteredNode:next(skipRoundBranch)
	encounterWaitNode:next(advanceRoundNode)
	advanceRoundNode:next(nextRoundBranch)

	self._entryNode = sceneLoadedNode
	self._nextRoundBranch = nextRoundBranch
end

function TacPveProcessMgr:_createRoundBranch(nextNode)
	local prepareRoundNode = QBPNode_Action.New(self, self._prepareRound)
	local encounterSequence = self:_createEncounterRouteSequence()
	local continueBattleSequence = self:_createContinueBattleRouteSequence()
	local continuePrepareSequence = self:_createRouteTransitionSequence()
	local entrySequence = self:_createRouteTransitionSequence("open")
	local roundSequence = self:_createRouteTransitionSequence("open_grid_1")
	local entryBranch = QBPNode_Bool.New({
		entrySequence
	}, {
		roundSequence
	}, self, self._isEntryRound)
	local continueEntryBranch = QBPNode_Bool.New({
		continuePrepareSequence
	}, {
		entryBranch
	}, self, self._isContinueEntry)
	local continueBattleBranch = QBPNode_Bool.New({
		continueBattleSequence
	}, {
		continueEntryBranch
	}, self, self._isContinueBattle)
	local encounterBranch = QBPNode_Bool.New({
		encounterSequence
	}, {
		continueBattleBranch
	}, self, self._isEncounterRound)

	prepareRoundNode:next(encounterBranch)
	encounterSequence:next(nextNode)
	continueBattleSequence:next(nextNode)
	continuePrepareSequence:next(nextNode)
	entrySequence:next(nextNode)
	roundSequence:next(nextNode)

	return prepareRoundNode
end

function TacPveProcessMgr:_createRouteTransitionSequence(animName)
	local sceneSequence = QBPNode_Sequence.New()

	sceneSequence:addNode(QBPNode_EventWait.New(self.world, TacPveEvent.OnRouteCloseStart_TacPve))
	sceneSequence:addNode(QBPNode_Action.New(self, self._finishRouteTransition))

	if animName then
		local animator = self.world.battleWorld.mapMgr.sceneAnimator
		local duration = GameUtil.getMotionDuration(animator, "sence_" .. animName)

		sceneSequence:addNode(QBPNode_Action.New(self, self._playSceneAnimation, QBPEnum.ActionMode.Direct, animName))
		sceneSequence:addNode(QBPNode_WaitDelay.New(duration))
		sceneSequence:addNode(QBPNode_Action.New(self._sceneAnimatorPlayer, self._sceneAnimatorPlayer.Stop))
	end

	sceneSequence:addNode(QBPNode_Action.New(self, self._showRound))

	local loading = QBPNode_Parallel.New()

	loading:addNode(sceneSequence)
	loading:addNode(QBPNode_EventWait.New(self, self._routeViewClosedEvent))
	loading:addNode(QBPNode_Action.New(self, self._playRouteTransition))

	local sequence = QBPNode_Sequence.New()

	sequence:addNode(QBPNode_EventSend.New(self.world, TacPveEvent.OnShowRoute_TacPve))
	sequence:addNode(QBPNode_WaitOpenView.New(ViewName.TacPveRouteView))
	sequence:addNode(loading)

	return sequence
end

function TacPveProcessMgr:_createContinueBattleRouteSequence()
	local loading = QBPNode_Parallel.New()

	loading:addNode(QBPNode_EventWait.New(self, self._routeViewClosedEvent))
	loading:addNode(QBPNode_Action.New(self, self._playRouteTransition))

	local sequence = QBPNode_Sequence.New()

	sequence:addNode(QBPNode_EventSend.New(self.world, TacPveEvent.OnShowRoute_TacPve))
	sequence:addNode(QBPNode_WaitOpenView.New(ViewName.TacPveRouteView))
	sequence:addNode(loading)

	return sequence
end

function TacPveProcessMgr:_createEncounterRouteSequence()
	local encounterSequence = QBPNode_Sequence.New()

	encounterSequence:addNode(QBPNode_EventWait.New(self.world, TacPveEvent.OnRouteCloseStart_TacPve))
	encounterSequence:addNode(QBPNode_WaitOpenView.New(ViewName.TacPveEncounterSelectView))
	encounterSequence:addNode(QBPNode_Action.New(self, self._finishEncounterRoute))

	local loading = QBPNode_Parallel.New()

	loading:addNode(encounterSequence)
	loading:addNode(QBPNode_Action.New(self, self._playEncounterRoute))

	local sequence = QBPNode_Sequence.New()

	sequence:addNode(QBPNode_EventSend.New(self.world, TacPveEvent.OnShowRoute_TacPve))
	sequence:addNode(QBPNode_WaitOpenView.New(ViewName.TacPveRouteView))
	sequence:addNode(loading)

	return sequence
end

function TacPveProcessMgr:_createBattleBranch(nextNode)
	local battleWorld = self.world.battleWorld
	local waitBattleStartNode = QBPNode_EventWait.New(self.world, TacPveEvent.OnFormationBattleStart_TacPve)
	local waitBattleFinish = QBPNode_Parallel.New()

	waitBattleFinish:addNode(QBPNode_EventWait.New(TacController.instance, TacOuterEvent.OnPveFinishBattleReply))
	waitBattleFinish:addNode(QBPNode_EventWait.New(self, self._battleResultClosedEvent))

	local clearBattleSequence = QBPNode_Sequence.New()

	clearBattleSequence:addNode(QBPNode_Action.New(ViewMgr.instance, ViewMgr.instance.closeView, QBPEnum.ActionMode.Direct, ViewName.TacBattleView))
	clearBattleSequence:addNode(QBPNode_Action.New(battleWorld, battleWorld.clearBattle))
	clearBattleSequence:addNode(QBPNode_EventSend.New(self.world, TacPveEvent.OnRoundBattleEnd_TacPve))

	local battleReplyBranch = QBPNode_Bool.New({
		nextNode
	}, {
		clearBattleSequence
	}, self, self._isLastRound)
	local continueBattleParallel = QBPNode_Parallel.New()

	continueBattleParallel:addNode(QBPNode_EventWait.New(TacController.instance, TacOuterEvent.OnPveFinishBattleReply))
	continueBattleParallel:addNode(QBPNode_EventWait.New(self, self._battleResultClosedEvent))
	continueBattleParallel:addNode(QBPNode_Action.New(self, self._startBattle))
	continueBattleParallel:next(battleReplyBranch)
	waitBattleStartNode:next(waitBattleFinish)
	waitBattleFinish:next(battleReplyBranch)
	clearBattleSequence:next(nextNode)

	return QBPNode_Bool.New({
		continueBattleParallel
	}, {
		waitBattleStartNode
	}, self, self._isContinueBattle)
end

function TacPveProcessMgr:_createResultBranch()
	local prepareResultNode = QBPNode_Action.New(self, self._prepareResult)
	local resultViewNode = QBPNode_OpenViewWaitClose.New(ViewName.TacOuterPveResultView)
	local levelUpgradeNode = QBPNode_OpenViewWaitClose.New(ViewName.TacOuterLevelUpgradeView, self._levelUpgradeParam)
	local exitNode = QBPNode_Action.New(TacController.instance, TacController.instance.exitGame)
	local levelUpgradeBranch = QBPNode_Bool.New({
		levelUpgradeNode
	}, {
		exitNode
	}, self, self._isLevelUp)

	prepareResultNode:next(resultViewNode)
	resultViewNode:next(levelUpgradeBranch)
	levelUpgradeNode:next(exitNode)

	return QBPNode_Bool.New({
		exitNode
	}, {
		prepareResultNode
	}, self, self._shouldSkipResultView)
end

function TacPveProcessMgr:_isEntryRound()
	return self._isInitialRound
end

function TacPveProcessMgr:_isLastRound()
	return self.currentRound == self.totalRound
end

function TacPveProcessMgr:_hasNextRound()
	return self.world.playerMgr.hp > 0 and self.currentRound <= self.totalRound
end

function TacPveProcessMgr:_hasNextRoundAfterBattle()
	return self.world.playerMgr.hp > 0 and self.currentRound < self.totalRound
end

function TacPveProcessMgr:_isEncounterRound()
	local nodeConfig = TacPveConfig.instance:getRouteNodeConfig(self.world.pveHandler.difficultyId, self.currentRound)

	return nodeConfig.levelType == TacEnum.LevelType.Encounter
end

function TacPveProcessMgr:_isContinueEntry()
	return self._isInitialRound and self.world.pveHandler.isContinue
end

function TacPveProcessMgr:_isContinueRound()
	local pveHandler = self.world.pveHandler

	return self:_isContinueEntry() and (pveHandler.state == TacEnum.PveState.Preparing or pveHandler.state == TacEnum.PveState.Fighting or pveHandler.state == TacEnum.PveState.EventPending)
end

function TacPveProcessMgr:_isContinueBattle()
	local pveHandler = self.world.pveHandler

	return self:_isContinueEntry() and pveHandler.state == TacEnum.PveState.Fighting
end

function TacPveProcessMgr:_shouldSkipRound()
	return self:_isAutoSkipRound(self.currentRound)
end

function TacPveProcessMgr:_isAutoSkipRound(round)
	local pveHandler = self.world.pveHandler
	local nodeConfig = TacPveConfig.instance:getRouteNodeConfig(pveHandler.difficultyId, round)

	return nodeConfig.levelType == TacEnum.LevelType.AsyncPvp and not pveHandler:hasOpponentLineup(nodeConfig.node)
end

function TacPveProcessMgr:_shouldSkipResultView()
	return self.world.pveHandler.isGM or not TacOuterModel.instance:getSettlementMo()
end

function TacPveProcessMgr:_isLevelUp()
	return self._levelUpgradeParam.level > self._levelBeforeResult
end

function TacPveProcessMgr:_onEnterSceneFinish()
	self._isSceneEntered = true
end

function TacPveProcessMgr:_onCloseViewFinish(viewName)
	if viewName == ViewName.TacPveRouteView then
		self:dispatchEvent(self._routeViewClosedEvent)
	end
end

function TacPveProcessMgr:_shouldSettleRoundStart()
	if not self:_isContinueRound() then
		return true
	end

	return self.world.pveHandler.state ~= TacEnum.PveState.Fighting and self.world.extInfo.settledRound < self.currentRound
end

function TacPveProcessMgr:_prepareRound()
	if self:_shouldSettleRoundStart() then
		self.world.behaviorMgr:dispatchEvent(TacPveTriggerEnum.Event.OnRoundStart)
		self.world.extInfo:setSettledRound(self.currentRound)
		self.world.rpc:savePrepare(TacEnum.PrepareOperationType.RoundStart, true)
	end

	local pveHandler = self.world.pveHandler
	local nodeConfig = TacPveConfig.instance:getRouteNodeConfig(pveHandler.difficultyId, self.currentRound)
	local enemyCamp = self.world.battleWorld:getCamp(TacBattleAssetEnum.CampId.Enemy)

	if nodeConfig.levelType == TacEnum.LevelType.AsyncPvp then
		enemyCamp:loadLineup(pveHandler:makeOpponentLineup(nodeConfig.node), false)
		self:_prewarmFormation()
	elseif nodeConfig.levelType == TacEnum.LevelType.Encounter then
		self.world.battleWorld.prewarmSystem:stop()
		enemyCamp:clear()
		self:_prepareEncounter(nodeConfig)
	elseif nodeConfig.levelType == TacEnum.LevelType.Battle or nodeConfig.levelType == TacEnum.LevelType.Boss then
		self:_prepareBattleRound(nodeConfig)
		self:_prewarmFormation()
	end
end

function TacPveProcessMgr:_onFormationChange()
	self:_prewarmFormation()
end

function TacPveProcessMgr:_onRecruitChange()
	self:_prewarmFormation()
end

function TacPveProcessMgr:_prewarmFormation()
	if self.isInBattle then
		return
	end

	local battleWorld = self.world.battleWorld

	if #battleWorld:getCamp(TacBattleAssetEnum.CampId.Enemy).previewActors == 0 then
		return
	end

	local formationActors = self.world.actorSystem:getFormationActors()
	local benchCounts = self.world.actorSystem:getBenchPrewarmCounts()

	battleWorld.prewarmSystem:startGradual(formationActors, formationActors, benchCounts)
end

function TacPveProcessMgr:_prepareEncounter(nodeConfig)
	local encounter = self.world.encounter

	if self._isInitialRound and #encounter.choiceIds > 0 then
		return
	end

	encounter.choiceIds = {}

	local pools = {}

	for _, levelId in ipairs(string.splitToNumber(nodeConfig.levelGroup, "|")) do
		local candidates, totalWeight = encounter:canGenerateChoices(levelId)

		if candidates then
			table.insert(pools, {
				candidates = candidates,
				totalWeight = totalWeight
			})
		end
	end

	if #pools == 0 then
		logError(string.format("难度 %s 节点 %s 没有可抽取的奇遇池", self.world.pveHandler.difficultyId, self.currentRound))
		TacController.instance:exitGame()

		return
	end

	local pool = pools[math.random(#pools)]

	encounter:generateChoices(pool.candidates, pool.totalWeight)
end

function TacPveProcessMgr:_prepareBattleRound(nodeConfig)
	local pveHandler = self.world.pveHandler

	if self._isInitialRound and pveHandler.enemyLineupId ~= nil and pveHandler.enemyLineupId > 0 then
		self:_prepareBattle(pveHandler.enemyLineupId)

		return
	end

	local levelIds = string.splitToNumber(nodeConfig.levelGroup, "|")

	if #levelIds == 0 then
		logError(string.format("难度 %s 节点 %s 没有可抽取的 levelGroup", pveHandler.difficultyId, self.currentRound))

		return
	end

	local levelId = levelIds[math.random(#levelIds)]

	self:_prepareBattle(levelId)
	self.world.rpc:saveEnemyLineup(levelId)
end

function TacPveProcessMgr:_prepareBattle(levelId)
	local lineup = TacBattleLineup.New()

	lineup:initBattleLevel(TacPveConfig.instance:getBattleLevelConfig(levelId))
	self.world.battleWorld:getCamp(TacBattleAssetEnum.CampId.Enemy):loadLineup(lineup, false)
end

function TacPveProcessMgr:_showRound()
	gohelper.setActive(self.world.battleWorld.mapMgr.gridGo, true)
	self.world.actorSystem:setFormationActorsVisible(true)

	if not self._hasShownFormation then
		self._hasShownFormation = true

		for _, actor in ipairs(self.world.actorSystem:getFormationActors()) do
			actor.gameObject:tickPresentation()
		end

		self.world:dispatchEvent(TacPveEvent.OnBorn_TacPve)
	end

	self.world:dispatchEvent(TacPveEvent.OnShowMain_TacPve)
end

function TacPveProcessMgr:_playSceneAnimation(animName)
	self._sceneAnimatorPlayer:Play(animName, nil, nil)
end

function TacPveProcessMgr:_playRouteTransition()
	self:_startRouteRun()

	local routeView = ViewMgr.instance:getContainer(ViewName.TacPveRouteView).routeView

	routeView:finishLoading()
end

function TacPveProcessMgr:_playEncounterRoute()
	self:_startRouteRun()

	local routeView = ViewMgr.instance:getContainer(ViewName.TacPveRouteView).routeView

	routeView:finishLoading(self._onEncounterRouteArrived, self)
end

function TacPveProcessMgr:_onEncounterRouteArrived()
	self.world.battleWorld.mapMgr:stopMapTransition()
	self:_stopRouteRun()
	self.world:dispatchEvent(TacPveEvent.OnRouteCloseStart_TacPve)
end

function TacPveProcessMgr:_finishEncounterRoute()
	self.world.actorSystem:setFormationActorsVisible(false)

	local mapMgr = self.world.battleWorld.mapMgr

	mapMgr:setSceneAnimation("grid_1")
	gohelper.setActive(mapMgr.gridGo, false)
	ViewMgr.instance:closeView(ViewName.TacPveRouteView, true)
end

function TacPveProcessMgr:_startRouteRun()
	self.world.actorSystem:setFormationActorsVisible(not self._isInitialRound)

	if self:_isContinueEntry() then
		return
	end

	local battleWorld = self.world.battleWorld
	local mapMgr = battleWorld.mapMgr

	battleWorld.camera:playTransitionCamera()
	gohelper.setActive(mapMgr.gridGo, false)

	for _, actor in ipairs(self.world.actorSystem:getFormationActors()) do
		actor:setRunPresentationEnabled(true)
		table.insert(self._routeActors, actor)
	end

	if not self._isInitialRound and #self._routeActors > 0 then
		battleWorld.audioSystem:playRunAudio()
	end

	if mapMgr.gridBackgroundGo.activeSelf then
		mapMgr:playMapTransition()
	end

	gohelper.setActive(mapMgr.gridBackgroundGo, true)
end

function TacPveProcessMgr:_finishRouteTransition()
	local battleWorld = self.world.battleWorld
	local mapMgr = battleWorld.mapMgr

	mapMgr:stopMapTransition()
	gohelper.setActive(mapMgr.gridGo, true)
	self:_stopRouteRun()
	battleWorld.camera:restoreCamera(true)
end

function TacPveProcessMgr:_stopRouteRun()
	for _, actor in ipairs(self._routeActors) do
		actor:setRunPresentationEnabled(false)
	end

	tabletool.clear(self._routeActors)
	self.world.battleWorld.audioSystem:stopRunAudio()
end

function TacPveProcessMgr:_stopPendingTransition()
	self:_stopRouteRun()
	self._sceneAnimatorPlayer:Stop()
	self.world.battleWorld.mapMgr:stopMapTransition()
	UIBlockHelper.instance:endBlock(self._startBattleBlockKey)

	if self._beginBattleCallbackId then
		TeamAutoChessRpc.instance:removeCallbackById(self._beginBattleCallbackId)

		self._beginBattleCallbackId = nil
	end
end

function TacPveProcessMgr:_resetActiveRound()
	self._runner:requestStopAllHandlers({
		isCancel = true
	})
	self:_stopPendingTransition()
	self.world.battleWorld.prewarmSystem:stop()
	self.world.battleWorld:getCamp(TacBattleAssetEnum.CampId.Enemy):clear()
	tabletool.clear(self.world.encounter.choiceIds)
	ViewMgr.instance:closeView(ViewName.TacActorCardView)
	ViewMgr.instance:closeView(ViewName.TacPveEncounterSelectView, true)
	ViewMgr.instance:closeView(ViewName.TacPveRouteView, true)
end

function TacPveProcessMgr:_updateNodeResultsForSkip(targetRound)
	local pveHandler = self.world.pveHandler
	local nodeResults = pveHandler.nodeResults

	if targetRound > self.currentRound then
		local lastSkippedRound = math.min(targetRound - 1, self.totalRound)

		for round = self.currentRound, lastSkippedRound do
			local nodeConfig = TacPveConfig.instance:getRouteNodeConfig(pveHandler.difficultyId, round)

			if nodeConfig.levelType == TacEnum.LevelType.Encounter or self:_isAutoSkipRound(round) then
				nodeResults[round] = TacEnum.PveNodeResult.EncounterComplete
			else
				nodeResults[round] = TacEnum.PveNodeResult.Win
			end
		end
	else
		for round = targetRound, self.totalRound do
			nodeResults[round] = nil
		end
	end
end

function TacPveProcessMgr:_advanceRound()
	if self:_shouldSkipRound() then
		logError(string.format("[TAC PVE] 难度 %s 节点 %s 异步PVP对手数据缺失或阵容为空，自动跳到下一节点", self.world.pveHandler.difficultyId, self.currentRound))

		self.world.pveHandler.nodeResults[self.currentRound] = TacEnum.PveNodeResult.EncounterComplete
	elseif self:_isEncounterRound() then
		self.world.pveHandler.nodeResults[self.currentRound] = TacEnum.PveNodeResult.EncounterComplete
	end

	self.isInBattle = false
	self._isInitialRound = false
	self.currentRound = self.currentRound + 1
end

function TacPveProcessMgr:_onBeginBattleReply(cmd, resultCode)
	self._beginBattleCallbackId = nil

	if resultCode == 0 then
		self:_startBattle()
	else
		UIBlockHelper.instance:endBlock(self._startBattleBlockKey)
	end
end

function TacPveProcessMgr:_startBattle()
	self.isInBattle = true

	self.world:dispatchEvent(TacPveEvent.OnFormationBattleStart_TacPve)
	self.world.battleWorld.camera:playBattleCamera()

	if self:_isContinueBattle() then
		TacController.instance:playBgm(3)
		self:_enterBattle()
	else
		UIBlockHelper.instance:startBlock(self._startBattleBlockKey, self._startBattleBlockTimeout, ViewName.TacPveView)
		self._sceneAnimatorPlayer:Play("close_grid_1", self._enterBattle, self)
	end
end

function TacPveProcessMgr:_enterBattle()
	UIBlockHelper.instance:endBlock(self._startBattleBlockKey)

	local battleWorld = self.world.battleWorld
	local enemyCamp = battleWorld:getCamp(TacBattleAssetEnum.CampId.Enemy)
	local nodeConfig = TacPveConfig.instance:getRouteNodeConfig(self.world.pveHandler.difficultyId, self.currentRound)
	local options = {
		earnCoin = nodeConfig.earnCoin,
		earnCoinFail = nodeConfig.earnCoinFail
	}

	options.winBonus = self.world.leaderSkill20001.winBonus
	options.survivorBonus = self.world.leaderSkill20005:getSurvivorBonus()

	if not self:_isContinueBattle() then
		options.entryDuration = 2
	end

	if #self.world.formation.deployedChess == 0 then
		options.immediateWinnerCampId = TacBattleAssetEnum.CampId.Enemy
	elseif #enemyCamp.previewActors == 0 then
		options.immediateWinnerCampId = TacBattleAssetEnum.CampId.Player
	end

	local lineup = self:_makePlayerLineup(options.entryDuration ~= nil)

	battleWorld:getCamp(TacBattleAssetEnum.CampId.Player):loadLineup(lineup, false)

	if options.entryDuration then
		for _, actor in ipairs(enemyCamp.previewActors) do
			local x, y, z = actor.data:getPosition()

			actor.data:setPosition(x + battleWorld.mapMgr.referenceWorldWidth, y, z)
		end
	end

	battleWorld:startBattle(options, self._onBattleResultClose, self)
end

function TacPveProcessMgr:_makePlayerLineup(playEntry)
	local world = self.world
	local lineup = TacBattleLineup.New()

	lineup.commanderId = world.playerMgr.leaderId
	lineup.techLevel = world.techMgr.level
	lineup.battlefieldLevel = world.chessCapacity.level

	for _, info in ipairs(world.encounter.encounterInfos) do
		TacPveConfig.instance:appendEncounterBattleData(lineup.bridgeDataList, info.config.id, TacBattleAssetEnum.CampId.Player)
	end

	for _, techData in ipairs(world.techMgr.techDataList) do
		TacPveConfig.instance:appendTechnologyBattleData(lineup.bridgeDataList, techData.config.id, TacBattleAssetEnum.CampId.Player)
	end

	if world.pveHandler.talentSnapshot then
		lineup:setTalents(world.pveHandler.talentSnapshot)
	end

	world.leaderSkill20002:appendBattleData(lineup.bridgeDataList)
	world.leaderSkill20006:appendBattleData(lineup.bridgeDataList)

	for _, chess in ipairs(world.formation.deployedChess) do
		local data = {
			chessType = chess.chessId,
			level = chess.level,
			gridIds = tabletool.copy(chess.gridIds)
		}

		if playEntry then
			data.x, data.y, data.z = world.actorSystem:getChessGroupPosition(chess.uid)
		end

		table.insert(lineup.chessList, data)
	end

	return lineup
end

function TacPveProcessMgr:_onBattleEnd(result)
	if not self.isInBattle then
		return
	end

	local fightResult = result.winnerCampId == TacBattleAssetEnum.CampId.Player and TacEnum.FightResult.Win or TacEnum.FightResult.Lose

	self.world.behaviorMgr:dispatchEvent(TacPveTriggerEnum.Event.OnBattleEnd, fightResult)
	self.world.currency:changeGold(result.earnCoin)

	self.world.pveHandler.nodeResults[self.currentRound] = fightResult

	self.world.rpc:finishBattle(fightResult)
end

function TacPveProcessMgr:_onBattleResultClose()
	if self:_hasNextRoundAfterBattle() and not self:_shouldSkipResultView() then
		TacController.instance:playBgm(1)
	end

	self:dispatchEvent(self._battleResultClosedEvent)
end

function TacPveProcessMgr:_prepareResult()
	local model = TacOuterModel.instance
	local settlementMo = model:getSettlementMo()

	self._levelBeforeResult = model:getLevelInfo().level
	self._levelUpgradeParam.level = model:getLevelUpTotalExp(settlementMo.expAfter)

	if settlementMo.finishReason ~= 1 then
		GameFacade.showToast(ToastEnum.TacFinalBossFail)
	end
end

function TacPveProcessMgr:_onFlowFailed()
	logError("[TAC PVE] 玩法流程异常，退出当前对局")
	TacController.instance:exitGame()
end

return TacPveProcessMgr
