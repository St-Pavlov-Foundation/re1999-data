-- chunkname: @modules/logic/tac/pve/system/formation/TacPveChessData.lua

module("modules.logic.tac.pve.system.formation.TacPveChessData", package.seeall)

local TacPveChessData = pureTable("TacPveChessData")

function TacPveChessData:ctor()
	self.uid = 0
	self.chessId = 0
	self.level = 1
	self.gridIds = {}
end

return TacPveChessData
