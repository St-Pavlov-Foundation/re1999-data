-- chunkname: @modules/logic/tac/battle/shape/TacCircleShape.lua

module("modules.logic.tac.battle.shape.TacCircleShape", package.seeall)

local TacCircleShape = class("TacCircleShape", TacTargetShape)

function TacCircleShape:ctor(radius)
	self.radius = radius
end

function TacCircleShape:getAABB(x, z, directionX, directionZ, scale)
	local radius = self.radius * scale

	return x - radius, z - radius, x + radius, z + radius
end

function TacCircleShape:overlapsCircle(originX, originY, directionX, directionY, circleX, circleY, circleRadius, scale)
	local deltaX = circleX - originX
	local deltaY = circleY - originY
	local hitRadius = self.radius * scale + circleRadius

	return deltaX * deltaX + deltaY * deltaY <= hitRadius * hitRadius
end

function TacCircleShape:sweepCircle(originX, originZ, directionX, directionZ, distance, circleX, circleZ, circleRadius, scale)
	local offsetX, offsetZ = circleX - originX, circleZ - originZ
	local radius = self.radius * scale + circleRadius
	local outside = offsetX * offsetX + offsetZ * offsetZ - radius * radius

	if outside <= 1e-09 then
		return 0
	end

	if distance == 0 then
		return
	end

	local projection = offsetX * directionX + offsetZ * directionZ

	if projection <= 0 then
		return
	end

	local cross = offsetX * directionZ - offsetZ * directionX
	local discriminant = radius * radius - cross * cross

	if discriminant < -1e-09 then
		return
	end

	local fraction = outside / (projection + math.sqrt(math.max(discriminant, 0))) / distance

	if fraction <= 1.000000001 then
		return math.min(fraction, 1)
	end
end

return TacCircleShape
