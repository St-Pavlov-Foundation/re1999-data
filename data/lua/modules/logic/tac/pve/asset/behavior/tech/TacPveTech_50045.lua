-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50045.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50045", package.seeall)

local TacPveTech_50045 = class("TacPveTech_50045")

function TacPveTech_50045:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceAbilities,
			param = {
				chessType = 10002,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				abilities = {
					{
						id = 50045,
						level = 1
					}
				}
			}
		}
	}
end

return TacPveTech_50045
