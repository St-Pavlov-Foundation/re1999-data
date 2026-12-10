-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60028.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60028", package.seeall)

local TacPveTrigger_60028 = class("TacPveTrigger_60028", QTriggerAsset)

function TacPveTrigger_60028:ctor()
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
					param = 2
				}
			}
		}
	}
end

return TacPveTrigger_60028
