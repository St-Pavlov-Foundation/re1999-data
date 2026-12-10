-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60123.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60123", package.seeall)

local TacPveTrigger_60123 = class("TacPveTrigger_60123", QTriggerAsset)

function TacPveTrigger_60123:ctor()
	self.triggers = {
		{
			events = {
				TacPveTriggerEnum.Event.OnRoundStart
			},
			actions = {
				{
					TacActionEnum.Action.GainGoldByHoldings,
					param = {
						gain = 1,
						base = 8
					}
				}
			}
		}
	}
end

return TacPveTrigger_60123
