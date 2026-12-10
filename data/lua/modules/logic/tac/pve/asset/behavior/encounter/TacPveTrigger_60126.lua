-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60126.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60126", package.seeall)

local TacPveTrigger_60126 = class("TacPveTrigger_60126", QTriggerAsset)

function TacPveTrigger_60126:ctor()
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
					param = 110
				}
			}
		}
	}
end

return TacPveTrigger_60126
