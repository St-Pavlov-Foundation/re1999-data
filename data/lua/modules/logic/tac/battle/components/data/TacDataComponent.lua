-- chunkname: @modules/logic/tac/battle/components/data/TacDataComponent.lua

module("modules.logic.tac.battle.components.data.TacDataComponent", package.seeall)

local TacDataComponent = class("TacDataComponent", QComponent)

function TacDataComponent:onSetData(uid, x, y, z)
	self.uid = uid
	self.x = x or 0
	self.y = y or 0
	self.z = z or 0
	self.visible = true
	self.scale = 1
	self.directionX = 0
	self.directionY = 0
	self.directionZ = 0
	self.flipX = false
end

function TacDataComponent:onDisable()
	self.uid = nil
	self.x = nil
	self.y = nil
	self.z = nil
	self.visible = nil
	self.scale = nil
	self.directionX = nil
	self.directionY = nil
	self.directionZ = nil
	self.flipX = nil
end

function TacDataComponent:setDirection(directionX)
	if directionX ~= 0 then
		self.flipX = directionX > 0
	end
end

function TacDataComponent:setVisible(visible)
	self.visible = visible
end

function TacDataComponent:setPosition(x, y, z)
	self.x = x
	self.y = y
	self.z = z
end

function TacDataComponent:getPosition()
	return self.x, self.y, self.z
end

function TacDataComponent:getPositionXZ()
	return self.x, self.z
end

function TacDataComponent:setPositionXZ(x, z)
	self.x = x
	self.z = z
end

return TacDataComponent
