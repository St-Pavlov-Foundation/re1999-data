-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60117.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60117", package.seeall)

local TacPveTrigger_60117 = class("TacPveTrigger_60117", QTriggerAsset)

function TacPveTrigger_60117:ctor()
	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerAdd
			},
			actions = {
				{
					TacActionEnum.Action.AddDeployCapacity,
					param = 1
				},
				{
					TacActionEnum.Action.SetBaseLevelLimit,
					param = 6
				}
			}
		},
		{
			events = {
				QTriggerEnum.Event.OnTriggerCreate
			},
			actions = {
				{
					TacActionEnum.Action.GainChess,
					param = {
						level = 5
					}
				}
			}
		}
	}
end

return TacPveTrigger_60117
