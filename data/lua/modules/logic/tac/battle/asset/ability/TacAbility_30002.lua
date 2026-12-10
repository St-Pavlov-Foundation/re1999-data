-- chunkname: @modules/logic/tac/battle/asset/ability/TacAbility_30002.lua

module("modules.logic.tac.battle.asset.ability.TacAbility_30002", package.seeall)

local TacAbility_30002 = class("TacAbility_30002", TacAbilityAsset)

function TacAbility_30002:ctor()
	TacAbility_30002.super.ctor(self)

	self.autoActivate = true
	self.blueprint = TacAbilityBlueprint_30002
	self.levelAsset = {
		{
			triggerRate = 0.35,
			blockValueByChessLevel = {
				1,
				2,
				3,
				4,
				5,
				6
			}
		}
	}
end

function TacAbility_30002:onCreateEffectSpecs(level, caster)
	local blockValues = self:getLevelAsset(level).blockValueByChessLevel
	local blockValue = blockValues[math.min(caster.data.level, #blockValues)]
	local blockSpec = caster.effect:createEffectSpec(41003, self)

	blockSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.BlockValue, blockValue)

	return {
		blockSpec
	}
end

return TacAbility_30002
