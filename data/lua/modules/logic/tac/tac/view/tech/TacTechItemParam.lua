-- chunkname: @modules/logic/tac/tac/view/tech/TacTechItemParam.lua

module("modules.logic.tac.tac.view.tech.TacTechItemParam", package.seeall)

local TacTechItemParam = pureTable("TacTechItemParam")

function TacTechItemParam:ctor()
	self.techId = 0
	self.showRefresh = false
	self.resLoader = nil
end

return TacTechItemParam
