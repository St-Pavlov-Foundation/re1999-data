-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60001.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60001", package.seeall)

local TacPveTrigger_60001 = class("TacPveTrigger_60001", QTriggerAsset)

function TacPveTrigger_60001:ctor()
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
						level = 1
					}
				}
			}
		}
	}
end

return TacPveTrigger_60001
