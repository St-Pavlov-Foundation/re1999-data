-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60107.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60107", package.seeall)

local TacPveTrigger_60107 = class("TacPveTrigger_60107", QTriggerAsset)

function TacPveTrigger_60107:ctor()
	self.triggers = {
		{
			events = {
				TacPveTriggerEnum.Event.OnRoundStart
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

return TacPveTrigger_60107
