-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60006.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60006", package.seeall)

local TacPveTrigger_60006 = class("TacPveTrigger_60006", QTriggerAsset)

function TacPveTrigger_60006:ctor()
	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerAdd
			},
			actions = {
				{
					TacActionEnum.Action.CreateAllianceShield,
					param = {
						shieldRate = 0.4,
						target = TacBattleAssetEnum.BridgeTarget.ChessType
					}
				}
			}
		}
	}
end

return TacPveTrigger_60006
