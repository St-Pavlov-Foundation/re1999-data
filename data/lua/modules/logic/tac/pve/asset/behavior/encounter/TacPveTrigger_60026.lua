-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60026.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60026", package.seeall)

local TacPveTrigger_60026 = class("TacPveTrigger_60026", QTriggerAsset)

function TacPveTrigger_60026:ctor()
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
						abilityId = 60025
					}
				}
			}
		}
	}
end

return TacPveTrigger_60026
