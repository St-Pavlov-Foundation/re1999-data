-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60121.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60121", package.seeall)

local TacPveTrigger_60121 = class("TacPveTrigger_60121", QTriggerAsset)

function TacPveTrigger_60121:ctor()
	self.triggers = {
		{
			events = {
				TacPveTriggerEnum.Event.OnBattleEnd
			},
			actions = {
				{
					TacActionEnum.Action.GainGoldBySurvivors,
					param = {
						coinCount = 2,
						triggerRate = 0.8
					}
				}
			}
		}
	}
end

return TacPveTrigger_60121
