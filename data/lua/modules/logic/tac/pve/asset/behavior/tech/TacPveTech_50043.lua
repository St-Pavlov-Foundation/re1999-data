-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50043.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50043", package.seeall)

local TacPveTech_50043 = class("TacPveTech_50043")

function TacPveTech_50043:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10002,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.AssassinTeleportTraining
				}
			}
		}
	}
end

return TacPveTech_50043
