-- chunkname: @modules/logic/tac/battle/system/TacBattleSimulation.lua

module("modules.logic.tac.battle.system.TacBattleSimulation", package.seeall)

local TacBattleSimulation = class("TacBattleSimulation", QComponent)

TacBattleSimulation.AiStartBatchCount = 6
TacBattleSimulation.AiStartStaggerMinCount = 12

local CampId = TacBattleAssetEnum.CampId
local BattlePhase = TacBattleEnum.BattlePhase

function TacBattleSimulation:onInitData()
	self.phase = BattlePhase.Idle
	self.isFever = false
	self._battleStartTime = nil
	self._feverStartTime = nil
	self._battleEndTime = nil
	self.elapsedTime = 0
	self.deltaTime = 0
	self.effectTimeS = 0
	self.speedLevel = 1
	self.timeScale = 1
	self.animTime = 0
	self._animTimeId = UnityEngine.Shader.PropertyToID("_TacAnimTime")
	self._previousTimeScale = nil
	self._activeHitFeedbacks = {}
	self._dirtyPropertyBlocks = {}
	self._pendingAiStartBatches = {}
	self._pendingAiCampCounters = {}
	self._pendingAiStartBatchIndex = 1
	self._pendingAiStartBatchCount = 0
	self._campPendingCounts = {}
end

function TacBattleSimulation:onRegister()
	TaskDispatcher.runRepeat(self._onTick, self, 0)
	self:addEventCb(self.world, TacBattleEvent.OnChessCreate_TacBattle, self._onChessCreate, self)

	self._previousTimeScale = Time.timeScale

	self:setTimeScale(1)
end

function TacBattleSimulation:onUnregister()
	TaskDispatcher.cancelTask(self._onTick, self)

	if self._previousTimeScale ~= nil then
		Time.timeScale = self._previousTimeScale
		self._previousTimeScale = nil
	end
end

function TacBattleSimulation:onDisable()
	self:clearBattle()
end

function TacBattleSimulation:onRelease()
	if self._activeHitFeedbacks then
		for index = 1, #self._activeHitFeedbacks do
			self._activeHitFeedbacks[index]._activePresentationIndex = nil
		end
	end

	if self._dirtyPropertyBlocks then
		for index = 1, #self._dirtyPropertyBlocks do
			self._dirtyPropertyBlocks[index]._propertyBlockDirtyIndex = nil
		end
	end

	self.phase = nil
	self.timeScale = nil
	self._animTimeId = nil
	self._activeHitFeedbacks = nil
	self._dirtyPropertyBlocks = nil
	self._pendingAiStartBatches = nil
	self._pendingAiCampCounters = nil
	self._pendingAiStartBatchIndex = nil
	self._pendingAiStartBatchCount = nil
	self._campPendingCounts = nil
end

function TacBattleSimulation:isRunning()
	return self.phase == BattlePhase.Running
end

function TacBattleSimulation:isActive()
	return self.phase ~= BattlePhase.Idle
end

function TacBattleSimulation:startBattle(options)
	self.phase = BattlePhase.Running
	self.isFever = false
	self._battleStartTime = self.elapsedTime

	local world = self.world

	world.battleData:onBattleStart(options)
	world.statistics:onBattleStart()

	if options.immediateWinnerCampId then
		self:endBattle({
			timedOut = false,
			winnerCampId = options.immediateWinnerCampId
		})

		return
	end

	self:setSpeedLevel(self.speedLevel)
	world.spatialGrid:sync()

	for _, actor in ipairs(world.actorMgr:getAliveCharacterList()) do
		actor.collision:setSimulationEnabled(true)
	end

	for _, actor in ipairs(world.actorMgr:getCharacterList()) do
		actor.abilitySystem:activateAbilities()
	end

	self:_queueAiStarts(world.actorMgr:getCharacterList())

	local feverTime = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.BattleFeverTime, true)
	local feverDuration = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.BattleFeverDuration, true)

	self._feverStartTime = self._battleStartTime + feverTime
	self._battleEndTime = self._feverStartTime + feverDuration

	self:runDelay(self._startFever, self, feverTime)
	world:dispatchEvent(TacBattleEvent.OnBattleStart_TacBattle)
end

function TacBattleSimulation:getPhaseRemainingSeconds()
	local deadline = self.isFever and self._battleEndTime or self._feverStartTime

	return math.max(0, math.ceil(deadline - self.elapsedTime))
end

function TacBattleSimulation:addCampPendingCount(campId, delta)
	self._campPendingCounts[campId] = math.max(0, (self._campPendingCounts[campId] or 0) + delta)
end

