-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60038.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60038", package.seeall)

local TacPveTrigger_60038 = class("TacPveTrigger_60038", QTriggerAsset)

function TacPveTrigger_60038:ctor()
	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerAdd
			},
			actions = {
				{
					TacActionEnum.Action.EnableMergeTraining,
					param = {
						count = 10,
						techId = 50001
					}
				}
			}
		}
	}
end

return TacPveTrigger_60038
