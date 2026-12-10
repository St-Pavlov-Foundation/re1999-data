-- chunkname: @modules/logic/tac/battle/gas/execution/TacEffectExecutor.lua

module("modules.logic.tac.battle.gas.execution.TacEffectExecutor", package.seeall)

local TacEffectExecutor = class("TacEffectExecutor")

function TacEffectExecutor:ctor()
	self._output = TacExecutionOutput.New()
end

function TacEffectExecutor:execute(spec, target)
	if not target.health:isAlive() then
		return
	end

	local asset = spec.effectAsset
	local hasExecutions = asset.executions and #asset.executions > 0
	local hasInstantModifiers = asset.durationPolicy == TacGasAssetEnum.GameplayEffectDurationPolicy.Instant and #asset.modifiers > 0
	local isBlocked = false

	if hasExecutions or hasInstantModifiers then
		local output = self._output
		local frameStart = output:beginFrame()

		self:_calculate(spec, target, output, hasExecutions, hasInstantModifiers)

		isBlocked = self:_settle(spec, target, output, frameStart + 1, output:getCount())

		output:endFrame(frameStart)
	end

	if spec.cues and not isBlocked then
		target.cue:playEffectCues(spec.cues, TacBattleAssetEnum.EffectCueType.Executed)
	end
end

function TacEffectExecutor:_calculate(spec, target, output, hasExecutions, hasInstantModifiers)
	local asset = spec.effectAsset

	if hasExecutions then
		local abilitySystem = target.world.gameplayAbilitySystem

		for _, calculationType in ipairs(asset.executions) do
			output:beginBatch()
			abilitySystem:getCalculation(calculationType):calculate(spec, target, output)
		end
	end

	if hasInstantModifiers then
		output:beginBatch()

		for _, modifierInfo in ipairs(asset.modifiers) do
			local magnitude = modifierInfo:calculateMagnitude(spec, target)

			if magnitude ~= nil then
				output:addAttributeModifier(modifierInfo.attribute, modifierInfo.modifierType, magnitude)
			end
		end
	end
end

function TacEffectExecutor:_settle(spec, target, output, first, last)
	local operationType = TacGasAssetEnum.GameplayEffectOperationType
	local operations = output.operations
	local isBlocked = false
	local index = first

	while index <= last and target.health:isAlive() do
		local operation = operations[index]
		local type = operation.operationType

		if type == operationType.Damage or type == operationType.Nightmare then
			if target.healthSet:applyDamage(operation, spec.casterUid, spec.casterCampId, spec.casterChessType, spec.tags, spec.effectAsset) then
				isBlocked = true
			end
		elseif type == operationType.Heal then
			target.healthSet:applyHeal(operation.value, spec.casterUid, spec.casterCampId, spec.casterChessType)
		elseif type == operationType.ModifyAttribute then
			local batchEnd = output:getAttributeBatchEnd(index, last)

			target.attr:applyBaseModifiers(operations, index, batchEnd)

			index = batchEnd
		end

		index = index + 1
	end

	return isBlocked
end

return TacEffectExecutor
