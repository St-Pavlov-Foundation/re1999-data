-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60003.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60003", package.seeall)

local TacPveTrigger_60003 = class("TacPveTrigger_60003", QTriggerAsset)

function TacPveTrigger_60003:ctor()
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
						level = 3
					}
				}
			}
		}
	}
end

return TacPveTrigger_60003
