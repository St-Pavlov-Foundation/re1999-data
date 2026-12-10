-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60027.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60027", package.seeall)

local TacPveTrigger_60027 = class("TacPveTrigger_60027", QTriggerAsset)

function TacPveTrigger_60027:ctor()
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
						abilityId = 60025
					}
				}
			}
		}
	}
end

return TacPveTrigger_60027
