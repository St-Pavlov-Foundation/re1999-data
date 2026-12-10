-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50072.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50072", package.seeall)

local TacPveTech_50072 = class("TacPveTech_50072")

function TacPveTech_50072:ctor()
	local effect = TacAttributeEffectAsset.New({
		TacGameplayModifierInfo.New({
			value = 0.15,
			attribute = TacGasAssetEnum.Attribute.Size,
			modifierType = TacGasAssetEnum.AttributeModifierType.Percent
		})
	}, nil, nil, {
		TacGasAssetEnum.Tag.HeroBasicKnockback
	})

	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceEffects,
			param = {
				chessType = 10008,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				effect = effect
			}
		}
	}
end

return TacPveTech_50072
