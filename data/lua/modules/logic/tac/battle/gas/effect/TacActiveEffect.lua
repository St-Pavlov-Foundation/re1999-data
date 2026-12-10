-- chunkname: @modules/logic/tac/battle/gas/effect/TacActiveEffect.lua

module("modules.logic.tac.battle.gas.effect.TacActiveEffect", package.seeall)

local TacActiveEffect = class("TacActiveEffect", QObject)

TacActiveEffect.TimeToleranceS = 1e-07

function TacActiveEffect:onInitData()
	self.appliedTags = {}
	self._attachedCueTypes = {}
	self._modifierMagnitudes = {}
	self.modifierHandles = {}
end

function TacActiveEffect:onSetData(handle, spec, target, stackCount)
	self.handle = handle
	self.spec = spec

	self.spec:addReference()

	self.effectAsset = self.spec.effectAsset
	self._isDuration = self.effectAsset.durationPolicy == TacGasAssetEnum.GameplayEffectDurationPolicy.Duration
	self._settleIntervalS = self.effectAsset.settleIntervalS
	self._target = target
	self.isPendingRemove = false
	self._skipTargetCleanup = nil
	self.stackCount = stackCount
	self._expireTimeS = nil
	self._nextSettleTimeS = nil
	self.nextEventTimeS = nil

	self:_resetDuration()
	self:_resetPeriod()
	self:_refreshNextEventTime()
	self:_calculateModifierMagnitudes()
end

function TacActiveEffect:onEnable()
	self:_applyModifiers()

	if self.isPendingRemove then
		return
	end

	local grantedTags = self.effectAsset.grantedTags

	if #grantedTags > 0 then
		for _, tag in ipairs(grantedTags) do
			table.insert(self.appliedTags, tag)
		end

		self._target.tag:addTags(self.appliedTags)

		if self.isPendingRemove then
			return
		end
	end

	self._target.cue:attachEffectCues(self.spec, self._attachedCueTypes)
	self._target.cue:playEffectCues(self.spec.cues, TacBattleAssetEnum.EffectCueType.OnActive)

	if self.effectAsset.executeOnApplication then
		self.world.gameplayAbilitySystem.effectExecutor:execute(self.spec, self._target)
	end
end

function TacActiveEffect:onUnregister()
	self.spec:removeReference()

	self.spec = nil
end

