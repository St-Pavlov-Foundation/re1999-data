-- chunkname: @modules/logic/tac/battle/system/TacGameplayAbilitySystem.lua

module("modules.logic.tac.battle.system.TacGameplayAbilitySystem", package.seeall)

local TacGameplayAbilitySystem = class("TacGameplayAbilitySystem", QComponent)

function TacGameplayAbilitySystem:onInitData()
	self._calculations = {}
	self._effectSourceAttributeDependencies = {}
	self._effectSpecRecycleDict = {}
	self._lastEffectHandle = 0
	self.effectExecutor = TacEffectExecutor.New()
end

function TacGameplayAbilitySystem:onDisable()
	self:tickEffectSpecRecycle()
end

function TacGameplayAbilitySystem:onRelease()
	self._calculations = nil
	self._effectSourceAttributeDependencies = nil
	self._effectSpecRecycleDict = nil
	self._lastEffectHandle = nil
	self.effectExecutor = nil
end

function TacGameplayAbilitySystem:getCalculation(calculationType)
	local calculation = self._calculations[calculationType]

	if not calculation then
		calculation = calculationType.New()
		self._calculations[calculationType] = calculation
	end

	return calculation
end

function TacGameplayAbilitySystem:getSourceAttributeDependencies(effectAsset)
	local dependencies = self._effectSourceAttributeDependencies[effectAsset]

	if not dependencies then
		dependencies = self:_buildSourceAttributeDependencies(effectAsset)
		self._effectSourceAttributeDependencies[effectAsset] = dependencies
	end

	return dependencies
end

function TacGameplayAbilitySystem:_buildSourceAttributeDependencies(effectAsset)
	local dependencies = {}

	for _, modifierInfo in ipairs(effectAsset.modifiers) do
		if modifierInfo.magnitudeType == TacGasAssetEnum.ModifierMagnitudeType.Calculation then
			self:_appendCalculationDependencies(modifierInfo.calculation, dependencies)
		end
	end

	if effectAsset.executions then
		for _, calculationType in ipairs(effectAsset.executions) do
			self:_appendCalculationDependencies(calculationType, dependencies)
		end
	end

	return dependencies
end

function TacGameplayAbilitySystem:_appendCalculationDependencies(calculationType, dependencies)
	local calculation = self:getCalculation(calculationType)

	for _, attributeName in ipairs(calculation:getSourceAttributeDependencies()) do
		if not tabletool.indexOf(dependencies, attributeName) then
			dependencies[#dependencies + 1] = attributeName
		end
	end
end

function TacGameplayAbilitySystem:generateEffectHandle()
	self._lastEffectHandle = self._lastEffectHandle + 1

	return self._lastEffectHandle
end

function TacGameplayAbilitySystem:createEffectSpec(effectAsset, caster, data, durationS)
	return self.world.tacPoolMgr.effectSpecPool:get(nil, effectAsset, caster, data, durationS)
end

function TacGameplayAbilitySystem:addEffectSpecRecycle(spec)
	self._effectSpecRecycleDict[spec] = true
end

function TacGameplayAbilitySystem:removeEffectSpecRecycle(spec)
	self._effectSpecRecycleDict[spec] = nil
end

function TacGameplayAbilitySystem:tickEffectSpecRecycle()
	local specs = self._effectSpecRecycleDict

	for spec in pairs(specs) do
		specs[spec] = nil

		self.world.tacPoolMgr.effectSpecPool:recycle(spec)
	end
end

return TacGameplayAbilitySystem
