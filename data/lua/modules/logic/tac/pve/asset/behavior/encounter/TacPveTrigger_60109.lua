-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60109.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60109", package.seeall)

local TacPveTrigger_60109 = class("TacPveTrigger_60109", QTriggerAsset)

function TacPveTrigger_60109:ctor()
	self.triggers = {
		{
			events = {
				TacPveTriggerEnum.Event.OnRoundStart
			},
			actions = {
				{
					TacActionEnum.Action.GainFreeRecruitment,
					param = 4
				}
			}
		}
	}
end

return TacPveTrigger_60109
