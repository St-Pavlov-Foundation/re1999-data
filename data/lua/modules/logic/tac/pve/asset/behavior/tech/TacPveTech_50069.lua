-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50069.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50069", package.seeall)

local TacPveTech_50069 = class("TacPveTech_50069")

function TacPveTech_50069:ctor()
	local effect = TacAttributeEffectAsset.New({
		TacGameplayModifierInfo.New({
			value = 0.08,
			attribute = TacGasAssetEnum.Attribute.MoveSpeed,
			modifierType = TacGasAssetEnum.AttributeModifierType.Percent
		}),
		TacGameplayModifierInfo.New({
			value = 0.16,
			attribute = TacGasAssetEnum.Attribute.Attack,
			modifierType = TacGasAssetEnum.AttributeModifierType.Percent
		}),
		TacGameplayModifierInfo.New({
			value = 0.24,
			attribute = TacGasAssetEnum.Attribute.AttackSpeed,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed
		})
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

return TacPveTech_50069
