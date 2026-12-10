-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTech_50050.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTech_50050", package.seeall)

local TacPveTech_50050 = class("TacPveTech_50050")

function TacPveTech_50050:ctor()
	self.actions = {
		{
			TacActionEnum.Action.CreateAllianceTags,
			param = {
				chessType = 10004,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				tags = {
					TacGasAssetEnum.Tag.EngineerShieldTraining
				}
			}
		},
		{
			TacActionEnum.Action.CreateAllianceAbilities,
			param = {
				chessType = 10004,
				target = TacBattleAssetEnum.BridgeTarget.ChessType,
				abilities = {
					{
						id = 50050,
						level = 1
					}
				}
			}
		}
	}
end

return TacPveTech_50050
