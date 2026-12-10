-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50042.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50042", package.seeall)

local TacPveTech_50042 = class("TacPveTech_50042")

function TacPveTech_50042:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10001,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.CavalryChargeArmorBreak
				}
			}
		}
	}
end

return TacPveTech_50042
