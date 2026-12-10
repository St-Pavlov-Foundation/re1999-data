-- chunkname: @modules/logic/tac/battle/system/TacBattleProcessMgr.lua

module("modules.logic.tac.battle.system.TacBattleProcessMgr", package.seeall)

local TacBattleProcessMgr = class("TacBattleProcessMgr", QComponent)

function TacBattleProcessMgr:onInitData()
	TacBattleProcessMgr.super.onInitData(self)

	self.onBattleEndCb = nil
	self.cbObj = nil
	self._options = nil
	self._result = nil
	self._waitingGuideContinue = false
	self._guideBattlePauseId = 42202
	self._guideBattlePauseKey = "OnTacPveBattlePause"
end

function TacBattleProcessMgr:onInitialize()
	TacBattleProcessMgr.super.onInitialize(self)

	self.runner = self:addComponentByObject(QBPRunner.New(QBPEnum.ExecutionFailurePolicy.StopRunner, self._onFlowFailed, self))
end

function TacBattleProcessMgr:onRegister()
	self:addEventCb(self.world, TacBattleEvent.OnBattleEnd_TacBattle, self._onBattleEnd, self)
end

function TacBattleProcessMgr:onDisable()
	self:_clearBattleGuideWait()

	self._result = nil
	self.onBattleEndCb = nil
	self.cbObj = nil
	self._options = nil
end

function TacBattleProcessMgr:onRelease()
	self._result = nil
	self.onBattleEndCb = nil
	self.cbObj = nil
	self._options = nil

	ViewMgr.instance:closeView(ViewName.TacBattleView)
	ViewMgr.instance:closeView(ViewName.TacBattleResultView)

	self.runner = nil

	TacBattleProcessMgr.super.onRelease(self)
end

function TacBattleProcessMgr:start(options, onComplete, cbObj)
	self:_clearBattleGuideWait()

	self.onBattleEndCb = onComplete
	self.cbObj = cbObj
	self._options = options
	self._result = nil

	local world = self.world
	local speedLevel = GameUtil.playerPrefsGetNumberByUserId(PlayerPrefsKey.TacBattleSpeedLevel, 1)

	world.simulation:setSpeedLevel(speedLevel)

	local sequence = QBPNode_Sequence.New()

	sequence:addNode(QBPNode_Action.New(world.mapMgr, world.mapMgr.setGridVisible, QBPEnum.ActionMode.Direct, false))
	sequence:addNode(QBPNode_WaitOpenView.New(ViewName.TacBattleView))
	sequence:addNode(QBPNode_EventSend.New(world, TacBattleEvent.OnBattlePrepare_TacBattle))

	for _, campId in ipairs(world.campIds) do
		local camp = world:getCamp(campId)

		sequence:addNode(QBPNode_Action.New(camp, camp.enterBattle))
	end

	sequence:addNode(QBPNode_Action.New(world.bridgeSystem, world.bridgeSystem.applyBattleEffects))
	sequence:addNode(QBPNode_Action.New(world.battleData, world.battleData.initHp))
	sequence:addNode(QBPNode_Action.New(world.prewarmSystem, world.prewarmSystem.startGradual))
	sequence:addNode(QBPNode_Action.New(self, self._playBattleOpening, QBPEnum.ActionMode.Direct, options.entryDuration))
	self.runner:execute({
		QBPNode_Start.New(sequence)
	})
end

function TacBattleProcessMgr:_playBattleOpening(entryDuration)
	local battleView = ViewMgr.instance:getContainer(ViewName.TacBattleView).battleView
	local sequence = QBPNode_Sequence.New()

	sequence:addNode(battleView:createHpOpenFlow())

	if entryDuration then
		sequence:addNode(QBPNode_Action.New(self, self._playEntry, QBPEnum.ActionMode.Direct, entryDuration))
	else
		sequence:addNode(QBPNode_Action.New(self, self._startBattle))
	end

	self.runner:execute({
		QBPNode_Start.New(sequence)
	})
end

function TacBattleProcessMgr:_playEntry(duration)
	self.world.mapMgr:playMapTransition()
	self.world.battleEntry:playEntry(self.world.actorMgr:getCharacterList(), duration, self._onEntryComplete, self)
end

function TacBattleProcessMgr:_onEntryComplete()
	self.world.mapMgr:stopMapTransition()
	self:_startBattle()
