-- chunkname: @modules/logic/tac/battle/actors/area/TacIntimidationAreaActor.lua

module("modules.logic.tac.battle.actors.area.TacIntimidationAreaActor", package.seeall)

local TacIntimidationAreaActor = class("TacIntimidationAreaActor", TacActorBase)

function TacIntimidationAreaActor:onInitData()
	TacIntimidationAreaActor.super.onInitData(self)

	self._targetFilter = {
		overlap = true,
		relation = TacGasAssetEnum.TargetRelation.Enemy
	}
	self._targets = {}
	self._effectSpecs = {}
	self.data = self:addComponentByObject(TacDataComponent.New())
	self.gameObject = self:addComponentByObject(TacGameObjectComponent.New())
	self.cue = self:addComponentByObject(TacCueComponent.New())
	self.shape = self:addComponentByObject(TacCircleShapeComponent.New())
end

function TacIntimidationAreaActor:onSetData(uid, spawnParams)
	self.data:setData(uid, spawnParams.x, spawnParams.y, spawnParams.z)
	self.shape:setData(spawnParams.radius)
	self.cue:setData()

	self._durationS = spawnParams.durationS
	self._intervalS = spawnParams.intervalS
	self._cueTypes = spawnParams.cueTypes

	local effectSpecs = self._effectSpecs

	tabletool.clear(effectSpecs)

	if spawnParams.effectSpecs then
		for index, effectSpec in ipairs(spawnParams.effectSpecs) do
			effectSpecs[index] = effectSpec

			effectSpec:addReference()
		end
	end
end

function TacIntimidationAreaActor:onEnable()
	self.cue:playCues(self._cueTypes, self.shape.baseRadius)

	local spreadS = math.min(0.2, self._intervalS * 0.4)
	local offsetS = self.data.uid % 6 / 6 * spreadS

	if offsetS > 0 then
		self:runDelay(self._onFirstApply, self, self._intervalS - offsetS)
	else
		self:runRepeat(self._applyEffects, self, self._intervalS, true)
	end

	self:destroy(self._durationS)
end

function TacIntimidationAreaActor:onDisable()
	self._durationS = nil
	self._intervalS = nil
	self._cueTypes = nil

	tabletool.clear(self._targets)

	for index = 1, #self._effectSpecs do
		self._effectSpecs[index]:removeReference()

		self._effectSpecs[index] = nil
	end
end

function TacIntimidationAreaActor:onRelease()
	self._effectSpecs = nil
	self._targets = nil
	self._targetFilter = nil
	self.gameObject = nil
	self.cue = nil
	self.shape = nil
end

function TacIntimidationAreaActor:_onFirstApply()
	self:_applyEffects()

	if self.isEnable then
		self:runRepeat(self._applyEffects, self, self._intervalS, true)
	end
end

function TacIntimidationAreaActor:_applyEffects()
	local effectSpecs = self._effectSpecs
	local query = self.world.targetQuery
	local campId = effectSpecs[1].casterCampId
	local targets = query:collectCircle(campId, self.data.x, self.data.z, self.shape.radius, self._targetFilter, nil, self._targets)

	for _, actor in ipairs(targets) do
		if query:isAlive(actor) then
			for _, effectSpec in ipairs(effectSpecs) do
				actor.effect:applyEffectSpecToSelf(effectSpec)

				if not query:isAlive(actor) then
					break
				end
			end
		end
	end
end

return TacIntimidationAreaActor
