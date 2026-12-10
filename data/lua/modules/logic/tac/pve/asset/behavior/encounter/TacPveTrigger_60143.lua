-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60143.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60143", package.seeall)

local TacPveTrigger_60143 = class("TacPveTrigger_60143", QTriggerAsset)

function TacPveTrigger_60143:ctor()
	self.saveWithSelection = true
	self.roundStartBenchIncome = 7
	self.triggers = {
		{
			events = {
				TacPveTriggerEnum.Event.OnRoundStart
			},
			conditions = {
				{
					TacPveTriggerEnum.Condition.BenchEmpty
				}
			},
			actions = {
				{
					TacActionEnum.Action.GainGold,
					param = self.roundStartBenchIncome
				}
			}
		}
	}
end

return TacPveTrigger_60143
