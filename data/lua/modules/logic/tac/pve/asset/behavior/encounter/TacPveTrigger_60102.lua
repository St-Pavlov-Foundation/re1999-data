-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60102.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60102", package.seeall)

local TacPveTrigger_60102 = class("TacPveTrigger_60102", QTriggerAsset)

function TacPveTrigger_60102:ctor()
	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerAdd
			},
			actions = {
				{
					TacActionEnum.Action.GainTechRefreshCount,
					param = 2
				}
			}
		}
	}
end

return TacPveTrigger_60102