function TacActiveEffect:onDisable()
	if not self._skipTargetCleanup then
		self._target.cue:removeEffectCues(self._attachedCueTypes)
		self._target.attr:removeModifiers(self.modifierHandles, #self.effectAsset.modifiers)

		if #self.appliedTags > 0 then
			self._target.tag:removeTags(self.appliedTags)
		end
	else
		tabletool.clear(self.modifierHandles)
	end

	tabletool.clear(self._attachedCueTypes)
	tabletool.clear(self._modifierMagnitudes)
	tabletool.clear(self.appliedTags)

	self._skipTargetCleanup = nil
	self.handle = nil
	self.effectAsset = nil
	self._isDuration = nil
	self._settleIntervalS = nil
	self._expireTimeS = nil
	self._nextSettleTimeS = nil
	self.nextEventTimeS = nil
	self._target = nil
end

function TacActiveEffect:onRelease()
	self.appliedTags = nil
	self._attachedCueTypes = nil
	self._modifierMagnitudes = nil
	self.modifierHandles = nil
end

function TacActiveEffect:advance(dueTimeS)
	if dueTimeS < self.nextEventTimeS then
		return false
	end

	local intervalS = self._settleIntervalS

	if intervalS > 0 then
		local target = self._target

		while true do
			local expireTimeS = self._expireTimeS
			local limitS = dueTimeS

			if expireTimeS and expireTimeS <= dueTimeS then
				limitS = expireTimeS + TacActiveEffect.TimeToleranceS
			end

			local settleTimeS = self._nextSettleTimeS

			if limitS < settleTimeS then
				break
			end

			self._nextSettleTimeS = settleTimeS + intervalS

			self.world.gameplayAbilitySystem.effectExecutor:execute(self.spec, target)

			if self.isPendingRemove then
				return false
			end
		end
	end

	self:_refreshNextEventTime()

	local expireTimeS = self._expireTimeS

	return expireTimeS ~= nil and expireTimeS <= dueTimeS
end

function TacActiveEffect:_resetDuration()
	if self._isDuration then
		local expireTimeS = self._target.effect:getTimeS() + self.spec:getDuration(self._target)

		self._expireTimeS = self._expireTimeS and math.max(self._expireTimeS, expireTimeS) or expireTimeS
	end
end

function TacActiveEffect:_resetPeriod()
	if self._settleIntervalS > 0 then
		local firstIntervalS = self._settleIntervalS
		local spreadS = self.effectAsset.periodPhaseSpreadS

		if spreadS and spreadS > 0 then
			local clampedSpread = math.min(spreadS, firstIntervalS * 0.5)
			local uid = self._target.data and self._target.data.uid or 0

			firstIntervalS = firstIntervalS - uid % 6 / 6 * clampedSpread
		end

		self._nextSettleTimeS = self._target.effect:getTimeS() + firstIntervalS
	end
end

function TacActiveEffect:_refreshNextEventTime()
	local expireTimeS, settleTimeS = self._expireTimeS, self._nextSettleTimeS

	if settleTimeS and (not expireTimeS or settleTimeS < expireTimeS) then
		self.nextEventTimeS = settleTimeS
	else
		self.nextEventTimeS = expireTimeS
	end
end

function TacActiveEffect:getRemainingS()
	local expireTimeS = self._expireTimeS

	return expireTimeS and math.max(0, expireTimeS - self._target.effect:getTimeS())
end

function TacActiveEffect:addStacks(spec, stackCount)
	self.stackCount = self.stackCount + stackCount

	if self.effectAsset.stackLimit then
		self.stackCount = math.min(self.stackCount, self.effectAsset.stackLimit)
	end

	local oldSpec = self.spec

	self.spec = spec

	self.spec:addReference()
	oldSpec:removeReference()
	self:_calculateModifierMagnitudes()

	if self.effectAsset.resetDurationOnRefresh ~= false then
		self:_resetDuration()
	end

	if self.effectAsset.resetPeriodOnRefresh ~= false then
		self:_resetPeriod()
	end

	self:_refreshNextEventTime()
	self:_applyModifiers()

	if not self.isPendingRemove then
		self._target.cue:playEffectCues(self.spec.cues, TacBattleAssetEnum.EffectCueType.OnActive)
	end
end

function TacActiveEffect:removeStacks(stackCount)
	local remainingCount = math.max(0, self.stackCount - stackCount)

	self.stackCount = remainingCount

	if remainingCount > 0 then
		self:_applyModifiers()
	end

	return remainingCount
end

function TacActiveEffect:setSetByCallerMagnitude(dataTag, value)
	self.spec:setSetByCallerMagnitude(dataTag, value)
	self:_calculateModifierMagnitudes()
	self:_applyModifiers()
end

function TacActiveEffect:setSetByCallerMagnitudes(magnitudes)
	local spec = self.spec

	for dataTag, value in pairs(magnitudes) do
		spec:setSetByCallerMagnitude(dataTag, value)
	end

	self:_calculateModifierMagnitudes()
	self:_applyModifiers()
end

function TacActiveEffect:_calculateModifierMagnitudes()
	for index, modifierInfo in ipairs(self.effectAsset.modifiers) do
		self._modifierMagnitudes[index] = modifierInfo:calculateMagnitude(self.spec, self._target)
	end
end

function TacActiveEffect:_applyModifiers()
	self._target.attr:applyModifiers(self.effectAsset.modifiers, self._modifierMagnitudes, self.stackCount, self.modifierHandles)
end

return TacActiveEffect
