-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60122.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60122", package.seeall)

local TacPveTrigger_60122 = class("TacPveTrigger_60122", QTriggerAsset)

function TacPveTrigger_60122:ctor()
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
						base = 9
					}
				}
			}
		}
	}
end

return TacPveTrigger_60122