end

function TacBattleProcessMgr:_startBattle()
	if self:_tryWaitBattleGuide() then
		return
	end

	self:_doStartBattle()
end

function TacBattleProcessMgr:_doStartBattle()
	local options = self._options

	self._options = nil

	self.world.simulation:startBattle(options)
end

function TacBattleProcessMgr:_tryWaitBattleGuide()
	if GuideController.instance:isForbidGuides() then
		return false
	end

	local guideMO = GuideModel.instance:getById(self._guideBattlePauseId)

	if not guideMO or guideMO.currStepId <= 0 then
		return false
	end

	local guideParam = GuideModel.instance:getGuideParam()

	guideParam[self._guideBattlePauseKey] = false

	GuideController.instance:dispatchEvent(GuideEvent.OnTacPveBattlePause, guideParam)

	if not guideParam[self._guideBattlePauseKey] then
		return false
	end

	guideParam[self._guideBattlePauseKey] = false
	self._waitingGuideContinue = true

	self:addEventCb(GuideController.instance, GuideEvent.OnTacPveBattleContinue, self._onBattleGuideContinue, self)
	self:addEventCb(GuideController.instance, GuideEvent.OneKeyFinishGuides, self._onBattleGuideContinue, self)
	self:addEventCb(GuideController.instance, GuideEvent.FinishGuide, self._onBattleGuideFinish, self)

	return true
end

function TacBattleProcessMgr:_onBattleGuideFinish(guideId)
	if guideId == self._guideBattlePauseId then
		self:_onBattleGuideContinue()
	end
end

function TacBattleProcessMgr:_onBattleGuideContinue()
	if not self._waitingGuideContinue then
		return
	end

	self:_clearBattleGuideWait()
	self:_doStartBattle()
end

function TacBattleProcessMgr:_clearBattleGuideWait()
	if not self._waitingGuideContinue then
		return
	end

	self._waitingGuideContinue = false

	self:removeEventCb(GuideController.instance, GuideEvent.OnTacPveBattleContinue, self._onBattleGuideContinue, self)
	self:removeEventCb(GuideController.instance, GuideEvent.OneKeyFinishGuides, self._onBattleGuideContinue, self)
	self:removeEventCb(GuideController.instance, GuideEvent.FinishGuide, self._onBattleGuideFinish, self)
end

function TacBattleProcessMgr:_onBattleEnd(result)
	self._result = result

	MessageBoxController.instance:dispatchEvent(MessageBoxEvent.CloseSpecificMessageBoxView, MessageBoxIdDefine.TacGiveUpFightingConfirm)

	local battleView = ViewMgr.instance:getContainer(ViewName.TacBattleView).battleView
	local sequence = QBPNode_Sequence.New()

	if result.winnerCampId then
		sequence:addNode(battleView:createResultHitFlow(result.winnerCampId))
	end

	sequence:addNode(QBPNode_EventWait.New(self.world, TacBattleEvent.OnBattleEndAnimFinish_TacBattle))
	sequence:addNode(QBPNode_WaitDelay.New(0.1))
	sequence:addNode(QBPNode_Action.New(self, self._openBattleResult))
	self.runner:execute({
		QBPNode_Start.New(sequence)
	})
	battleView:playBattleEnd(result)
end

function TacBattleProcessMgr:_openBattleResult()
	local sequence = QBPNode_Sequence.New()

	sequence:addNode(QBPNode_OpenViewWaitClose.New(ViewName.TacBattleResultView, self._result))
	sequence:addNode(QBPNode_Action.New(self, self._finishBattle))
	self.runner:execute({
		QBPNode_Start.New(sequence)
	})
end

function TacBattleProcessMgr:_finishBattle()
	local callback, cbObj, result = self.onBattleEndCb, self.cbObj, self._result

	self.onBattleEndCb = nil
	self.cbObj = nil
	self._result = nil

	if callback then
		callback(cbObj, result)
	end
end

function TacBattleProcessMgr:_onFlowFailed()
	logError("[TAC Battle] 战斗流程异常，强制结束")

	local pveWorld = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)
	local pvpWorld = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPvp)

	if pveWorld or pvpWorld then
		TacController.instance:exitGame()
	else
		TacController.instance:stopTacBattleTest()
	end
end

return TacBattleProcessMgr
