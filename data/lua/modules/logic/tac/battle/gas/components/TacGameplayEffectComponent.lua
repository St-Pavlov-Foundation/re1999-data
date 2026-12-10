-- chunkname: @modules/logic/tac/battle/gas/components/TacGameplayEffectComponent.lua

module("modules.logic.tac.battle.gas.components.TacGameplayEffectComponent", package.seeall)

local TacGameplayEffectComponent = class("TacGameplayEffectComponent", QComponent)

function TacGameplayEffectComponent:onInitData()
	self._effectsByHandle = {}
	self._effects = {}
	self._tickEffects = {}
	self._stackByTarget = {}
	self._stackBySource = {}
	self._nextEventTimeS = math.huge
	self._lockDepth = 0
	self._pendingRemoveCount = 0
end

function TacGameplayEffectComponent:getTimeS()
	return self.world.simulation.effectTimeS
end

function TacGameplayEffectComponent:tick()
	local dueTimeS = self:getTimeS() + TacActiveEffect.TimeToleranceS

	if dueTimeS < self._nextEventTimeS then
		return
	end

	local effects = self._tickEffects

	self:_lock()

	for index = 1, #effects do
		local effect = effects[index]

		if not effect.isPendingRemove and effect:advance(dueTimeS) then
			self:_deactivate(effect)
		end
	end

	self:_unlock()

	local nextEventTimeS = math.huge

	for index = 1, #effects do
		local effect = effects[index]

		if not effect.isPendingRemove and nextEventTimeS > effect.nextEventTimeS then
			nextEventTimeS = effect.nextEventTimeS
		end
	end

	self._nextEventTimeS = nextEventTimeS
end

function TacGameplayEffectComponent:onDisable()
	local pool = self.world.tacPoolMgr.activeEffectPool
	local effects = self._effects

	for index = #effects, 1, -1 do
		local effect = effects[index]

		effects[index] = nil

		if not effect.isPendingRemove then
			effect._skipTargetCleanup = true
		end

		pool:recycle(effect)
	end

	tabletool.clear(self._tickEffects)
	tabletool.clear(self._effectsByHandle)
	tabletool.clear(self._stackByTarget)
	tabletool.clear(self._stackBySource)

	self._nextEventTimeS = math.huge
	self._lockDepth = 0
	self._pendingRemoveCount = 0
end

function TacGameplayEffectComponent:onRelease()
	for i, v in ipairs(self._effects) do
		v:release()
	end

	self._effects = nil
	self._tickEffects = nil
	self._effectsByHandle = nil
	self._stackByTarget = nil
	self._stackBySource = nil
	self._nextEventTimeS = nil
	self._lockDepth = nil
	self._pendingRemoveCount = nil
end

function TacGameplayEffectComponent:createEffectSpec(effectId, data, durationS)
	local effectAsset = TacBattleConfig.instance:getEffectAsset(effectId)

	return self.world.gameplayAbilitySystem:createEffectSpec(effectAsset, self.parent, data, durationS)
end

function TacGameplayEffectComponent:applyEffectToSelf(effectId, data, stacks)
	local spec = self:createEffectSpec(effectId, data)

	return self:applyEffectSpecToSelf(spec, stacks)
end

function TacGameplayEffectComponent:applyEffectToTarget(effectId, target, data)
	local spec = self:createEffectSpec(effectId, data)

	return target.effect:applyEffectSpecToSelf(spec)
end

function TacGameplayEffectComponent:applyEffectSpecToTarget(spec, target)
	return target.effect:applyEffectSpecToSelf(spec)
end

function TacGameplayEffectComponent:applyEffectSpecToSelf(spec, stacks)
	if not self.parent.health:isAlive() then
		return
	end

	local asset = spec.effectAsset
	local tag = self.parent.tag

	if tag:hasTag(TacGasAssetEnum.Tag.Invincible) and TacTagComponent.matchesTagQuery(asset.grantedTags, TacGasAssetEnum.Tag.Negative) then
		return
	end

	self:_lock()

	local handle

	if asset.durationPolicy == TacGasAssetEnum.GameplayEffectDurationPolicy.Instant then
		if asset.removeEffectQuery then
			self:_forEachActiveEffect(self._removeEffectMatchingQuery, asset.removeEffectQuery)
		end

		self.world.gameplayAbilitySystem.effectExecutor:execute(spec, self.parent)
	else
		handle = self:_applyEffect(spec, stacks or 1)
	end

	self:_unlock()

	return handle
