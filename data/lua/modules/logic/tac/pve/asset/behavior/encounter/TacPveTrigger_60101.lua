-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60101.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60101", package.seeall)

local TacPveTrigger_60101 = class("TacPveTrigger_60101", QTriggerAsset)

function TacPveTrigger_60101:ctor()
	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerAdd
			},
			actions = {
				{
					TacActionEnum.Action.GainTechRefreshCount,
					param = 1
				}
			}
		}
	}
end

return TacPveTrigger_60101
