-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50060.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50060", package.seeall)

local TacPveTech_50060 = class("TacPveTech_50060")

function TacPveTech_50060:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceAbilities,
			param = {
				chessType = 10007,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				abilities = {
					{
						id = 50060,
						level = 1
					}
				}
			}
		}
	}
end

return TacPveTech_50060
