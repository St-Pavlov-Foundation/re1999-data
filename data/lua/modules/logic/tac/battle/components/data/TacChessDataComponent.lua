-- chunkname: @modules/logic/tac/battle/components/data/TacChessDataComponent.lua

module("modules.logic.tac.battle.components.data.TacChessDataComponent", package.seeall)

local TacChessDataComponent = class("TacChessDataComponent", TacDataComponent)

function TacChessDataComponent:onInitData(chessType)
	TacChessDataComponent.super.onInitData(self)

	self.chessType = chessType
	self.config = TacBattleConfig.instance:getUnitConfig(chessType)
	self.abilityIds = string.splitToNumber(self.config.abilitys, "#")
end

function TacChessDataComponent:onSetData(uid, campId, chessData, x, y, z)
	assert(chessData.chessType == self.chessType, "棋子类型与对象池不一致")
	TacChessDataComponent.super.onSetData(self, uid, x, y, z)

	self.campId = campId

	self:setDirection(campId == TacBattleAssetEnum.CampId.Player and 1 or -1)

	self.chessData = chessData
	self.level = chessData.level
	self.attrConfig = TacBattleConfig.instance:getUnitAttributeConfig(self.chessType, self.level)
end

function TacChessDataComponent:onRegister()
	self:addEventCb(self.parent, TacBattleEvent.getAttributeChangeEvent(TacGasAssetEnum.Attribute.Size), self._onSizeChanged, self)
end

function TacChessDataComponent:onEnable()
	self:_onSizeChanged(self.parent.attr:getValue(TacGasAssetEnum.Attribute.Size))
end

function TacChessDataComponent:onDisable()
	self.campId = nil
	self.chessData = nil
	self.level = nil
	self.attrConfig = nil

	TacChessDataComponent.super.onDisable(self)
end

function TacChessDataComponent:onRelease()
	self.chessType = nil
	self.config = nil
	self.abilityIds = nil
end

function TacChessDataComponent:_onSizeChanged(size)
	local scale = size * TacBattleEnum.ActorScale

	if self.scale == scale then
		return
	end

	self.scale = scale

	self.parent:dispatchEvent(TacBattleEvent.OnActorScaleChange_TacBattle, scale)
end

function TacChessDataComponent:setPosition(x, y, z)
	if self.x == x and self.y == y and self.z == z then
		return
	end

	TacChessDataComponent.super.setPosition(self, x, y, z)
	self.parent.gameObject:setPosition(x, y, z)

	local collision = self.parent.collision

	if collision.rigidbody then
		collision:setPosition(x, y, z)
	end

	self.world.spatialGrid:updateActor(self.parent, self.parent.shape.radius)
	self.parent:dispatchEvent(TacBattleEvent.OnActorPositionChange_TacBattle)
end

function TacChessDataComponent:setPositionXZ(x, z)
	self:setPosition(x, self.y, z)
end

function TacChessDataComponent:setPositionFromPhysics(x, z)
	if self.x == x and self.z == z then
		return
	end

	self.x, self.z = x, z

	self.parent:dispatchEvent(TacBattleEvent.OnActorPositionChange_TacBattle)
end

function TacChessDataComponent:isEnemy(otherCampId)
	return self.campId ~= otherCampId
end

return TacChessDataComponent
