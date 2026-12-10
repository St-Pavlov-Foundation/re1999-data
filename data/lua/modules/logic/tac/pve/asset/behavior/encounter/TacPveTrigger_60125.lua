-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60125.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60125", package.seeall)

local TacPveTrigger_60125 = class("TacPveTrigger_60125", QTriggerAsset)

function TacPveTrigger_60125:ctor()
	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerCreate,
				TacPveTriggerEnum.Event.OnCapacityLevelUp
			},
			conditions = {
				{
					TacPveTriggerEnum.Condition.CapacityLevelEqual,
					param = 12
				}
			},
			actions = {
				{
					TacActionEnum.Action.GainGold,
					param = 50
				}
			}
		}
	}
end

return TacPveTrigger_60125
