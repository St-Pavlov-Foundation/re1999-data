-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60024.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60024", package.seeall)

local TacPveTrigger_60024 = class("TacPveTrigger_60024", QTriggerAsset)

function TacPveTrigger_60024:ctor()
	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerAdd
			},
			actions = {
				{
					TacActionEnum.Action.CreateLeaderAbility,
					param = {
						level = 3,
						abilityId = 60022
					}
				}
			}
		}
	}
end

return TacPveTrigger_60024
