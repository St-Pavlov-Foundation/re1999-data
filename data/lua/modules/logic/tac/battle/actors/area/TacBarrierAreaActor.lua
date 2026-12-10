-- chunkname: @modules/logic/tac/battle/actors/area/TacBarrierAreaActor.lua

module("modules.logic.tac.battle.actors.area.TacBarrierAreaActor", package.seeall)

local TacBarrierAreaActor = class("TacBarrierAreaActor", TacActorBase)

function TacBarrierAreaActor:onInitData()
	TacBarrierAreaActor.super.onInitData(self)

	self.data = self:addComponentByObject(TacDataComponent.New())
	self.gameObject = self:addComponentByObject(TacGameObjectComponent.New())
	self.cue = self:addComponentByObject(TacCueComponent.New())
	self.shape = self:addComponentByObject(TacCircleShapeComponent.New())
	self.areaOverlap = self:addComponentByObject(TacAreaOverlapComponent.New())
end

function TacBarrierAreaActor:onSetData(uid, spawnParams)
	assert(spawnParams.campId ~= nil, "结界必须配置所属阵营")
	assert(spawnParams.barrierCapacity > 0, "结界耐久必须大于0")
	self.data:setData(uid, spawnParams.x, spawnParams.y, spawnParams.z)
	self.shape:setData(spawnParams.radius)
	self.cue:setData()
	self.areaOverlap:setData(spawnParams.campId, TacGasAssetEnum.TargetRelation.Ally)

	self._campId = spawnParams.campId
	self._remainingCapacity = spawnParams.barrierCapacity
	self._durationS = spawnParams.durationS
	self._cueTypes = spawnParams.cueTypes
end

function TacBarrierAreaActor:onEnable()
	self.cue:playCues(self._cueTypes, self.shape.baseRadius)
	self.areaOverlap:tickPostPhysics()
	self:destroy(self._durationS)
end

function TacBarrierAreaActor:tickPostPhysics()
	self.areaOverlap:tickPostPhysics()
end

function TacBarrierAreaActor:onDisable()
	self._campId = nil
	self._remainingCapacity = nil
	self._durationS = nil
	self._cueTypes = nil
end

function TacBarrierAreaActor:onRelease()
	self.gameObject = nil
	self.cue = nil
	self.shape = nil
	self.areaOverlap = nil

	TacBarrierAreaActor.super.onRelease(self)
end

function TacBarrierAreaActor:onComponentBeginOverlap(actor)
	if actor.data.campId ~= self._campId or not actor.health:isAlive() then
		return
	end

	actor.damageAbsorption:addAbsorber(self)
end

function TacBarrierAreaActor:onComponentEndOverlap(actor)
	if actor.damageAbsorption and not actor.damageAbsorption.isDispose then
		actor.damageAbsorption:removeAbsorber(self)
	end
end

function TacBarrierAreaActor:absorbDamage(damage)
	local absorbedDamage = math.min(damage, self._remainingCapacity)

	self._remainingCapacity = self._remainingCapacity - absorbedDamage

	if self._remainingCapacity <= 0 then
		self:destroy(0)
	end

	return damage - absorbedDamage
end

return TacBarrierAreaActor
