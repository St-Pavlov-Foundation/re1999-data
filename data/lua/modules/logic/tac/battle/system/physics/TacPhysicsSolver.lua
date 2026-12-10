-- chunkname: @modules/logic/tac/battle/system/physics/TacPhysicsSolver.lua

module("modules.logic.tac.battle.system.physics.TacPhysicsSolver", package.seeall)

local TacPhysicsSolver = class("TacPhysicsSolver", QComponent)

function TacPhysicsSolver:onInitData()
	self.stepId = 0
	self._previousSimulationMode = nil
end

function TacPhysicsSolver:onEnable()
	self._previousSimulationMode = UnityEngine.Physics.simulationMode
	UnityEngine.Physics.simulationMode = UnityEngine.SimulationMode.Script
end

function TacPhysicsSolver:tickPhysics(dt)
	UnityEngine.Physics.SyncTransforms()
	UnityEngine.Physics.Simulate(dt)

	self.stepId = self.stepId + 1

	for _, actor in ipairs(self.world.actorMgr:getAliveCharacterList()) do
		actor.collision:syncPosition()
		actor.impulse:tickPostPhysics()
	end

	self.world.spatialGrid:sync()
end

function TacPhysicsSolver:onUnregister()
	UnityEngine.Physics.simulationMode = self._previousSimulationMode
	self._previousSimulationMode = nil
end

function TacPhysicsSolver:onRelease()
	self.stepId = nil
end

return TacPhysicsSolver
