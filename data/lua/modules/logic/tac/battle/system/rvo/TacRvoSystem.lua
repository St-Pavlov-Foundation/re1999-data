-- chunkname: @modules/logic/tac/battle/system/rvo/TacRvoSystem.lua

module("modules.logic.tac.battle.system.rvo.TacRvoSystem", package.seeall)

local TacRvoSystem = class("TacRvoSystem", QComponent)

function TacRvoSystem:onInitData()
	self.neighborDistance = 15
	self.maxNeighbors = 10
	self.timeHorizon = 0.5
	self.lockTimeAfterAvoid = 0.2
	self.lockTimeAfterClean = 0.001
	self.enableSidePreference = true
	self._agents = {}
	self._moverIndices = {}
	self._kdTree = TacRvoKdTree.New()
	self._solver = TacRvoSolver.New()
end

function TacRvoSystem:tickPrePhysics(dt)
	local actors = self.world.actorMgr:getAliveCharacterList()
	local count = #actors

	if count == 0 or dt <= 0 then
		return
	end

	local agents = self._agents
	local movers = self._moverIndices
	local enableSidePreference = self.enableSidePreference
	local moverCount, solveCount = 0, 0

	for index = 1, count do
		local actor = actors[index]
		local agent = agents[index]

		if not agent then
			agent = {}
			agents[index] = agent
		end

		local data, move = actor.data, actor.move
		local preferredX, preferredZ = move.velocityX, move.velocityZ

		agent.x, agent.z = data.x, data.z
		agent.radius = actor.shape.radius

		if actor.impulse:isApplyingImpulse() then
			agent.hasImpulse, agent.canAvoid, agent.locked = true, false, true
			agent.velocityX, agent.velocityZ = actor.impulse.velocityX, actor.impulse.velocityZ
		elseif preferredX ~= 0 or preferredZ ~= 0 then
			moverCount = moverCount + 1
			movers[moverCount] = index

			local directMove = move.isDirectMoving == true
			local lockTime = move.avoidanceLockTime - dt

			if lockTime < 0 then
				lockTime = 0
			end

			agent.hasImpulse, agent.canAvoid = false, true
			agent.directMove = directMove
			agent.preferredX, agent.preferredZ = preferredX, preferredZ
			agent.avoidanceSide = enableSidePreference and not directMove and move.avoidanceSide or 0
			agent.lockTime = lockTime
			agent.lockX, agent.lockZ = move.avoidanceVelocityX, move.avoidanceVelocityZ
			agent.locked = directMove or lockTime > 0
			agent.newLockTime = 0
			agent.velocityX, agent.velocityZ = actor.collision:getVelocity()

			if not agent.locked then
				solveCount = solveCount + 1
			end
		else
			agent.hasImpulse, agent.canAvoid, agent.locked = false, false, false
			agent.velocityX, agent.velocityZ = 0, 0
		end
	end

	if solveCount > 0 then
		self._kdTree:build(agents, count, solveCount)
	end

	local edges = self.world.mapMgr.boundaryEdges

	for moverIndex = 1, moverCount do
		local agent = agents[movers[moverIndex]]

		if agent.directMove then
			agent.newVelocityX, agent.newVelocityZ = agent.preferredX, agent.preferredZ
		elseif agent.locked then
			agent.newVelocityX, agent.newVelocityZ = agent.lockX, agent.lockZ
			agent.newLockTime = agent.lockTime
		else
			local neighbors, neighborCount = self._kdTree:query(agent, self.neighborDistance, self.maxNeighbors)
			local x, z, side = self._solver:solve(agent, neighbors, neighborCount, self.timeHorizon, edges, agent.avoidanceSide)

			agent.newVelocityX, agent.newVelocityZ = x, z
			agent.avoidanceSide = side

			if math.abs(x - agent.preferredX) > 0.0001 or math.abs(z - agent.preferredZ) > 0.0001 then
				agent.newLockTime = self.lockTimeAfterAvoid
			else
				agent.newLockTime = self.lockTimeAfterClean
			end
		end

		agent.velocityX, agent.velocityZ = agent.newVelocityX, agent.newVelocityZ
		agent.locked = true
	end

	for index = 1, count do
		local agent = agents[index]
		local actor = actors[index]
		local move = actor.move

		if agent.canAvoid then
			local newVelocityX, newVelocityZ = agent.newVelocityX, agent.newVelocityZ

			move.avoidanceLockTime = agent.newLockTime
			move.avoidanceVelocityX, move.avoidanceVelocityZ = newVelocityX, newVelocityZ
			move.avoidanceSide = enableSidePreference and agent.avoidanceSide or 0

			actor.collision:setVelocity(newVelocityX, newVelocityZ)
			actor.data:setDirection(newVelocityX)
		else
			move.avoidanceLockTime, move.avoidanceSide = 0, 0
			move.avoidanceVelocityX, move.avoidanceVelocityZ = 0, 0

			if not agent.hasImpulse then
				actor.collision:setVelocity(0, 0)
			end
		end
	end
end

function TacRvoSystem:onRelease()
	self._agents = nil
	self._moverIndices = nil
	self._kdTree = nil
	self._solver = nil
end

return TacRvoSystem
