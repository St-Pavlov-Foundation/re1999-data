-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60029.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60029", package.seeall)

local TacPveTrigger_60029 = class("TacPveTrigger_60029", QTriggerAsset)

function TacPveTrigger_60029:ctor()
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
					param = 4
				}
			}
		}
	}
end

return TacPveTrigger_60029
