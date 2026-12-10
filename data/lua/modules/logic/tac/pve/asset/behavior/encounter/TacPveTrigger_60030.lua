-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60030.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60030", package.seeall)

local TacPveTrigger_60030 = class("TacPveTrigger_60030", QTriggerAsset)

function TacPveTrigger_60030:ctor()
	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerCreate
			},
			actions = {
				{
					TacActionEnum.Action.ConvertAllChessToRandom
				},
				{
					TacActionEnum.Action.UpgradeRandomChess,
					param = 6
				}
			}
		}
	}
end

return TacPveTrigger_60030
