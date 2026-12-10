-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60131.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60131", package.seeall)

local TacPveTrigger_60131 = class("TacPveTrigger_60131", QTriggerAsset)

function TacPveTrigger_60131:ctor()
	self.triggers = {
		{
			events = {
				TacPveTriggerEnum.Event.OnBattleEnd
			},
			conditions = {
				{
					TacPveTriggerEnum.Condition.BattleResultEqual,
					param = TacEnum.FightResult.Lose
				}
			},
			actions = {
				{
					TacActionEnum.Action.UpgradeRandomChess,
					param = 3
				}
			}
		}
	}
end

return TacPveTrigger_60131
