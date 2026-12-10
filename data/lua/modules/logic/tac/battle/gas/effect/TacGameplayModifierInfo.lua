-- chunkname: @modules/logic/tac/battle/gas/effect/TacGameplayModifierInfo.lua

module("modules.logic.tac.battle.gas.effect.TacGameplayModifierInfo", package.seeall)

local TacGameplayModifierInfo = class("TacGameplayModifierInfo")

function TacGameplayModifierInfo:ctor(data)
	self.attribute = data.attribute
	self.modifierType = data.modifierType
	self.magnitudeType = data.magnitudeType or TacGasAssetEnum.ModifierMagnitudeType.Constant
	self.value = data.value
	self.passTag = data.passTag
	self.calculation = data.calculation
	self.coefficient = data.coefficient or 1
end

function TacGameplayModifierInfo:validate()
	local attributeConfig = TacBattleConfig.instance:getAttributeConfig(self.attribute)

	assert(not attributeConfig.isDirect, "这个属性禁止modifier，attribute: " .. tostring(self.attribute))

	if attributeConfig.isFixed then
		assert(self.modifierType == TacGasAssetEnum.AttributeModifierType.Fixed or self.modifierType == TacGasAssetEnum.AttributeModifierType.BaseFixed, "这个属性只支持固定值modifier，attribute: " .. tostring(self.attribute))
	end

	local magnitudeType = TacGasAssetEnum.ModifierMagnitudeType

	if self.magnitudeType == magnitudeType.Constant then
		assert(self.value ~= nil and not self.passTag and not self.calculation, "常量Modifier必须配置value，不能配置passTag或calculation")
	elseif self.magnitudeType == magnitudeType.SetByCaller then
		assert(self.passTag and not self.calculation, "SetByCaller Modifier必须配置passTag，不能配置calculation")
	elseif self.magnitudeType == magnitudeType.Calculation then
		assert(self.calculation and not self.passTag and self.value == nil, "公式Modifier必须配置calculation，不能配置passTag或value")
	end
end

function TacGameplayModifierInfo:calculateMagnitude(spec, target)
	local magnitudeType = TacGasAssetEnum.ModifierMagnitudeType

	if self.magnitudeType == magnitudeType.Calculation then
		local calculation = target.world.gameplayAbilitySystem:getCalculation(self.calculation)

		return calculation:calculateMagnitude(spec, target) * self.coefficient
	elseif self.magnitudeType == magnitudeType.SetByCaller then
		local value = spec:getSetByCallerMagnitudeOrDefault(self.passTag)

		if value ~= nil then
			return value * self.coefficient
		end
	end

	return self.value
end

return TacGameplayModifierInfo
