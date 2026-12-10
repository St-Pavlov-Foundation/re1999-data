-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_50057.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_50057", package.seeall)

local TacAbilityBlueprint_50057 = class("TacAbilityBlueprint_50057", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_50057:ctor(abilityDefine)
	TacAbilityBlueprint_50057.super.ctor(self, abilityDefine)

	self._targetFilter = {
		unsorted = true,
		relation = TacGasAssetEnum.TargetRelation.Enemy
	}
	self._tagEvents = {
		TacBattleEvent.getOnGameplayTagEvent(TacGasAssetEnum.Tag.Burn, TacBattleEnum.GameplayTagEventType.Added),
		TacBattleEvent.getOnGameplayTagEvent(TacGasAssetEnum.Tag.Burn, TacBattleEnum.GameplayTagEventType.Removed),
		TacBattleEvent.getOnGameplayTagEvent(TacGasAssetEnum.Tag.Cold, TacBattleEnum.GameplayTagEventType.Added),
		TacBattleEvent.getOnGameplayTagEvent(TacGasAssetEnum.Tag.Cold, TacBattleEnum.GameplayTagEventType.Removed)
	}
	self._targets = {}
end

function TacAbilityBlueprint_50057:createBlueprint()
	local start = QBPNode_Start.New(QBPNode_Action.New(self, self._start, QBPEnum.ActionMode.Context))
	local createEntry = QBPNode_EventEntry_Ability.New(TacBattleEvent.OnChessCreate_TacBattle, false, TacBattleEnum.AbilityEventSource.World)

	createEntry:next(QBPNode_Action.New(self, self._onChessCreate, QBPEnum.ActionMode.Context))

	local destroyEntry = QBPNode_EventEntry_Ability.New(TacBattleEvent.OnActorDestroy_TacBattle, false, TacBattleEnum.AbilityEventSource.World)

	destroyEntry:next(QBPNode_Action.New(self, self._onActorDestroy, QBPEnum.ActionMode.Context))

	local finish = QBPNode_Stop.New()

	finish:next(QBPNode_Action.New(self, self._clear, QBPEnum.ActionMode.Context))

	return start, createEntry, destroyEntry, finish
end

function TacAbilityBlueprint_50057:_start(context)
	context.handler.dataMap.targets = {}

	local query = context.world.targetQuery
	local targets = query:collectAll(context.context.caster.campId, self._targetFilter, nil, self._targets)

	for index = 1, #targets do
		local actor = targets[index]

		if query:isAlive(actor) then
			self:_watchTarget(context, actor)
		end
	end

	tabletool.clear(targets)
end

function TacAbilityBlueprint_50057:_onChessCreate(context, eventParams)
	self:_watchTarget(context, eventParams[1])
end

function TacAbilityBlueprint_50057:_onActorDestroy(context, eventParams)
	local actor = eventParams[1]
	local targets = context.handler.dataMap.targets
	local data = targets[actor]

	if data then
		self:_removeTargetListeners(context, actor, data)

		targets[actor] = nil
	end
end

function TacAbilityBlueprint_50057:_clear(context)
	local targets = context.handler.dataMap.targets

	if targets then
		for actor, data in pairs(targets) do
			self:_removeTargetListeners(context, actor, data)
			actor.effect:removeEffect(data.handle)
		end

		context.handler.dataMap.targets = {}
	end
end

function TacAbilityBlueprint_50057:_removeTargetListeners(context, actor, data)
	local tagEvents = self._tagEvents

	for index = 1, #tagEvents do
		context.handler:removeEventCb(actor, tagEvents[index], self._refreshTarget, data)
	end
end

function TacAbilityBlueprint_50057:_watchTarget(context, actor)
	local targets = context.handler.dataMap.targets

	if actor.data.campId == context.context.caster.campId or targets[actor] then
		return
	end

	local data = {
		actor = actor,
		effectAsset = self.abilityDefine.effectDefines.defense
	}

	targets[actor] = data

	local tagEvents = self._tagEvents

	for index = 1, #tagEvents do
		context.handler:addEventCb(actor, tagEvents[index], self._refreshTarget, data)
	end

	self._refreshTarget(data)
end

function TacAbilityBlueprint_50057._refreshTarget(data)
	local actor = data.actor
	local active = actor.health:isAlive() and actor.tag:hasTag(TacGasAssetEnum.Tag.Burn) and actor.tag:hasTag(TacGasAssetEnum.Tag.Cold)

	if active then
		if not data.handle or not actor.effect:getEffectByHandle(data.handle) then
			local spec = actor.world.gameplayAbilitySystem:createEffectSpec(data.effectAsset, nil, data.effectAsset)

			data.handle = actor.effect:applyEffectSpecToSelf(spec)
		end
	elseif data.handle then
		actor.effect:removeEffect(data.handle)

		data.handle = nil
	end
end

return TacAbilityBlueprint_50057
