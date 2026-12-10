-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60108.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60108", package.seeall)

local TacPveTrigger_60108 = class("TacPveTrigger_60108", QTriggerAsset)

function TacPveTrigger_60108:ctor()
	self.triggers = {
		{
			events = {
				TacPveTriggerEnum.Event.OnRoundStart
			},
			actions = {
				{
					TacActionEnum.Action.GainFreeRecruitment,
					param = 2
				}
			}
		}
	}
end

return TacPveTrigger_60108
