-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50070.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50070", package.seeall)

local TacPveTech_50070 = class("TacPveTech_50070")

function TacPveTech_50070:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceShield,
			param = {
				shieldRate = 0.3,
				chessType = 10008,
				target = TacBattleAssetEnum.BridgeTarget.ChessType
			}
		}
	}
end

return TacPveTech_50070
