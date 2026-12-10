-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_50060.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_50060", package.seeall)

local TacAbility_50060 = class("TacAbility_50060", TacAbilityAsset)

function TacAbility_50060:ctor(...)
	TacAbility_50060.super.ctor(self, ...)

	self.assetTags = {
		TacGasAssetEnum.Tag.WarlockNegativeDamageAbility
	}
	self.levelAsset = {
		{
			damageBonusPerState = 0.35
		}
	}
end

function TacAbility_50060:onPrepareDamageSpec(effectSpec, level)
	effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.DamageBonusPerNegativeState, self:getLevelAsset(level).damageBonusPerState)
end

return TacAbility_50060