function TacBattleSimulation:checkBattleEnd()
	if self.phase ~= BattlePhase.Running then
		return
	end

	if self._battleEndTime and self.elapsedTime >= self._battleEndTime then
		local campHp = self.world.battleData.campHp
		local playerHp = campHp[CampId.Player].hp
		local enemyHp = campHp[CampId.Enemy].hp
		local winnerCampId

		if math.abs(playerHp - enemyHp) <= TacBattleEnum.CampHpTolerance then
			winnerCampId = math.random(2) == 1 and CampId.Player or CampId.Enemy
		else
			winnerCampId = enemyHp < playerHp and CampId.Player or CampId.Enemy
		end

		self:endBattle({
			timedOut = true,
			winnerCampId = winnerCampId
		})

		return
	end

	local actorMgr = self.world.actorMgr
	local hasPlayer = actorMgr:hasAliveChess(CampId.Player) or (self._campPendingCounts[CampId.Player] or 0) > 0
	local hasEnemy = actorMgr:hasAliveChess(CampId.Enemy) or (self._campPendingCounts[CampId.Enemy] or 0) > 0

	if not hasPlayer or not hasEnemy then
		self:endBattle({
			timedOut = false,
			winnerCampId = hasPlayer and CampId.Player or hasEnemy and CampId.Enemy or nil
		})
	end
end

function TacBattleSimulation:endBattle(result)
	if self.phase ~= BattlePhase.Running then
		return
	end

	self.phase = BattlePhase.Settling
	self._battleEndTime = nil

	self:_clearPendingAiStarts()
	tabletool.clear(self._campPendingCounts)
	self:cancelTask(self._startFever, self)

	local world = self.world

	world.statistics:onBattleEnd()
	world.battleData:onBattleEnd()

	result.statistics = world.statistics.chessStatistics
	result.unitStatistics = world.statistics.unitStatisticsList
	result.totalStatistics = world.statistics.totalStatistics

	local isWin = result.winnerCampId == CampId.Player

	result.earnCoin = world.battleData:calculateEarnCoin(isWin, self.elapsedTime - self._battleStartTime)

	world.statistics:clear()

	local invincibleEffect = TacBattleConfig.instance:getEffectAsset(TacGasAssetEnum.EffectId.BattleEndInvincible)
	local invincibleSpec = world.gameplayAbilitySystem:createEffectSpec(invincibleEffect)

	for _, actor in ipairs(world.actorMgr:getAliveCharacterList()) do
		actor.effect:applyEffectSpecToSelf(invincibleSpec)
	end

	for _, actor in ipairs(world.actorMgr:getCharacterList()) do
		actor.ai:disableSelf()
	end

	self:_stopLeaderAbilities()

	for _, actor in ipairs(world.actorMgr:getCharacterList()) do
		actor.abilitySystem:requestStopAbilities()
	end

	for _, actor in ipairs(world.actorMgr:getAliveCharacterList()) do
		actor.impulse:stopImpulse()
		actor.move:stopMove()
		actor.collision:setSimulationEnabled(false)
	end

	self:setTimeScale(1)
	world:dispatchEvent(TacBattleEvent.OnBattleEnd_TacBattle, result)
end

function TacBattleSimulation:clearBattle()
	self.phase = BattlePhase.Idle
	self.isFever = false
	self._battleStartTime = nil
	self._feverStartTime = nil
	self._battleEndTime = nil

	self:_clearPendingAiStarts()
	tabletool.clear(self._campPendingCounts)
	self:cancelTask(self._startFever, self)
	self:setTimeScale(1)

	local world = self.world

	world.prewarmSystem:stop()
	world.battleEntry:stopEntry()
	self:_stopLeaderAbilities()
	world.bridgeSystem:clearLeaderAbilities()
	world.projectileMgr:clear()
	world.battleData:clear()
	world.actorMgr:clear()
	world.camera:stopShake()
	world.spatialGrid:clear()
	world.targetQuery:clear()
	world.timelineMgr:clear()
	world.timerMgr:clearAll()
	world.statistics:clear()
end

function TacBattleSimulation:_stopLeaderAbilities()
	local world = self.world

	for _, campId in ipairs(world.campIds) do
		local leader = world:getCamp(campId).leader

		if leader then
			leader.abilitySystem:requestStopAbilities()
		end
	end
end