end

function TacGameplayEffectComponent:removeEffect(handle)
	local effect = self:getEffectByHandle(handle)

	if not effect then
		return false
	end

	self:_deactivate(effect)

	return true
end

function TacGameplayEffectComponent:removeEffectStacks(handle, stackCount)
	local effect = self:getEffectByHandle(handle)

	if not effect then
		return false
	end

	self:_lock()

	if effect:removeStacks(stackCount) == 0 then
		self:_deactivate(effect)
	end

	self:_unlock()

	return true
end

function TacGameplayEffectComponent:removeAllEffects()
	self:_forEachActiveEffect(self._deactivate)
end

function TacGameplayEffectComponent:_applyEffect(spec, stackCount)
	local asset = spec.effectAsset
	local effect = asset.stackingType ~= TacGasAssetEnum.GameplayEffectStackingType.None and self:_findStack(spec) or nil

	if effect then
		local stackLimit = asset.stackLimit

		if stackLimit and stackLimit < effect.stackCount + stackCount and (#asset.overflowEffects > 0 or asset.denyOverflowApplication) then
			if not self:_applyStackOverflow(effect, spec) then
				return
			end

			if effect.isPendingRemove or not self.parent.health:isAlive() then
				return
			end
		end

		effect:addStacks(spec, stackCount)
	else
		if asset.stackingType == TacGasAssetEnum.GameplayEffectStackingType.None then
			stackCount = 1
		elseif asset.stackLimit then
			stackCount = math.min(stackCount, asset.stackLimit)
		end

		local handle = self.world.gameplayAbilitySystem:generateEffectHandle()

		effect = self.world.tacPoolMgr.activeEffectPool:getWithoutEnable(nil, handle, spec, self.parent, stackCount)
		self._effectsByHandle[handle] = effect

		self:_registerStack(effect)
		table.insert(self._effects, effect)

		if effect.nextEventTimeS then
			table.insert(self._tickEffects, effect)
		end

		effect:enable()
	end

	if effect.isPendingRemove then
		return
	end

	local eventTimeS = effect.nextEventTimeS

	if eventTimeS and eventTimeS < self._nextEventTimeS then
		self._nextEventTimeS = eventTimeS
	end

	return effect.handle
end

function TacGameplayEffectComponent:_applyStackOverflow(effect, sourceSpec)
	local asset = sourceSpec.effectAsset

	if asset.denyOverflowApplication and asset.clearStackOnOverflow then
		self:_deactivate(effect)
	end

	for _, overflow in ipairs(asset.overflowEffects) do
		local overflowAsset = TacBattleConfig.instance:getEffectAsset(overflow.effectId)
		local overflowSpec = sourceSpec:createDerivedSpec(overflowAsset, overflow.durationS, self.world)

		self:applyEffectSpecToSelf(overflowSpec)
	end

	return not asset.denyOverflowApplication
end

function TacGameplayEffectComponent:_findStack(spec)
	local asset = spec.effectAsset
	local stackingType = asset.stackingType
	local effectKey = asset.effectId or asset

	if stackingType == TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget then
		return self._stackByTarget[effectKey]
	elseif stackingType == TacGasAssetEnum.GameplayEffectStackingType.AggregateBySource then
		local bySource = self._stackBySource[effectKey]

		if bySource then
			return bySource[spec.casterUid or false]
		end
	end
end

function TacGameplayEffectComponent:_registerStack(effect)
	local asset = effect.effectAsset
	local stackingType = asset.stackingType

	if stackingType == TacGasAssetEnum.GameplayEffectStackingType.None then
		return
	end

	local effectKey = asset.effectId or asset

	if stackingType == TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget then
		self._stackByTarget[effectKey] = effect
	elseif stackingType == TacGasAssetEnum.GameplayEffectStackingType.AggregateBySource then
		local bySource = self._stackBySource[effectKey]

		if not bySource then
			bySource = {}
			self._stackBySource[effectKey] = bySource
		end

		bySource[effect.spec.casterUid or false] = effect
	end
end

function TacGameplayEffectComponent:_unregisterStack(effect)
	local asset = effect.effectAsset
	local stackingType = asset.stackingType

	if stackingType == TacGasAssetEnum.GameplayEffectStackingType.None then
		return
	end

	local effectKey = asset.effectId or asset

	if stackingType == TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget then
		if self._stackByTarget[effectKey] == effect then
			self._stackByTarget[effectKey] = nil
		end
	elseif stackingType == TacGasAssetEnum.GameplayEffectStackingType.AggregateBySource then
		local bySource = self._stackBySource[effectKey]

		if bySource then
			local sourceKey = effect.spec and effect.spec.casterUid or false

			if bySource[sourceKey] == effect then
				bySource[sourceKey] = nil
			end
		end
	end
end

function TacGameplayEffectComponent:getEffectByHandle(handle)
	if handle and self._effectsByHandle then
		return self._effectsByHandle[handle]
	end
end

function TacGameplayEffectComponent:getEffectStackCount(handle)
	local effect = self:getEffectByHandle(handle)

	return effect and effect.stackCount or 0
end

function TacGameplayEffectComponent:getEffectByGrantedTag(tag)
	return self:_forEachActiveEffect(self._matchGrantedTag, tag)
end

function TacGameplayEffectComponent:_matchGrantedTag(effect, tag)
	for _, grantedTag in ipairs(effect.appliedTags) do
		if grantedTag == tag then
			return effect
		end
	end
end

function TacGameplayEffectComponent:updateSetByCallerMagnitude(handle, dataTag, value)
	local effect = self:getEffectByHandle(handle)

	if not effect then
		return
	end

	self:_lock()
	effect:setSetByCallerMagnitude(dataTag, value)
	self:_unlock()
end

function TacGameplayEffectComponent:updateSetByCallerMagnitudes(handle, magnitudes)
	local effect = self:getEffectByHandle(handle)

	if not effect then
		return
	end

	self:_lock()
	effect:setSetByCallerMagnitudes(magnitudes)
	self:_unlock()
end

function TacGameplayEffectComponent:_removeEffectMatchingQuery(effect, query)
	if TacTagComponent.matchesTagQuery(effect.effectAsset.grantedTags, query.grantedTag, query.excludedGrantedTag) then
		self:_deactivate(effect)
	end
end

function TacGameplayEffectComponent:_deactivate(effect)
	if effect.isPendingRemove then
		return
	end

	self:_lock()

	effect.isPendingRemove = true
	self._pendingRemoveCount = self._pendingRemoveCount + 1
	self._effectsByHandle[effect.handle] = nil

	self:_unregisterStack(effect)
	effect:disable()
	self:_unlock()
end

function TacGameplayEffectComponent:_forEachActiveEffect(callback, ...)
	self:_lock()

	local result
	local effectCount = #self._effects

	for index = 1, effectCount do
		local effect = self._effects[index]

		if not effect.isPendingRemove then
			result = callback(self, effect, ...)

			if result ~= nil then
				break
			end
		end
	end

	self:_unlock()

	return result
end

function TacGameplayEffectComponent:_lock()
	self._lockDepth = self._lockDepth + 1
end

function TacGameplayEffectComponent:_unlock()
	self._lockDepth = self._lockDepth - 1

	if self._lockDepth == 0 and self._pendingRemoveCount > 0 then
		self:_flush()
	end
end

function TacGameplayEffectComponent:_removePendingEffects(effects, pool)
	local writeIndex = 1

	for readIndex = 1, #effects do
		local effect = effects[readIndex]

		if effect.isPendingRemove then
			if pool then
				pool:recycle(effect)
			end
		else
			effects[writeIndex] = effect
			writeIndex = writeIndex + 1
		end
	end

	for index = writeIndex, #effects do
		effects[index] = nil
	end
end

function TacGameplayEffectComponent:_flush()
	self:_removePendingEffects(self._tickEffects)
	self:_removePendingEffects(self._effects, self.world.tacPoolMgr.activeEffectPool)

	self._pendingRemoveCount = 0
end

return TacGameplayEffectComponent
