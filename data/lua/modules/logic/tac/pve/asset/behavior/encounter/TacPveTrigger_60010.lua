-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60010.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60010", package.seeall)

local TacPveTrigger_60010 = class("TacPveTrigger_60010", QTriggerAsset)

function TacPveTrigger_60010:ctor()
	local effect = TacAttributeEffectAsset.New({
		TacGameplayModifierInfo.New({
			value = 0.1,
			attribute = TacGasAssetEnum.Attribute.Size,
			modifierType = TacGasAssetEnum.AttributeModifierType.BasePercent
		}),
		TacGameplayModifierInfo.New({
			value = 0.15,
			attribute = TacGasAssetEnum.Attribute.MaxHp,
			modifierType = TacGasAssetEnum.AttributeModifierType.BasePercent
		}),
		TacGameplayModifierInfo.New({
			value = 0.15,
			attribute = TacGasAssetEnum.Attribute.Defense,
			modifierType = TacGasAssetEnum.AttributeModifierType.BasePercent
		})
	})

	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerAdd
			},
			actions = {
				{
					TacActionEnum.Action.CreateAllianceEffects,
					param = {
						effect = effect,
						target = TacBattleAssetEnum.BridgeTarget.ChessType
					}
				}
			}
		}
	}
end

return TacPveTrigger_60010
