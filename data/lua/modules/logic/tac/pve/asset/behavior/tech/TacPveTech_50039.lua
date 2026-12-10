-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50039.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50039", package.seeall)

local TacPveTech_50039 = class("TacPveTech_50039")

function TacPveTech_50039:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceAbilities,
			param = {
				chessType = 10000,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				abilities = {
					{
						id = 50039,
						level = 1
					}
				}
			}
		}
	}
end

return TacPveTech_50039
