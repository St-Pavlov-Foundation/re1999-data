-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60009.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60009", package.seeall)

local TacPveTrigger_60009 = class("TacPveTrigger_60009", QTriggerAsset)

function TacPveTrigger_60009:ctor()
	local effect = TacAttributeEffectAsset.New({
		TacGameplayModifierInfo.New({
			value = -0.1,
			attribute = TacGasAssetEnum.Attribute.Size,
			modifierType = TacGasAssetEnum.AttributeModifierType.Percent
		}),
		TacGameplayModifierInfo.New({
			value = 0.4,
			attribute = TacGasAssetEnum.Attribute.AttackSpeed,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed
		}),
		TacGameplayModifierInfo.New({
			value = 0.4,
			attribute = TacGasAssetEnum.Attribute.MoveSpeed,
			modifierType = TacGasAssetEnum.AttributeModifierType.Percent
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

return TacPveTrigger_60009
