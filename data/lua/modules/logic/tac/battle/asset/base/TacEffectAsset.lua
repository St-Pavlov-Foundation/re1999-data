-- chunkname: @modules/logic/tac/battle/asset/base/TacEffectAsset.lua

module("modules.logic.tac.battle.asset.base.TacEffectAsset", package.seeall)

local TacEffectAsset = class("TacEffectAsset")

function TacEffectAsset:ctor(...)
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Instant
	self.duration = 0
	self.settleIntervalS = 0
	self.periodPhaseSpreadS = 0
	self.executeOnApplication = false
	self.resetDurationOnRefresh = true
	self.resetPeriodOnRefresh = true
	self.stackingType = TacGasAssetEnum.GameplayEffectStackingType.None
	self.stackLimit = nil
	self.overflowEffects = {}
	self.denyOverflowApplication = false
	self.clearStackOnOverflow = false
	self.assetTags = {}
	self.grantedTags = {}
	self.removeEffectQuery = nil
	self.modifiers = {}
	self.executions = nil
	self.cues = nil

	self:onInit(...)
	self:validate()
end

function TacEffectAsset:onInit(...)
	return
end

function TacEffectAsset:validate()
	local durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy
	local stackingType = TacGasAssetEnum.GameplayEffectStackingType

	if #self.overflowEffects > 0 or self.denyOverflowApplication or self.clearStackOnOverflow then
		assert(self.durationPolicy ~= durationPolicy.Instant and self.stackingType ~= stackingType.None, "仅持续叠层Effect支持Overflow")
		assert(self.stackLimit and self.stackLimit > 0 and self.stackLimit % 1 == 0, "Overflow需要正整数叠层上限")
		assert(not self.clearStackOnOverflow or self.denyOverflowApplication, "清空溢出叠层需要拒绝本次施加")

		for _, overflow in ipairs(self.overflowEffects) do
			assert(type(overflow.effectId) == "number", "Overflow必须配置effectId")
			assert(not overflow.durationS or overflow.durationS >= 0, "Overflow持续时间不能为负数")
		end
	end

	if self.removeEffectQuery then
		assert(self.durationPolicy == durationPolicy.Instant, "仅Instant Effect支持移除其他效果")
		assert(self.removeEffectQuery.grantedTag, "移除效果查询必须配置匹配标签")
	end

	if self.durationPolicy == durationPolicy.Instant then
		assert(self.duration == 0, "Instant Effect不能配置持续时间")
		assert(self.settleIntervalS == 0, "Instant Effect不能配置周期结算")
		assert(not self.executeOnApplication, "Instant Effect不能配置周期应用结算")
		assert(#self.grantedTags == 0, "Instant Effect不能授予持续Tag")
		assert(self.stackingType == stackingType.None, "Instant Effect不能配置叠层")

		for _, modifierInfo in ipairs(self.modifiers) do
			local modifierType = modifierInfo.modifierType

			assert(modifierType ~= TacGasAssetEnum.AttributeModifierType.BasePercent and modifierType ~= TacGasAssetEnum.AttributeModifierType.BaseFixed, "Instant Effect不能配置基础层Modifier")
		end
	else
		if self.durationPolicy == durationPolicy.Infinite then
			assert(self.duration == 0, "Infinite Effect不能配置持续时间")
		end

		if self.settleIntervalS > 0 then
			assert(self.executions and #self.executions > 0, "周期Effect必须配置Execution")
		else
			assert(not self.executions or #self.executions == 0, "非周期Active Effect不能配置Execution，持续属性公式应配置在Modifier中")
		end
	end

	if self.stackingType == stackingType.None then
		assert(self.stackLimit == nil or self.stackLimit == 1, "不叠层的Effect StackLimit必须为1或不配置")
	end

	for _, modifierInfo in ipairs(self.modifiers) do
		modifierInfo:validate()
	end
end

function TacEffectAsset:getDuration(spec, target)
	return self.duration
end

return TacEffectAsset
