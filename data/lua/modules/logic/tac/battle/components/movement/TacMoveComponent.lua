-- chunkname: @modules/logic/tac/battle/components/movement/TacMoveComponent.lua

module("modules.logic.tac.battle.components.movement.TacMoveComponent", package.seeall)

local TacMoveComponent = class("TacMoveComponent", QComponent)

function TacMoveComponent:onSetData()
	self.velocityX = 0
	self.velocityY = 0
	self.velocityZ = 0
end

function TacMoveComponent:onDisable()
	self.velocityX = nil
	self.velocityY = nil
	self.velocityZ = nil
end

function TacMoveComponent:setVelocity(x, y, z)
	self.velocityX = x
	self.velocityY = y
	self.velocityZ = z
end

function TacMoveComponent:stopMovementImmediately()
	self:setVelocity(0, 0, 0)
end

return TacMoveComponent
