-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50056.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50056", package.seeall)

local TacPveTech_50056 = class("TacPveTech_50056")

function TacPveTech_50056:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceAbilities,
			param = {
				chessType = 10006,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				abilities = {
					{
						id = 50056,
						level = 1
					}
				}
			}
		}
	}
end

return TacPveTech_50056
