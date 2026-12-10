-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60014.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60014", package.seeall)

local TacPveTrigger_60014 = class("TacPveTrigger_60014", QTriggerAsset)

function TacPveTrigger_60014:ctor()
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
						firstGoldPerRound = 7,
						useEventChess = true
					}
				}
			}
		}
	}
end

return TacPveTrigger_60014
