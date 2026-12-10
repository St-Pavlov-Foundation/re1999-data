-- chunkname: @modules/logic/tac/battle/system/bridge/TacBattleBridgeData.lua

module("modules.logic.tac.battle.system.bridge.TacBattleBridgeData", package.seeall)

local TacBattleBridgeData = class("TacBattleBridgeData")

function TacBattleBridgeData:init(campId, target, chessType)
	self.campId = campId
	self.chessType = chessType
	self.target = target
	self.applyType = TacBattleEnum.BridgeApplyType.Effect
	self.shieldRate = nil
	self.tags = {}
	self.effectSpecs = {}
	self.abilities = {}
	self.sourceType = nil
	self.sourceConfig = nil
end

function TacBattleBridgeData:setSource(sourceType, sourceConfig)
	self.sourceType = sourceType
	self.sourceConfig = sourceConfig
end

function TacBattleBridgeData:initEffect(campId, target, chessType, effect, applyType)
	self:init(campId, target, chessType)

	self.applyType = applyType

	if applyType == TacBattleEnum.BridgeApplyType.EffectByTargetCount then
		assert(effect.stackingType == TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget, "按目标数量施加的Effect必须在构造时配置按目标叠层")
	end

	self:addEffect(effect)
end

function TacBattleBridgeData:initShield(campId, target, chessType, shieldRate)
	self:init(campId, target, chessType)

	self.applyType = TacBattleEnum.BridgeApplyType.MaxHpShield
	self.shieldRate = shieldRate
end

function TacBattleBridgeData:initLeaderAbility(campId, abilityId, level)
	self:init(campId, TacBattleAssetEnum.BridgeTarget.Leader)

	self.applyType = TacBattleEnum.BridgeApplyType.LeaderAbility

	table.insert(self.abilities, {
		id = abilityId,
		level = level
	})
end

function TacBattleBridgeData:initTalent(campId, talent)
	self:init(campId, TacBattleAssetEnum.BridgeTarget.ChessType, talent.troopId)
	self:setSource(TacEnum.AttributeSourceType.Talent)

	local modifiers = {}

	for _, slot in ipairs(talent.slots) do
		local attributeConfig = TacBattleConfig.instance:getAttributeConfig(slot.talentType)
		local value = slot.value / 100000
		local modifierType = TacGasAssetEnum.AttributeModifierType.Percent

		if attributeConfig.isFixed then
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed
		end

		table.insert(modifiers, TacGameplayModifierInfo.New({
			attribute = slot.talentType,
			value = value,
			modifierType = modifierType
		}))
	end

	if #modifiers > 0 then
		self:addEffect(TacAttributeEffectAsset.New(modifiers), talent)
	end
end

function TacBattleBridgeData:addEffect(asset, data)
	assert(asset.durationPolicy ~= TacGasAssetEnum.GameplayEffectDurationPolicy.Instant, "外部增益不支持Instant Effect")
	assert(asset.stackingType ~= TacGasAssetEnum.GameplayEffectStackingType.AggregateBySource, "外部增益不支持按来源叠层")

	local spec = TacGameplayEffectSpec.New()

	spec:enableWithData(asset, nil, data)
	table.insert(self.effectSpecs, spec)
end

return TacBattleBridgeData
