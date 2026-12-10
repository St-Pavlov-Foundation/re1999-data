-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60033.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60033", package.seeall)

local TacPveTrigger_60033 = class("TacPveTrigger_60033", QTriggerAsset)

function TacPveTrigger_60033:ctor()
	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerCreate
			},
			actions = {
				{
					TacActionEnum.Action.SpendGoldToUpgradeBoard,
					param = 5
				}
			}
		}
	}
end

return TacPveTrigger_60033
