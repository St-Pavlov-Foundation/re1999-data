-- chunkname: @modules/logic/tac/battle/gas/execution/TacExecutionOutput.lua

module("modules.logic.tac.battle.gas.execution.TacExecutionOutput", package.seeall)

local TacExecutionOutput = class("TacExecutionOutput")

function TacExecutionOutput:ctor()
	self.operations = {}
	self._count = 0
	self._batch = 0
end

function TacExecutionOutput:beginFrame()
	return self._count
end

function TacExecutionOutput:getCount()
	return self._count
end

function TacExecutionOutput:endFrame(frameStart)
	self._count = frameStart
end

function TacExecutionOutput:beginBatch()
	self._batch = self._batch + 1
end

function TacExecutionOutput:addDamage(value, blockedDamage, rawDamage)
	assert(value >= 0, "伤害计算结果必须大于等于0")

	local operation = self:_push(TacGasAssetEnum.GameplayEffectOperationType.Damage, value)

	operation.blockedDamage = blockedDamage
	operation.rawDamage = rawDamage
end

function TacExecutionOutput:addHeal(value)
	assert(value >= 0, "治疗计算结果必须大于等于0")
	self:_push(TacGasAssetEnum.GameplayEffectOperationType.Heal, value)
end

function TacExecutionOutput:addNightmare(value)
	assert(value >= 0, "噩梦扣血计算结果必须大于等于0")

	local operation = self:_push(TacGasAssetEnum.GameplayEffectOperationType.Nightmare, value)

	operation.blockedDamage = 0
	operation.rawDamage = value
end

function TacExecutionOutput:addAttributeModifier(attribute, modifierType, value)
	local operation = self:_push(TacGasAssetEnum.GameplayEffectOperationType.ModifyAttribute, value)

	operation.attribute = attribute
	operation.modifierType = modifierType
end

function TacExecutionOutput:getAttributeBatchEnd(index, last)
	local operations = self.operations
	local batch = operations[index].batch
	local modifyAttribute = TacGasAssetEnum.GameplayEffectOperationType.ModifyAttribute

	while index < last do
		local nextOperation = operations[index + 1]

		if nextOperation.batch ~= batch or nextOperation.operationType ~= modifyAttribute then
			break
		end

		index = index + 1
	end

	return index
end

function TacExecutionOutput:_push(operationType, value)
	local count = self._count + 1

	self._count = count

	local operation = self.operations[count]

	if not operation then
		operation = {
			operationType = 0,
			blockedDamage = 0,
			rawDamage = 0,
			modifierType = 0,
			value = 0,
			batch = 0,
			attribute = 0
		}
		self.operations[count] = operation
	end

	operation.operationType = operationType
	operation.value = value
	operation.batch = self._batch

	return operation
end

return TacExecutionOutput
