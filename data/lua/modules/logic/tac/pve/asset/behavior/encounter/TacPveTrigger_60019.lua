-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60019.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60019", package.seeall)

local TacPveTrigger_60019 = class("TacPveTrigger_60019", QTriggerAsset)

function TacPveTrigger_60019:ctor()
	local effect = TacAttributeEffectAsset.New({
		TacGameplayModifierInfo.New({
			value = -0.2,
			attribute = TacGasAssetEnum.Attribute.MaxHp,
			modifierType = TacGasAssetEnum.AttributeModifierType.Percent
		}),
		TacGameplayModifierInfo.New({
			value = 0.15,
			attribute = TacGasAssetEnum.Attribute.ExtraDamageMultiplier,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed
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
						target = TacBattleAssetEnum.BridgeTarget.LastColumn
					}
				}
			}
		}
	}
end

return TacPveTrigger_60019
