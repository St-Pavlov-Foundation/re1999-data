-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60022.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60022", package.seeall)

local TacPveTrigger_60022 = class("TacPveTrigger_60022", QTriggerAsset)

function TacPveTrigger_60022:ctor()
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
						abilityId = 60022
					}
				}
			}
		}
	}
end

return TacPveTrigger_60022
