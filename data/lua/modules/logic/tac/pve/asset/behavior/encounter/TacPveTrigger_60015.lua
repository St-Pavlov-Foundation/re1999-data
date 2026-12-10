-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60015.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60015", package.seeall)

local TacPveTrigger_60015 = class("TacPveTrigger_60015", QTriggerAsset)

function TacPveTrigger_60015:ctor()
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
						level = 2,
						firstGoldPerRound = 7,
						useEventChess = true
					}
				}
			}
		}
	}
end

return TacPveTrigger_60015
