-- chunkname: @modules/logic/tac/battle/components/collision/TacCircleShapeComponent.lua

module("modules.logic.tac.battle.components.collision.TacCircleShapeComponent", package.seeall)

local TacCircleShapeComponent = class("TacCircleShapeComponent", QComponent)

function TacCircleShapeComponent:onSetData(radius, centerX, centerY)
	if radius == nil then
		local spriteConfig = TacBattleConfig.instance:getActorSpriteConfig(self.parent.data.chessType)

		radius = self.parent.data.attrConfig.collision_volume
		centerX, centerY = spriteConfig.centerX, spriteConfig.centerY
	end

	self.baseRadius = radius
	self._baseCenterX = centerX or 0
	self._baseCenterY = centerY or 0
	self.radius = radius
	self.centerX = self._baseCenterX
	self.centerY = self._baseCenterY
end

function TacCircleShapeComponent:onRegister()
	self:addEventCb(self.parent, TacBattleEvent.OnActorScaleChange_TacBattle, self._onScaleChanged, self)
end

function TacCircleShapeComponent:onEnable()
	self:_onScaleChanged(self.parent.data.scale)
end

function TacCircleShapeComponent:onDisable()
	self.baseRadius = nil
	self.radius = nil
	self._baseCenterX = nil
	self._baseCenterY = nil
	self.centerX = nil
	self.centerY = nil
end

function TacCircleShapeComponent:_onScaleChanged(scale)
	self.radius = self.baseRadius * scale
	self.centerX = self._baseCenterX * scale
	self.centerY = self._baseCenterY * scale

	self.world.spatialGrid:updateActor(self.parent, self.radius)
end

return TacCircleShapeComponent
