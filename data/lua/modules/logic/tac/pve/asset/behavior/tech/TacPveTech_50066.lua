-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50066.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50066", package.seeall)

local TacPveTech_50066 = class("TacPveTech_50066")

function TacPveTech_50066:ctor()
	local effect = TacAttributeEffectAsset.New({
		TacGameplayModifierInfo.New({
			value = 0.25,
			attribute = TacGasAssetEnum.Attribute.AttackRange,
			modifierType = TacGasAssetEnum.AttributeModifierType.Percent
		})
	})

	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceEffects,
			param = {
				chessType = 10005,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				effect = effect
			}
		},
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10005,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.ArcherDistanceTraining
				}
			}
		}
	}
end

return TacPveTech_50066
