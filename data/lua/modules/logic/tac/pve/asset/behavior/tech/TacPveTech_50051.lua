-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50051.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50051", package.seeall)

local TacPveTech_50051 = class("TacPveTech_50051")

function TacPveTech_50051:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceAbilities,
			param = {
				chessType = 10004,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				abilities = {
					{
						id = 50051,
						level = 1
					}
				}
			}
		}
	}
end

return TacPveTech_50051
