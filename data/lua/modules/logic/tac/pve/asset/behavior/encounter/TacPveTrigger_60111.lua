-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60111.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60111", package.seeall)

local TacPveTrigger_60111 = class("TacPveTrigger_60111", QTriggerAsset)

function TacPveTrigger_60111:ctor()
	self.triggers = {
		{
			events = {
				TacPveTriggerEnum.Event.OnRecruitChess
			},
			conditions = {
				{
					TacPveTriggerEnum.Condition.Probability,
					param = 0.18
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

return TacPveTrigger_60111
