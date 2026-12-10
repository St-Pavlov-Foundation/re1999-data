-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60023.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60023", package.seeall)

local TacPveTrigger_60023 = class("TacPveTrigger_60023", QTriggerAsset)

function TacPveTrigger_60023:ctor()
	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerAdd
			},
			actions = {
				{
					TacActionEnum.Action.CreateLeaderAbility,
					param = {
						level = 2,
						abilityId = 60022
					}
				}
			}
		}
	}
end

return TacPveTrigger_60023
