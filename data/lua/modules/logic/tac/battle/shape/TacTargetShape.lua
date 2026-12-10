-- chunkname: @modules/logic/tac/battle/shape/TacTargetShape.lua

module("modules.logic.tac.battle.shape.TacTargetShape", package.seeall)

local TacTargetShape = class("TacTargetShape")

function TacTargetShape:getAABB(x, z, directionX, directionZ, scale)
	error("需要实现getAABB")
end

function TacTargetShape:overlapsCircle(originX, originY, directionX, directionY, circleX, circleY, circleRadius, scale)
	error("需要实现overlapsCircle")
end

function TacTargetShape:sweepCircle(originX, originZ, directionX, directionZ, distance, circleX, circleZ, circleRadius, scale)
	error("需要实现sweepCircle")
end

return TacTargetShape
