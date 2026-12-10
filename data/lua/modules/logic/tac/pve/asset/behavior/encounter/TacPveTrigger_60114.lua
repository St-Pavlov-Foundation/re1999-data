-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60114.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60114", package.seeall)

local TacPveTrigger_60114 = class("TacPveTrigger_60114", QTriggerAsset)

function TacPveTrigger_60114:ctor()
	self.triggers = {
		{
			events = {
				TacPveTriggerEnum.Event.OnRecruitChess
			},
			actions = {
				{
					TacActionEnum.Action.GainTechExperience,
					param = 3
				}
			}
		}
	}
end

return TacPveTrigger_60114
