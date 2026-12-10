-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60103.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60103", package.seeall)

local TacPveTrigger_60103 = class("TacPveTrigger_60103", QTriggerAsset)

function TacPveTrigger_60103:ctor()
	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerAdd
			},
			actions = {
				{
					TacActionEnum.Action.GainTechRefreshCount,
					param = 4
				}
			}
		}
	}
end

return TacPveTrigger_60103
