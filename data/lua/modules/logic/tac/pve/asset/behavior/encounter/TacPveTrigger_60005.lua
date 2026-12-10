-- chunkname: @modules/logic/tac/pve/asset/behavior/encounter/TacPveTrigger_60005.lua

module("modules.logic.tac.pve.asset.behavior.encounter.TacPveTrigger_60005", package.seeall)

local TacPveTrigger_60005 = class("TacPveTrigger_60005", QTriggerAsset)

function TacPveTrigger_60005:ctor()
	self.triggers = {
		{
			events = {
				QTriggerEnum.Event.OnTriggerAdd
			},
			actions = {
				{
					TacActionEnum.Action.CreateAllianceShield,
					param = {
						shieldRate = 0.25,
						target = TacBattleAssetEnum.BridgeTarget.ChessType
					}
				}
			}
		}
	}
end

return TacPveTrigger_60005
