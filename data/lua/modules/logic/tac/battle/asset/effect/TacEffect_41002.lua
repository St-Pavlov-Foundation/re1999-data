-- chunkname: @modules/logic/tac/battle/asset/effect/TacEffect_41002.lua

module("modules.logic.tac.battle.asset.effect.TacEffect_41002", package.seeall)

local TacEffect_41002 = class("TacEffect_41002", TacEffectAsset)

function TacEffect_41002:onInit()
	self.durationPolicy = TacGasAssetEnum.GameplayEffectDurationPolicy.Duration
	self.grantedTags = {
		TacGasAssetEnum.Tag.DeathProtection
	}
	self.stackingType = TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget
	self.stackLimit = 1
	self.cues = {
		TacBattleAssetEnum.CueType.TjmjSkill2
	}
end

return TacEffect_41002
