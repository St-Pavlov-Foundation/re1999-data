-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60013.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60013", package.seeall)

local TacPveTrigger_60013 = class("TacPveTrigger_60013", QTriggerAsset)

function TacPveTrigger_60013:ctor()
	self.triggers = {
		{
			events = {
				TacPveTriggerEnum.Event.OnChessLevelUp
			},
			conditions = {
				{
					TacPveTriggerEnum.Condition.ChessLevelEqual,
					param = 5
				}
			},
			actions = {
				{
					TacActionEnum.Action.GainChess,
					param = {
						level = 1,
						useEventChess = true
					}
				},
				{
					TacActionEnum.Action.GainGold,
					param = 4
				}
			}
		}
	}
end

return TacPveTrigger_60013
