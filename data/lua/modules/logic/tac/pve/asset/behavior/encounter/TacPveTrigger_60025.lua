-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60025.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60025", package.seeall)

local TacPveTrigger_60025 = class("TacPveTrigger_60025", QTriggerAsset)

function TacPveTrigger_60025:ctor()
	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerAdd
			},
			actions = {
				{
					TacActionEnum.Action.CreateLeaderAbility,
					param = {
						level = 1,
						abilityId = 60025
					}
				}
			}
		}
	}
end

return TacPveTrigger_60025
