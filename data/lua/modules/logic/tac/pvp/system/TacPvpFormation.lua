-- chunkname: @modules/logic/tac/pvp/system/TacPvpFormation.lua

module("modules.logic.tac.pvp.system.TacPvpFormation", package.seeall)

local TacPvpFormation = class("TacPvpFormation", TacFormation)

function TacPvpFormation:onInitialize()
	self.deployedChess = self.world.battleWorld:getCamp(TacBattleAssetEnum.CampId.Player).previewChess
end

function TacPvpFormation:moveChess(chess, gridIds)
	local x, y, z = self._formationBoard:getPreviewPosition(gridIds, TacBattleAssetEnum.CampId.Player)
	local dx, dy, dz = x - chess.x, y - chess.y, z - chess.z

	chess.gridIds = gridIds
	chess.x, chess.y, chess.z = x, y, z

	for _, actor in ipairs(chess.actors) do
		local ax, ay, az = actor.data:getPosition()

		actor.data:setPosition(ax + dx, ay + dy, az + dz)

		actor.data.chessData.gridIds = gridIds

		actor.bridge:refreshBridgeData()
		actor.attr:initHp()
	end

	local camp = self.world.battleWorld:getCamp(TacBattleAssetEnum.CampId.Player)

	camp.lineup.chessList[tabletool.indexOf(self.deployedChess, chess)].gridIds = tabletool.copy(gridIds)
end

return TacPvpFormation
