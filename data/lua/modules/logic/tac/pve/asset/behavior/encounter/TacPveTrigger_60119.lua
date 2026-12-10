-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60119.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60119", package.seeall)

local TacPveTrigger_60119 = class("TacPveTrigger_60119", QTriggerAsset)

function TacPveTrigger_60119:ctor()
	self.triggers = {
		{
			events = {
				TacPveTriggerEnum.Event.OnBattleEnd
			},
			actions = {
				{
					TacActionEnum.Action.GainGoldBySurvivors,
					param = 0.5
				}
			}
		}
	}
end

return TacPveTrigger_60119