function TacBattleSimulation:_queueAiStarts(actors)
	self:_clearPendingAiStarts()

	local count = #actors

	if count <= TacBattleSimulation.AiStartStaggerMinCount then
		for index = 1, count do
			actors[index].ai:enableSelf()
		end

		return
	end

	local batchCount = TacBattleSimulation.AiStartBatchCount
	local batches = self._pendingAiStartBatches

	for batchIndex = 1, batchCount do
		local batch = batches[batchIndex]

		if not batch then
			batch = {}
			batches[batchIndex] = batch
		end
	end

	local campCounters = self._pendingAiCampCounters

	tabletool.clear(campCounters)

	for index = 1, count do
		local actor = actors[index]
		local campId = actor.data and actor.data.campId or false
		local campIndex = campCounters[campId] or 0

		campCounters[campId] = campIndex + 1

		local batchIndex = campIndex % batchCount + 1
		local batch = batches[batchIndex]

		batch[#batch + 1] = actor
	end

	self._pendingAiStartBatchIndex = 1
	self._pendingAiStartBatchCount = batchCount
end

function TacBattleSimulation:_advancePendingAiStarts()
	local batchIndex = self._pendingAiStartBatchIndex

	if batchIndex > self._pendingAiStartBatchCount then
		return
	end

	self._pendingAiStartBatchIndex = batchIndex + 1

	local batch = self._pendingAiStartBatches[batchIndex]

	for index = 1, #batch do
		local actor = batch[index]

		batch[index] = nil

		if actor.isEnable and not actor.isDispose and actor.health:isAlive() and not actor.ai.isEnable then
			actor.ai:enableSelf()
		end
	end
end

function TacBattleSimulation:_clearPendingAiStarts()
	local batches = self._pendingAiStartBatches

	if not batches then
		return
	end

	for batchIndex = 1, self._pendingAiStartBatchCount do
		local batch = batches[batchIndex]

		if batch then
			tabletool.clear(batch)
		end
	end

	self._pendingAiStartBatchIndex = 1
	self._pendingAiStartBatchCount = 0
end

local mark_tickBattle = LuaProfiler.GetID("_tickBattle")
local mark_tickMgr = LuaProfiler.GetID("timerMgr_tick")
local mark_checkBattleEnd = LuaProfiler.GetID("checkBattleEnd")
local mark_tickPresentation = LuaProfiler.GetID("_tickPresentation")

function TacBattleSimulation:_onTick()
	if not self.world:canTick() then
		return
	end

	local dt = Time.deltaTime

	self.deltaTime = dt

	if dt > 0 then
		self.elapsedTime = self.elapsedTime + dt

		if self.phase ~= BattlePhase.Idle then
			self.effectTimeS = self.effectTimeS + dt
		end

		LuaProfiler.BeginSample(mark_tickBattle)
		self:_tickBattle(dt)
		LuaProfiler.EndSample()
		LuaProfiler.BeginSample(mark_tickMgr)
		self.world.timerMgr:tick(dt)
		self.world.timelineMgr:tick(dt)
		self.world.cueSystem:tickDuration(self.elapsedTime)
		LuaProfiler.EndSample()
		LuaProfiler.BeginSample(mark_checkBattleEnd)
		self:checkBattleEnd()
		LuaProfiler.EndSample()
	end

	self.world.gameplayAbilitySystem:tickEffectSpecRecycle()
	LuaProfiler.BeginSample(mark_tickPresentation)
	self:_tickPresentation(dt)
	LuaProfiler.EndSample()
end

local mark_aiTickPrePhysics = LuaProfiler.GetID("aiTickPrePhysics")
local mark_impulseMoveTickPrePhysics = LuaProfiler.GetID("impulseMoveTickPrePhysics")
local mark_rvoTickPrePhysics = LuaProfiler.GetID("rvoTickPrePhysics")
local mark_physicsSolverTickPhysics = LuaProfiler.GetID("physicsSolverTickPhysics")
local mark_actorMgrTickPostPhysics = LuaProfiler.GetID("actorMgrTickPostPhysics")
local mark_projectileMgrTickPostPhysics = LuaProfiler.GetID("projectileMgrTickPostPhysics")
local mark_effectTick = LuaProfiler.GetID("effectTick")

function TacBattleSimulation:_tickBattle(dt)
	local world = self.world
	local actorMgr = world.actorMgr

	if self.phase == BattlePhase.Running then
		LuaProfiler.BeginSample(mark_aiTickPrePhysics)
		self:_advancePendingAiStarts()

		for _, actor in ipairs(actorMgr:getAliveCharacterList()) do
			actor.ai:tickPrePhysics(dt)
		end

		LuaProfiler.EndSample()
		LuaProfiler.BeginSample(mark_impulseMoveTickPrePhysics)

		for _, actor in ipairs(actorMgr:getAliveCharacterList()) do
			actor.impulse:tickPrePhysics(dt)
			actor.move:tickPrePhysics(dt)
		end

		LuaProfiler.EndSample()
		LuaProfiler.BeginSample(mark_rvoTickPrePhysics)
		world.rvoSystem:tickPrePhysics(dt)
		LuaProfiler.EndSample()
		LuaProfiler.BeginSample(mark_physicsSolverTickPhysics)
		world.physicsSolver:tickPhysics(dt)
		LuaProfiler.EndSample()
	end

	if self.phase ~= BattlePhase.Idle then
		LuaProfiler.BeginSample(mark_actorMgrTickPostPhysics)
		actorMgr:tickPostPhysics_AreaActor(dt)
		LuaProfiler.EndSample()
		LuaProfiler.BeginSample(mark_projectileMgrTickPostPhysics)
		world.projectileMgr:tickPostPhysics(dt)
		LuaProfiler.EndSample()
		LuaProfiler.BeginSample(mark_effectTick)

		for _, actor in ipairs(actorMgr:getCharacterList()) do
			actor.effect:tick()
		end

		LuaProfiler.EndSample()
	end
end

function TacBattleSimulation:_tickPresentation(dt)
	local world = self.world

	self.animTime = self.animTime + dt

	UnityEngine.Shader.SetGlobalFloat(self._animTimeId, self.animTime)

	for _, actor in ipairs(world.actorMgr.allChessActors) do
		actor.gameObject:tickPresentation()

		if actor.data.visible then
			actor.animComponent:nativeUpdateAnimation(dt)
		end
	end

	local hitFeedbacks = self._activeHitFeedbacks

	for index = #hitFeedbacks, 1, -1 do
		local feedback = hitFeedbacks[index]

		if feedback then
			feedback:tickPresentation(dt)
		end
	end

	local dirtyBlocks = self._dirtyPropertyBlocks
	local dirtyCount = #dirtyBlocks

	if dirtyCount > 0 then
		for index = 1, dirtyCount do
			local gameObject = dirtyBlocks[index]

			dirtyBlocks[index] = nil
			gameObject._propertyBlockDirtyIndex = nil

			gameObject:flushMaterialPropertyBlock()
		end
	end

	world.battleData:flushCampHpChange()
	world.cueSystem:tickPresentation()
	world.projectileMgr:tickPresentation(dt)
end

function TacBattleSimulation:registerHitFeedback(feedback)
	local list = self._activeHitFeedbacks

	if not list or feedback._activePresentationIndex then
		return
	end

	local index = #list + 1

	list[index] = feedback
	feedback._activePresentationIndex = index
end

function TacBattleSimulation:unregisterHitFeedback(feedback)
	local index = feedback._activePresentationIndex

	if not index then
		return
	end

	feedback._activePresentationIndex = nil

	local list = self._activeHitFeedbacks

	if not list then
		return
	end

	local lastIndex = #list

	if index < lastIndex then
		local lastItem = list[lastIndex]

		list[index] = lastItem
		lastItem._activePresentationIndex = index
	end

	list[lastIndex] = nil
end

function TacBattleSimulation:markPropertyBlockDirty(gameObject)
	local list = self._dirtyPropertyBlocks

	if not list or gameObject._propertyBlockDirtyIndex then
		return
	end

	local index = #list + 1

	list[index] = gameObject
	gameObject._propertyBlockDirtyIndex = index
end

function TacBattleSimulation:unmarkPropertyBlockDirty(gameObject)
	local index = gameObject._propertyBlockDirtyIndex

	if not index then
		return
	end

	gameObject._propertyBlockDirtyIndex = nil

	local list = self._dirtyPropertyBlocks

	if not list then
		return
	end

	local lastIndex = #list

	if index < lastIndex then
		local lastItem = list[lastIndex]

		list[index] = lastItem
		lastItem._propertyBlockDirtyIndex = index
	end

	list[lastIndex] = nil
end

function TacBattleSimulation:_startFever()
	self.isFever = true

	self:setSpeedLevel(TacOuterConfig.instance:getConstValue(TacEnum.ConstId.BattleFeverTimeScale, true), true)

	local feverEffectId = TacGasAssetEnum.EffectId.Fever

	for _, actor in ipairs(self.world.actorMgr:getAliveCharacterList()) do
		actor.effect:applyEffectToSelf(feverEffectId)
	end

	self.world:dispatchEvent(TacBattleEvent.OnFeverStart_TacBattle)
end

function TacBattleSimulation:_onChessCreate(actor)
	if self.isFever and self.phase == BattlePhase.Running then
		actor.effect:applyEffectToSelf(TacGasAssetEnum.EffectId.Fever)
	end
end

function TacBattleSimulation:setSpeedLevel(speedLevel, isTemporary)
	if self.phase == BattlePhase.Running then
		self:setTimeScale(TacBattleEnum.SpeedLevelTimeScales[speedLevel] or speedLevel)
	end

	if not isTemporary then
		self.speedLevel = speedLevel

		self:dispatchEvent(TacBattleEvent.OnSpeedLevelChange_TacBattle)
	end
end

function TacBattleSimulation:setTimeScale(scale)
	self.timeScale = scale

	if self.isEnable then
		Time.timeScale = scale
	end
end

return TacBattleSimulation
