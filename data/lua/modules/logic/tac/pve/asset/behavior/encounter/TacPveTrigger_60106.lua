-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60106.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60106", package.seeall)

local TacPveTrigger_60106 = class("TacPveTrigger_60106", QTriggerAsset)

function TacPveTrigger_60106:ctor()
	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerAdd
			},
			actions = {
				{
					TacActionEnum.Action.GainExtraGold,
					param = 3
				}
			}
		}
	}
end

return TacPveTrigger_60106
