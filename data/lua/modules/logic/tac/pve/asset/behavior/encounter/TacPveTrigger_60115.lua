-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60115.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60115", package.seeall)

local TacPveTrigger_60115 = class("TacPveTrigger_60115", QTriggerAsset)

function TacPveTrigger_60115:ctor()
	self.triggers = {
		{
			events = {
				TacPveTriggerEnum.Event.OnRecruitChess
			},
			actions = {
				{
					TacActionEnum.Action.GainTechExperience,
					param = 4
				}
			}
		}
	}
end

return TacPveTrigger_60115
