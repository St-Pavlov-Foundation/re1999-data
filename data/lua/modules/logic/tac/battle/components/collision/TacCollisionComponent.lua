-- chunkname: @modules/logic/tac/battle/components/collision/TacCollisionComponent.lua

module("modules.logic.tac.battle.components.collision.TacCollisionComponent", package.seeall)

local TacCollisionComponent = class("TacCollisionComponent", QComponent)

function TacCollisionComponent:onRegister()
	self:addEventCb(self.parent, TacBattleEvent.getAttributeChangeEvent(TacGasAssetEnum.Attribute.Mass), self._onMassChanged, self)
end

function TacCollisionComponent:_onMassChanged(mass)
	self.mass = mass

	if self.rigidbody then
		self.rigidbody.mass = mass
	end
end

function TacCollisionComponent:onEnable()
	self.mass = self.parent.attr:getValue(TacGasAssetEnum.Attribute.Mass)
	self._velocityStep = nil
end

function TacCollisionComponent:onDisable()
	if self.rigidbody then
		self:removeBody()
	end

	self.mass = nil
	self._velocity = nil
	self._velocityStep = nil
	self._position = nil
	self._positionStep = nil
end

function TacCollisionComponent:syncPosition()
	if self._positionStep == self.world.physicsSolver.stepId then
		return
	end

	local x, _, z = transformhelper.getPos(self._transform)

	self.parent.data:setPositionFromPhysics(x, z)
end

function TacCollisionComponent:getVelocity()
	local stepId = self.world.physicsSolver.stepId

	if self._velocityStep ~= stepId then
		self._velocity = self.rigidbody.velocity
		self._velocityStep = stepId
	end

	return self._velocity.x, self._velocity.z
end

function TacCollisionComponent:setVelocity(x, z)
	local velocity = self._velocity

	if not velocity then
		velocity = Vector3.New()
		self._velocity = velocity
	end

	velocity:Set(x, 0, z)

	self.rigidbody.velocity = velocity
	self._velocityStep = self.world.physicsSolver.stepId
end

function TacCollisionComponent:setPosition(x, y, z)
	local position = self._position

	if not position then
		position = Vector3.New()
		self._position = position
	end

	position:Set(x, y, z)

	self.rigidbody.position = position
	self._positionStep = self.world.physicsSolver.stepId
end

function TacCollisionComponent:addBody()
	local actor = self.parent

	self.rigidbody = actor.gameObject.go:GetComponent("Rigidbody")
	self._transform = actor.gameObject.transform
	self._colliderGo = gohelper.findChild(actor.gameObject.go, "scale")
	self._collider = self._colliderGo:GetComponent("SphereCollider")
	self._originalLayer = self._colliderGo.layer

	local layers = TacBattleEnum.PhysicsLayer
	local isPlayer = actor.data.campId == TacBattleAssetEnum.CampId.Player

	self._normalLayer = isPlayer and layers.Player or layers.Enemy
	self._ignoreAllyLayer = isPlayer and layers.PlayerCharge or layers.EnemyCharge
	self._originalExcludeLayers = self._collider.excludeLayers
	self._collider.excludeLayers = UnityEngine.LayerMask.New(bit.bor(self._originalExcludeLayers.value, bit.lshift(1, self._ignoreAllyLayer)))

	self:setIgnoreAllyCollision(false)

	self._collider.radius = actor.shape.baseRadius
	self.rigidbody.mass = self.mass

	self:setPosition(actor.data:getPosition())
	self:setSimulationEnabled(self.world.simulation:isRunning())

	self._collider.enabled = true
end

function TacCollisionComponent:setSimulationEnabled(enabled)
	self.rigidbody.isKinematic = not enabled
	self._velocityStep = nil
end

function TacCollisionComponent:setIgnoreAllyCollision(enabled)
	if not self._colliderGo then
		return
	end

	local layer = enabled and self._ignoreAllyLayer or self._normalLayer

	if self._currentLayer == layer then
		return
	end

	self._colliderGo.layer = layer
	self._currentLayer = layer
end

function TacCollisionComponent:removeBody()
	self:syncPosition()
	self.parent.impulse:stopImpulse()

	self._collider.enabled = false

	self:setSimulationEnabled(false)

	self._colliderGo.layer = self._originalLayer
	self._collider.excludeLayers = self._originalExcludeLayers
	self.rigidbody = nil
	self._transform = nil
	self._velocity = nil
	self._velocityStep = nil
	self._position = nil
	self._positionStep = nil
	self._collider = nil
	self._colliderGo = nil
	self._originalLayer = nil
	self._originalExcludeLayers = nil
	self._normalLayer = nil
	self._ignoreAllyLayer = nil
	self._currentLayer = nil
end

return TacCollisionComponent
