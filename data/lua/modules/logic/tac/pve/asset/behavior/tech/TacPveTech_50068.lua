-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50068.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50068", package.seeall)

local TacPveTech_50068 = class("TacPveTech_50068")

function TacPveTech_50068:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10007,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.WarlockNightmareRoot
				}
			}
		}
	}
end

return TacPveTech_50068
