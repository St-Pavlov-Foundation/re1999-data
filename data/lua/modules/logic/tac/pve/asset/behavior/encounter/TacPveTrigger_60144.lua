-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60144.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60144", package.seeall)

local TacPveTrigger_60144 = class("TacPveTrigger_60144", QTriggerAsset)

function TacPveTrigger_60144:ctor()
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
					param = 12
				}
			}
		}
	}
end

return TacPveTrigger_60144
