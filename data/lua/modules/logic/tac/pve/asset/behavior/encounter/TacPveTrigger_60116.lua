-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60116.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60116", package.seeall)

local TacPveTrigger_60116 = class("TacPveTrigger_60116", QTriggerAsset)

function TacPveTrigger_60116:ctor()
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
						level = 3
					}
				},
				{
					TacActionEnum.Action.GainGold,
					param = 12
				}
			}
		}
	}
end

return TacPveTrigger_60116
