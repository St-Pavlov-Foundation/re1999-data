-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60142.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60142", package.seeall)

local TacPveTrigger_60142 = class("TacPveTrigger_60142", QTriggerAsset)

function TacPveTrigger_60142:ctor()
	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerCreate
			},
			actions = {
				{
					TacActionEnum.Action.GainTrainingByBoardStars,
					param = 4
				}
			}
		}
	}
end

return TacPveTrigger_60142
