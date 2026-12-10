-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60004.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60004", package.seeall)

local TacPveTrigger_60004 = class("TacPveTrigger_60004", QTriggerAsset)

function TacPveTrigger_60004:ctor()
	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerAdd
			},
			actions = {
				{
					TacActionEnum.Action.CreateAllianceShield,
					param = {
						shieldRate = 0.15,
						target = TacBattleAssetEnum.BridgeTarget.ChessType
					}
				}
			}
		}
	}
end

return TacPveTrigger_60004
