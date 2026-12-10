-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60134.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60134", package.seeall)

local TacPveTrigger_60134 = class("TacPveTrigger_60134", QTriggerAsset)

function TacPveTrigger_60134:ctor()
	self.triggers = {
		{
			events = {
				TacPveTriggerEnum.Event.OnCapacityLevelUp
			},
			actions = {
				{
					TacActionEnum.Action.GainTechExperience,
					param = 12
				}
			}
		}
	}
end

return TacPveTrigger_60134
