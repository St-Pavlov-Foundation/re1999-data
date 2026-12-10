-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60129.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60129", package.seeall)

local TacPveTrigger_60129 = class("TacPveTrigger_60129", QTriggerAsset)

function TacPveTrigger_60129:ctor()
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
						minRemainingHp = 2
					}
				}
			}
		}
	}
end

return TacPveTrigger_60129
