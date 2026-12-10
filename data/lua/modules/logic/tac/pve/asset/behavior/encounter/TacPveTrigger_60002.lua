-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60002.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60002", package.seeall)

local TacPveTrigger_60002 = class("TacPveTrigger_60002", QTriggerAsset)

function TacPveTrigger_60002:ctor()
	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerCreate,
				TacPveTriggerEnum.Event.OnCapacityLevelUp
			},
			actions = {
				{
					TacActionEnum.Action.GainRandomChess,
					param = {
						level = 2
					}
				}
			}
		}
	}
end

return TacPveTrigger_60002
