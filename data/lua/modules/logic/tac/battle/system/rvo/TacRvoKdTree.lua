-- chunkname: @modules/logic/tac/battle/system/rvo/TacRvoKdTree.lua

module("modules.logic.tac.battle.system.rvo.TacRvoKdTree", package.seeall)

local TacRvoKdTree = class("TacRvoKdTree")

function TacRvoKdTree:ctor()
	self._leafSize = 10
	self._buildMinQueries = 6
	self._buildMinAgents = 24
	self._useTree = false
	self._agentCount = 0
	self._treeIndicesCount = 0
	self._nodeCount = 0
	self._neighborCount = 0
	self._maxNeighbors = 0
	self._rangeSquared = 0
	self._agents = nil
	self._indices = {}
	self._nodes = {}
	self._neighbors = {}
	self._neighborDistances = {}
end

function TacRvoKdTree:build(agents, count, expectedQueries)
	self._agents = agents
	self._nodeCount = 0

	local useTree = count > self._buildMinAgents and (not expectedQueries or expectedQueries >= self._buildMinQueries)

	self._useTree = useTree

	if not useTree then
		self._agentCount = count

		return
	end

	self._agentCount = count

	local indices = self._indices

	for index = #indices + 1, count do
		indices[index] = index
	end

	if count ~= self._treeIndicesCount then
		for index = 1, count do
			indices[index] = index
		end

		self._treeIndicesCount = count
	end

	if count > 0 then
		self:_buildNode(1, count)
	end
end

function TacRvoKdTree:query(agent, distance, maxNeighbors)
	self._neighborCount = 0
	self._maxNeighbors = maxNeighbors
	self._rangeSquared = distance * distance

	for index = #self._neighbors + 1, maxNeighbors do
		table.insert(self._neighbors, false)
		table.insert(self._neighborDistances, 0)
	end

	if self._agentCount > 0 and maxNeighbors > 0 then
		if self._useTree then
			self:_queryNode(agent, 1)
		else
			self:_queryLinear(agent)
		end
	end

	return self._neighbors, self._neighborCount
end

function TacRvoKdTree:_buildNode(first, last)
	self._nodeCount = self._nodeCount + 1

	local nodeIndex = self._nodeCount

	if nodeIndex > #self._nodes then
		table.insert(self._nodes, {})
	end

	local node = self._nodes[nodeIndex]
	local indices, agents = self._indices, self._agents
	local agent = agents[indices[first]]
	local minX, maxX, minZ, maxZ = agent.x, agent.x, agent.z, agent.z

	for index = first + 1, last do
		agent = agents[indices[index]]

		local x, z = agent.x, agent.z

		if x < minX then
			minX = x
		elseif maxX < x then
			maxX = x
		end

		if z < minZ then
			minZ = z
		elseif maxZ < z then
			maxZ = z
		end
	end

	node.first, node.last = first, last
	node.minX, node.maxX, node.minZ, node.maxZ = minX, maxX, minZ, maxZ

	if last - first + 1 > self._leafSize then
		local left, right = first, last

		if maxX - minX > maxZ - minZ then
			local split = (minX + maxX) * 0.5

			while left <= right do
				while left <= right and split > agents[indices[left]].x do
					left = left + 1
				end

				while left <= right and split <= agents[indices[right]].x do
					right = right - 1
				end

				if left < right then
					indices[left], indices[right] = indices[right], indices[left]
					left, right = left + 1, right - 1
				end
			end
		else
			local split = (minZ + maxZ) * 0.5

			while left <= right do
				while left <= right and split > agents[indices[left]].z do
					left = left + 1
				end

				while left <= right and split <= agents[indices[right]].z do
					right = right - 1
				end

				if left < right then
					indices[left], indices[right] = indices[right], indices[left]
					left, right = left + 1, right - 1
				end
			end
		end

		if left == first or last < left then
			left = math.floor((first + last + 1) * 0.5)
		end

		node.left = self:_buildNode(first, left - 1)
		node.right = self:_buildNode(left, last)
	end

	return nodeIndex
end

function TacRvoKdTree:_queryLinear(agent)
	local agents = self._agents
	local neighbors, distances = self._neighbors, self._neighborDistances
	local maxNeighbors = self._maxNeighbors
	local rangeSquared = self._rangeSquared
	local count = 0
	local ax, az = agent.x, agent.z

	for index = 1, self._agentCount do
		local other = agents[index]

		if other ~= agent then
			local dx, dz = other.x - ax, other.z - az
			local distanceSquared = dx * dx + dz * dz

			if distanceSquared < rangeSquared then
				if count < maxNeighbors then
					count = count + 1
				end

				local insertIndex = count

				while insertIndex > 1 and distanceSquared < distances[insertIndex - 1] do
					neighbors[insertIndex] = neighbors[insertIndex - 1]
					distances[insertIndex] = distances[insertIndex - 1]
					insertIndex = insertIndex - 1
				end

				neighbors[insertIndex], distances[insertIndex] = other, distanceSquared

				if count == maxNeighbors then
					rangeSquared = distances[count]
				end
			end
		end
	end

	self._neighborCount = count
	self._rangeSquared = rangeSquared
end

function TacRvoKdTree:_queryNode(agent, nodeIndex)
	local node = self._nodes[nodeIndex]

	if node.last - node.first + 1 <= self._leafSize then
		local agents, indices = self._agents, self._indices
		local neighbors, distances = self._neighbors, self._neighborDistances
		local maxNeighbors = self._maxNeighbors
		local rangeSquared = self._rangeSquared
		local count = self._neighborCount
		local ax, az = agent.x, agent.z

		for index = node.first, node.last do
			local other = agents[indices[index]]

			if other ~= agent then
				local dx, dz = other.x - ax, other.z - az
				local distanceSquared = dx * dx + dz * dz

				if distanceSquared < rangeSquared then
					if count < maxNeighbors then
						count = count + 1
					end

					local insertIndex = count

					while insertIndex > 1 and distanceSquared < distances[insertIndex - 1] do
						neighbors[insertIndex] = neighbors[insertIndex - 1]
						distances[insertIndex] = distances[insertIndex - 1]
						insertIndex = insertIndex - 1
					end

					neighbors[insertIndex], distances[insertIndex] = other, distanceSquared

					if count == maxNeighbors then
						rangeSquared = distances[count]
					end
				end
			end
		end

		self._neighborCount = count
		self._rangeSquared = rangeSquared

		return
	end

	local left, right = node.left, node.right
	local leftDistance = self._distanceSquared(self._nodes[left], agent.x, agent.z)
	local rightDistance = self._distanceSquared(self._nodes[right], agent.x, agent.z)

	if rightDistance <= leftDistance then
		left, right = right, left
		leftDistance, rightDistance = rightDistance, leftDistance
	end

	if leftDistance < self._rangeSquared then
		self:_queryNode(agent, left)
	end

	if rightDistance < self._rangeSquared then
		self:_queryNode(agent, right)
	end
end

function TacRvoKdTree._distanceSquared(node, x, z)
	local dx = node.minX - x

	if dx < 0 then
		dx = x - node.maxX

		if dx < 0 then
			dx = 0
		end
	end

	local dz = node.minZ - z

	if dz < 0 then
		dz = z - node.maxZ

		if dz < 0 then
			dz = 0
		end
	end

	return dx * dx + dz * dz
end

return TacRvoKdTree
