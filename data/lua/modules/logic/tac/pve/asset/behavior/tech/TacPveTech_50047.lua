-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50047.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50047", package.seeall)

local TacPveTech_50047 = class("TacPveTech_50047")

function TacPveTech_50047:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10003,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.PriestInspiredSharing
				}
			}
		}
	}
end

return TacPveTech_50047
