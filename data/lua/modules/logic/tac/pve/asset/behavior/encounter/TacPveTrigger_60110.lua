-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60110.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60110", package.seeall)

local TacPveTrigger_60110 = class("TacPveTrigger_60110", QTriggerAsset)

function TacPveTrigger_60110:ctor()
	self.triggers = {
		{
			events = {
				TacPveTriggerEnum.Event.OnRecruitChess
			},
			conditions = {
				{
					TacPveTriggerEnum.Condition.Probability,
					param = 0.14
				}
			},
			actions = {
				{
					TacActionEnum.Action.GainFreeRecruitment,
					param = 1
				}
			}
		}
	}
end

return TacPveTrigger_60110
