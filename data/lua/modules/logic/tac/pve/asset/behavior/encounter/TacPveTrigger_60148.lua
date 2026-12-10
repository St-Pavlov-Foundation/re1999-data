-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60148.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60148", package.seeall)

local TacPveTrigger_60148 = class("TacPveTrigger_60148", QTriggerAsset)

function TacPveTrigger_60148:ctor()
	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerCreate
			},
			actions = {
				{
					TacActionEnum.Action.TradeLifeForGold,
					param = 16
				}
			}
		}
	}
end

return TacPveTrigger_60148
