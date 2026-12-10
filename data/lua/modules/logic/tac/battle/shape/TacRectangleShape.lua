-- chunkname: @modules/logic/tac/battle/shape/TacRectangleShape.lua

module("modules.logic.tac.battle.shape.TacRectangleShape", package.seeall)

local TacRectangleShape = class("TacRectangleShape", TacTargetShape)

function TacRectangleShape:ctor(length, width)
	self.length = length
	self.width = width
end

function TacRectangleShape:getAABB(x, z, directionX, directionZ, scale)
	if not directionX then
		return
	end

	if self.length == math.huge then
		return -math.huge, -math.huge, math.huge, math.huge
	end

	local halfLength, halfWidth = self.length * scale * 0.5, self.width * scale * 0.5
	local extentX = math.abs(directionX) * halfLength + math.abs(directionZ) * halfWidth
	local extentZ = math.abs(directionZ) * halfLength + math.abs(directionX) * halfWidth

	return x - extentX, z - extentZ, x + extentX, z + extentZ
end

function TacRectangleShape:overlapsCircle(originX, originY, directionX, directionY, circleX, circleY, circleRadius, scale)
	if not directionX then
		return false
	end

	local deltaX = circleX - originX
	local deltaY = circleY - originY
	local forwardDistance = deltaX * directionX + deltaY * directionY
	local lateralDistance = -deltaX * directionY + deltaY * directionX
	local halfLength = self.length * scale * 0.5
	local halfWidth = self.width * scale * 0.5
	local nearestForward = math.min(math.max(forwardDistance, -halfLength), halfLength)
	local nearestLateral = math.min(math.max(lateralDistance, -halfWidth), halfWidth)
	local distanceX = forwardDistance - nearestForward
	local distanceY = lateralDistance - nearestLateral

	return distanceX * distanceX + distanceY * distanceY <= circleRadius * circleRadius
end

function TacRectangleShape:sweepCircle(originX, originZ, directionX, directionZ, distance, circleX, circleZ, circleRadius, scale)
	local offsetX, offsetZ = circleX - originX, circleZ - originZ
	local forward = offsetX * directionX + offsetZ * directionZ
	local lateral = math.abs(-offsetX * directionZ + offsetZ * directionX)
	local outsideWidth = math.max(lateral - self.width * scale * 0.5, 0)

	if outsideWidth > circleRadius + 1e-09 then
		return
	end

	local reach = self.length * scale * 0.5 + math.sqrt(math.max(circleRadius * circleRadius - outsideWidth * outsideWidth, 0))

	if forward < -reach - 1e-09 then
		return
	end

	if forward <= reach + 1e-09 then
		return 0
	end

	if distance > 0 then
		local fraction = (forward - reach) / distance

		if fraction <= 1.000000001 then
			return math.min(fraction, 1)
		end
	end
end

return TacRectangleShape
