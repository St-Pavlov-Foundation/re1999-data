-- chunkname: @modules/logic/tac/battle/gas/effect/TacGameplayEffectSpec.lua

module("modules.logic.tac.battle.gas.effect.TacGameplayEffectSpec", package.seeall)

local TacGameplayEffectSpec = class("TacGameplayEffectSpec", QObject)

function TacGameplayEffectSpec:onInitData()
	self._setByCallerMagnitudes = {}
	self._sourceAttributeSnapshots = {}
	self._referenceCount = 0
	self.tags = {}
end

function TacGameplayEffectSpec:onSetData(effectAsset, caster, data, durationS)
	self.effectAsset = effectAsset

	self:setSource(caster, data)

	self.cues = effectAsset.cues
	self._durationS = durationS

	tabletool.clear(self._setByCallerMagnitudes)
	tabletool.clear(self._sourceAttributeSnapshots)
end

function TacGameplayEffectSpec:onEnable()
	self:_updateRecycleState()
end

function TacGameplayEffectSpec:onDisable()
	self.effectAsset = nil
	self.casterUid = nil
	self.casterCampId = nil
	self.casterChessType = nil
	self.data = nil
	self.cues = nil
	self._durationS = nil

	tabletool.clear(self.tags)
	tabletool.clear(self._setByCallerMagnitudes)
	tabletool.clear(self._sourceAttributeSnapshots)
end

function TacGameplayEffectSpec:onRelease()
	self._setByCallerMagnitudes = nil
	self._sourceAttributeSnapshots = nil
	self.tags = nil
end

function TacGameplayEffectSpec:setSource(caster, data)
	self.casterUid = caster and caster.data.uid
	self.casterCampId = caster and caster.data.campId
	self.casterChessType = caster and caster.data.chessType
	self.data = data

	tabletool.clear(self.tags)
end

function TacGameplayEffectSpec:copySource(originalSpec)
	self.casterUid = originalSpec.casterUid
	self.casterCampId = originalSpec.casterCampId
	self.casterChessType = originalSpec.casterChessType
	self.data = originalSpec.data

	tabletool.clear(self.tags)

	for tag, value in pairs(originalSpec.tags) do
		self.tags[tag] = value
	end
end

function TacGameplayEffectSpec:captureSourceAttributes(world)
	tabletool.clear(self._sourceAttributeSnapshots)

	local caster = world.actorMgr:getActor(self.casterUid)

	if not caster then
		logError("捕获Effect来源属性失败，施法者不存在: " .. tostring(self.casterUid))

		return
	end

	local dependencies = world.gameplayAbilitySystem:getSourceAttributeDependencies(self.effectAsset)

	for _, attributeName in ipairs(dependencies) do
		self._sourceAttributeSnapshots[attributeName] = caster.attr:getValue(attributeName)
	end
end

function TacGameplayEffectSpec:getSourceAttributeValue(attributeName)
	return self._sourceAttributeSnapshots[attributeName]
end

function TacGameplayEffectSpec:copySetByCallerMagnitudes(originalSpec)
	tabletool.clear(self._setByCallerMagnitudes)

	for dataTag, value in pairs(originalSpec._setByCallerMagnitudes) do
		self._setByCallerMagnitudes[dataTag] = value
	end
end

function TacGameplayEffectSpec:setSetByCallerMagnitude(dataTag, value)
	self._setByCallerMagnitudes[dataTag] = value
end

function TacGameplayEffectSpec:getSetByCallerMagnitude(dataTag)
	local value = self._setByCallerMagnitudes[dataTag]

	if value == nil then
		error("Effect Spec缺少SetByCaller数值: " .. tostring(dataTag))
	end

	return value
end

function TacGameplayEffectSpec:getSetByCallerMagnitudeOrDefault(dataTag, defaultValue)
	local value = self._setByCallerMagnitudes[dataTag]

	if value == nil then
		return defaultValue
	end

	return value
end

function TacGameplayEffectSpec:clone()
	local spec

	if self.world then
		spec = self.world.tacPoolMgr.effectSpecPool:getWithoutEnable(nil, self.effectAsset, nil, nil, self._durationS)
	else
		spec = TacGameplayEffectSpec.New()

		spec:init(false)
		spec:setData(self.effectAsset, nil, nil, self._durationS)
	end

	spec:copySource(self)

	spec.cues = self.cues

	for attributeName, value in pairs(self._sourceAttributeSnapshots) do
		spec._sourceAttributeSnapshots[attributeName] = value
	end

	spec:copySetByCallerMagnitudes(self)
	spec:enable()

	return spec
end

function TacGameplayEffectSpec:createDerivedSpec(effectAsset, durationS, world)
	local spec = world.gameplayAbilitySystem:createEffectSpec(effectAsset, nil, nil, durationS)

	spec:copySource(self)
	spec:copySetByCallerMagnitudes(self)
	spec:captureSourceAttributes(world)

	return spec
end

function TacGameplayEffectSpec:setDuration(durationS)
	self._durationS = durationS
end

function TacGameplayEffectSpec:getDuration(target)
	return self._durationS or self.effectAsset:getDuration(self, target)
end

function TacGameplayEffectSpec:canStackWith(other)
	local effectAsset = self.effectAsset
	local otherEffectAsset = other.effectAsset

	if effectAsset ~= otherEffectAsset and (not effectAsset.effectId or effectAsset.effectId ~= otherEffectAsset.effectId) then
		return false
	end

	local stackingType = effectAsset.stackingType

	if stackingType == TacGasAssetEnum.GameplayEffectStackingType.AggregateBySource then
		return self.casterUid == other.casterUid
	end

	return stackingType == TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget
end

function TacGameplayEffectSpec:isUniqueReference()
	return self._referenceCount == 1
end

function TacGameplayEffectSpec:addReference()
	self._referenceCount = self._referenceCount + 1

	self:_updateRecycleState()
end

function TacGameplayEffectSpec:removeReference()
	assert(self._referenceCount > 0, "Effect Spec重复释放引用")

	self._referenceCount = self._referenceCount - 1

	self:_updateRecycleState()
end

function TacGameplayEffectSpec:_updateRecycleState()
	if not self.world then
		return
	end

	if self._referenceCount == 0 then
		self.world.gameplayAbilitySystem:addEffectSpecRecycle(self)
	else
		self.world.gameplayAbilitySystem:removeEffectSpecRecycle(self)
	end
end

return TacGameplayEffectSpec
