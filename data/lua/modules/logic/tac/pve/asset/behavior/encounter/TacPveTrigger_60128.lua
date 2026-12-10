-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60128.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60128", package.seeall)

local TacPveTrigger_60128 = class("TacPveTrigger_60128", QTriggerAsset)

function TacPveTrigger_60128:ctor()
	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerAdd
			},
			actions = {
				{
					TacActionEnum.Action.SetUpgradeLifeCost,
					param = {
						cost = 1,
						minRemainingHp = 3
					}
				}
			}
		}
	}
end

return TacPveTrigger_60128
