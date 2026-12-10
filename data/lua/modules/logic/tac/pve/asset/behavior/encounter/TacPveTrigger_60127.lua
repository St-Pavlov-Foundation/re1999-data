-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60127.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60127", package.seeall)

local TacPveTrigger_60127 = class("TacPveTrigger_60127", QTriggerAsset)

function TacPveTrigger_60127:ctor()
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
					param = 155
				}
			}
		}
	}
end

return TacPveTrigger_60127
