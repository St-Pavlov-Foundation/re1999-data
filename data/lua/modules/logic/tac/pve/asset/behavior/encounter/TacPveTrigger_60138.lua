-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60138.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60138", package.seeall)

local TacPveTrigger_60138 = class("TacPveTrigger_60138", QTriggerAsset)

function TacPveTrigger_60138:ctor()
	self.triggers = {
		{
			events = {
				TacPveTriggerEnum.Event.OnCapacityLevelUp
			},
			actions = {
				{
					TacActionEnum.Action.GainTechExperience,
					param = 18
				}
			}
		}
	}
end

return TacPveTrigger_60138
