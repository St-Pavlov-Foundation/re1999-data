-- chunkname: @modules/logic/tac/battle/targetarea/TacTargetArea.lua

module("modules.logic.tac.battle.targetarea.TacTargetArea", package.seeall)

local TacTargetArea = class("TacTargetArea")

function TacTargetArea:ctor(shape, params)
	self.shape = shape
	self.offsetX = params and params.offsetX or 0
end

function TacTargetArea:getChessPosition(x, z, forwardX)
	return x + self.offsetX * forwardX, z
end

return TacTargetArea
