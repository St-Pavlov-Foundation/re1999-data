-- chunkname: @modules/logic/tac/battle/system/rvo/TacRvoSolver.lua

module("modules.logic.tac.battle.system.rvo.TacRvoSolver", package.seeall)

local TacRvoSolver = class("TacRvoSolver")

function TacRvoSolver:ctor()
	self._radiusExpansion = 1.5
	self._sidePreferenceScoreScale = 1.05
	self._cones = {}
	self._coneCount = 0
	self._nearbyEdges = {}
	self._nearbyEdgeCount = 0
	self._cosines = {}
	self._sines = {}

	local angles = {
		23,
		40,
		55,
		85
	}

	for index = 1, #angles do
		local angle = math.rad(angles[index])

		table.insert(self._cosines, math.cos(angle))
		table.insert(self._sines, math.sin(angle))
	end
end

function TacRvoSolver:solve(agent, neighbors, count, timeHorizon, boundaryEdges, preferredSide)
	if timeHorizon <= 0 then
		return agent.preferredX, agent.preferredZ, 0
	end

	local desiredX, desiredZ = agent.preferredX * timeHorizon, agent.preferredZ * timeHorizon
	local desiredDistanceSquared = desiredX * desiredX + desiredZ * desiredZ

	if desiredDistanceSquared < 0.0001 then
		return agent.preferredX, agent.preferredZ, 0
	end

	self._coneCount = 0

	local unobstructed = true

	for index = 1, count do
		local other = neighbors[index]
		local dx, dz = other.x - agent.x, other.z - agent.z
		local distanceSquared = dx * dx + dz * dz

		if desiredX * dx + desiredZ * dz > 0 and distanceSquared > 1e-08 then
			local distance = math.sqrt(distanceSquared)
			local radius = (agent.radius + other.radius) * self._radiusExpansion
			local sideX, sideZ = -dz * radius / distance, dx * radius / distance
			local apexX, apexZ = other.velocityX, other.velocityZ

			if not other.locked and apexX * dx + apexZ * dz < 0 then
				apexX = (agent.preferredX + apexX) * 0.5
				apexZ = (agent.preferredZ + apexZ) * 0.5
			end

			apexX, apexZ = apexX * timeHorizon, apexZ * timeHorizon
			self._coneCount = self._coneCount + 1

			if self._coneCount > #self._cones then
				table.insert(self._cones, {})
			end

			local cone = self._cones[self._coneCount]

			cone.leftX, cone.leftZ = dz + sideZ, -dx - sideX
			cone.rightX, cone.rightZ = -dz + sideZ, dx - sideX
			cone.leftOffset = cone.leftX * apexX + cone.leftZ * apexZ
			cone.rightOffset = cone.rightX * apexX + cone.rightZ * apexZ

			if desiredX * cone.leftX + desiredZ * cone.leftZ > cone.leftOffset and desiredX * cone.rightX + desiredZ * cone.rightZ > cone.rightOffset then
				unobstructed = false
			end
		end
	end

	if unobstructed then
		return agent.preferredX, agent.preferredZ, 0
	end

	self:_collectNearbyEdges(agent.x, agent.z, math.sqrt(desiredDistanceSquared), boundaryEdges)

	local hasNearbyEdges = self._nearbyEdgeCount > 0
	local bestX, bestZ, bestScore = 0, 0, 0

	preferredSide = preferredSide or 0

	local bestSide = preferredSide

	for index = 1, #self._cosines do
		local cosine, sine = self._cosines[index], self._sines[index]

		for side = -1, 1, 2 do
			local x = desiredX * cosine - desiredZ * sine * side
			local z = desiredZ * cosine + desiredX * sine * side
			local scoreScale = side == preferredSide and self._sidePreferenceScoreScale or 1
			local potential = (x * desiredX + z * desiredZ) * (x * x + z * z) * scoreScale

			if bestScore < potential and (not hasNearbyEdges or self:_avoidsEdges(x, z)) then
				local candidateX, candidateZ = self:_avoidCones(x, z)
				local score = (candidateX * desiredX + candidateZ * desiredZ) * (candidateX * candidateX + candidateZ * candidateZ) * scoreScale

				if bestScore < score then
					bestX, bestZ, bestScore = candidateX, candidateZ, score
					bestSide = side
				end
			end
		end
	end

	return bestX / timeHorizon, bestZ / timeHorizon, bestSide
end

function TacRvoSolver:_avoidCones(x, z)
	local count, index = self._coneCount, 1
	local cones = self._cones

	while index <= count do
		local cone = cones[index]
		local left = x * cone.leftX + z * cone.leftZ - cone.leftOffset
		local right = x * cone.rightX + z * cone.rightZ - cone.rightOffset

		if left <= 0 or right <= 0 then
			index = index + 1
		else
			local baseLeft, baseRight = -cone.leftOffset, -cone.rightOffset
			local weight

			if baseLeft <= 0 then
				weight = -baseLeft / (left - baseLeft)

				if baseRight <= 0 then
					local rightWeight = -baseRight / (right - baseRight)

					if weight < rightWeight then
						weight = rightWeight
					end
				end
			elseif baseRight <= 0 then
				weight = -baseRight / (right - baseRight)
			else
				return 0, 0
			end

			x, z = x * weight, z * weight
			cones[index], cones[count] = cones[count], cones[index]
			count = count - 1
			index = 1
		end
	end

	return x, z
end

function TacRvoSolver:_collectNearbyEdges(x, z, distance, edges)
	local range = distance + 0.0001
	local minX, maxX, minZ, maxZ = x - range, x + range, z - range, z + range
	local nearbyEdges, count = self._nearbyEdges, 0

	for index = 1, #edges do
		local edge = edges[index]

		if maxX >= edge.minX and minX <= edge.maxX and maxZ >= edge.minZ and minZ <= edge.maxZ then
			count = count + 1

			if count > #nearbyEdges then
				nearbyEdges[count] = {}
			end

			local nearbyEdge = nearbyEdges[count]
			local offsetX, offsetZ = edge.startX - x, edge.startZ - z

			nearbyEdge.segmentX, nearbyEdge.segmentZ = edge.segmentX, edge.segmentZ
			nearbyEdge.offsetX, nearbyEdge.offsetZ = offsetX, offsetZ
			nearbyEdge.moveCross = edge.segmentX * offsetZ - edge.segmentZ * offsetX
		end
	end

	self._nearbyEdgeCount = count
end

function TacRvoSolver:_avoidsEdges(velocityX, velocityZ)
	local edges = self._nearbyEdges

	for index = 1, self._nearbyEdgeCount do
		local edge = edges[index]
		local denominator = edge.segmentX * velocityZ - edge.segmentZ * velocityX

		if denominator >= 0.0001 or denominator <= -0.0001 then
			local segmentTime = (velocityX * edge.offsetZ - velocityZ * edge.offsetX) / denominator
			local moveTime = edge.moveCross / denominator

			if segmentTime >= 0 and segmentTime <= 1 and moveTime >= 0 and moveTime <= 1 then
				return false
			end
		end
	end

	return true
end

return TacRvoSolver
