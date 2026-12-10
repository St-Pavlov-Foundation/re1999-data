-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60018.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60018", package.seeall)

local TacPveTrigger_60018 = class("TacPveTrigger_60018", QTriggerAsset)

function TacPveTrigger_60018:ctor()
	local effect = TacAttributeEffectAsset.New({
		TacGameplayModifierInfo.New({
			value = 0.025,
			attribute = TacGasAssetEnum.Attribute.MaxHp,
			modifierType = TacGasAssetEnum.AttributeModifierType.Percent
		}),
		TacGameplayModifierInfo.New({
			value = 0.025,
			attribute = TacGasAssetEnum.Attribute.Defense,
			modifierType = TacGasAssetEnum.AttributeModifierType.Percent
		})
	}, nil, TacGasAssetEnum.GameplayEffectStackingType.AggregateByTarget)

	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerAdd
			},
			actions = {
				{
					TacActionEnum.Action.CreateAllianceEffectsByCount,
					param = {
						effect = effect,
						target = TacBattleAssetEnum.BridgeTarget.FirstColumn
					}
				}
			}
		}
	}
end

return TacPveTrigger_60018
