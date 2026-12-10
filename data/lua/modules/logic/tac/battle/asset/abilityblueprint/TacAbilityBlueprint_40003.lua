-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_40003.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_40003", package.seeall)

local TacAbilityBlueprint_40003 = class("TacAbilityBlueprint_40003", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_40003:ctor(abilityDefine)
	TacAbilityBlueprint_40003.super.ctor(self, abilityDefine)

	self._targetFilter = {
		unsorted = true,
		relation = TacGasAssetEnum.TargetRelation.Ally
	}
	self._undeadTags = {
		TacGasAssetEnum.Tag.Undead
	}
	self._chessDataCache = {}
end

function TacAbilityBlueprint_40003:createBlueprint()
	local startNode = QBPNode_Start.New(QBPNode_Action.New(self, self._onStart, QBPEnum.ActionMode.Context))
	local createNode = QBPNode_EventEntry_Ability.New(TacBattleEvent.OnChessCreate_TacBattle, false, TacBattleEnum.AbilityEventSource.World)

	createNode:next(QBPNode_Action.New(self, self._onChessCreate, QBPEnum.ActionMode.Context))

	local deadNode = QBPNode_EventEntry_Ability.New(TacBattleEvent.OnActorDead_TacBattle, false, TacBattleEnum.AbilityEventSource.World)

	deadNode:next(QBPNode_Action.New(self, self._onActorDead, QBPEnum.ActionMode.Context))

	local endNode = QBPNode_Stop.New()

	endNode:next(QBPNode_Action.New(self, self._removeEffects, QBPEnum.ActionMode.Context))

	return startNode, createNode, deadNode, endNode
end

function TacAbilityBlueprint_40003:_onStart(context)
	local dataMap = context.handler.dataMap

	dataMap.effects = {}
	dataMap.targets = {}

	local campId = context.context.caster.campId
	local targets = dataMap.targets

	context.world.targetQuery:collectAll(campId, self._targetFilter, nil, targets)

	local undeadCount = 0

	for index = 1, #targets do
		if targets[index].tag:hasTag(TacGasAssetEnum.Tag.Undead) then
			undeadCount = undeadCount + 1
		end
	end

	dataMap.undeadCount = undeadCount

	if undeadCount > 0 then
		self:_syncAllAllies(context)
	else
		tabletool.clear(targets)
	end
end

function TacAbilityBlueprint_40003:_onChessCreate(context, eventParams)
	local actor = eventParams[1]

	if actor.data.campId ~= context.context.caster.campId then
		return
	end

	local dataMap = context.handler.dataMap

	if actor.tag:hasTag(TacGasAssetEnum.Tag.Undead) then
		dataMap.undeadCount = dataMap.undeadCount + 1

		self:_syncAllAllies(context)

		return
	end

	local undeadCount = dataMap.undeadCount

	if undeadCount > 0 and context.world.targetQuery:isAlive(actor) then
		local effectSpec = context.world.gameplayAbilitySystem:createEffectSpec(self.abilityDefine.effectDefines.undeadBonus, nil, self.abilityDefine)

		dataMap.effects[actor] = actor.effect:applyEffectSpecToSelf(effectSpec, undeadCount)
	end
end

function TacAbilityBlueprint_40003:_onActorDead(context, eventParams)
	local actor = eventParams[1]

	if actor.data.campId ~= context.context.caster.campId then
		return
	end

	local dataMap = context.handler.dataMap
	local handle = dataMap.effects[actor]

	if handle then
		dataMap.effects[actor] = nil

		actor.effect:removeEffect(handle)
	end

	if actor.tag:hasTag(TacGasAssetEnum.Tag.Undead) then
		dataMap.undeadCount = math.max(0, dataMap.undeadCount - 1)

		self:_syncAllAllies(context)

		return
	end

	if context.world.simulation:isRunning() then
		self:_beginRevive(actor)
	end
end

function TacAbilityBlueprint_40003:_beginRevive(actor)
	actor.cue:playCue(TacBattleAssetEnum.CueType.ResurrectionChannel)
	actor.world.simulation:addCampPendingCount(actor.data.campId, 1)
	actor.health:setCustomDeathExit(self.abilityDefine.reviveDelayS, self._finishRevive, self)
end

function TacAbilityBlueprint_40003:_finishRevive(actor)
	local world = actor.world
	local campId = actor.data.campId
	local chessType = actor.data.chessType
	local level = actor.data.level
	local x, y, z = actor.data:getPosition()

	world.simulation:addCampPendingCount(campId, -1)
	actor:destroy(0)

	if not world.simulation:isRunning() then
		return
	end

	local chessData = self:_getChessData(chessType, level)
	local undead = world.actorMgr:summonChessActor(x, y, z, campId, chessData)
	local lifeLoss = world.gameplayAbilitySystem:createEffectSpec(self.abilityDefine.effectDefines.lifeLoss, nil, self.abilityDefine)

	undead.effect:applyEffectSpecToSelf(lifeLoss)
end

function TacAbilityBlueprint_40003:_getChessData(chessType, level)
	local byLevel = self._chessDataCache[chessType]

	if not byLevel then
		byLevel = {}
		self._chessDataCache[chessType] = byLevel
	end

	local chessData = byLevel[level]

	if not chessData then
		chessData = {
			chessType = chessType,
			level = level,
			tags = self._undeadTags
		}
		byLevel[level] = chessData
	end

	return chessData
end

function TacAbilityBlueprint_40003:_syncAllAllies(context)
	local dataMap = context.handler.dataMap
	local effects = dataMap.effects
	local undeadCount = dataMap.undeadCount
	local query = context.world.targetQuery
	local targets = dataMap.targets or {}

	dataMap.targets = nil

	query:collectAll(context.context.caster.campId, self._targetFilter, nil, targets)

	local effectSpec

	for index = 1, #targets do
		local actor = targets[index]

		if query:isAlive(actor) then
			local handle = effects[actor]
			local stackCount = actor.effect:getEffectStackCount(handle)

			if stackCount < undeadCount then
				effectSpec = effectSpec or context.world.gameplayAbilitySystem:createEffectSpec(self.abilityDefine.effectDefines.undeadBonus, nil, self.abilityDefine)
				effects[actor] = actor.effect:applyEffectSpecToSelf(effectSpec, undeadCount - stackCount)
			elseif undeadCount < stackCount then
				actor.effect:removeEffectStacks(handle, stackCount - undeadCount)
			end

			if undeadCount == 0 then
				effects[actor] = nil
			end
		end
	end

	tabletool.clear(targets)

	dataMap.targets = targets
end

function TacAbilityBlueprint_40003:_removeEffects(context)
	local effects = context.handler.dataMap.effects

	if not effects then
		return
	end

	for actor, handle in pairs(effects) do
		actor.effect:removeEffect(handle)

		effects[actor] = nil
	end
end

return TacAbilityBlueprint_40003
