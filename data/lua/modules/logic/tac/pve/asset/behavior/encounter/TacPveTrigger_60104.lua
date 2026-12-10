-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60104.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60104", package.seeall)

local TacPveTrigger_60104 = class("TacPveTrigger_60104", QTriggerAsset)

function TacPveTrigger_60104:ctor()
	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerAdd
			},
			actions = {
				{
					TacActionEnum.Action.GainExtraGold,
					param = 1
				}
			}
		}
	}
end

return TacPveTrigger_60104
