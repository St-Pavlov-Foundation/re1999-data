-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60120.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60120", package.seeall)

local TacPveTrigger_60120 = class("TacPveTrigger_60120", QTriggerAsset)

function TacPveTrigger_60120:ctor()
	self.triggers = {
		{
			events = {
				TacPveTriggerEnum.Event.OnBattleEnd
			},
			actions = {
				{
					TacActionEnum.Action.GainGoldBySurvivors,
					param = 0.8
				}
			}
		}
	}
end

return TacPveTrigger_60120
