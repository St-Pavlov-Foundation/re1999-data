-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60105.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60105", package.seeall)

local TacPveTrigger_60105 = class("TacPveTrigger_60105", QTriggerAsset)

function TacPveTrigger_60105:ctor()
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

return TacPveTrigger_60105
