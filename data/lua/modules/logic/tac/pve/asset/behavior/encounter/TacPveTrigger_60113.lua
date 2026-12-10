-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60113.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60113", package.seeall)

local TacPveTrigger_60113 = class("TacPveTrigger_60113", QTriggerAsset)

function TacPveTrigger_60113:ctor()
	self.triggers = {
		{
			events = {
				TacPveTriggerEnum.Event.OnRecruitChess
			},
			actions = {
				{
					TacActionEnum.Action.GainTechExperience,
					param = 2
				}
			}
		}
	}
end

return TacPveTrigger_60113
