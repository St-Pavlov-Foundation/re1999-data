-- chunkname: @modules/logic/tac/battle/actors/area/TacMultiHitAreaActor.lua

module("modules.logic.tac.battle.actors.area.TacMultiHitAreaActor", package.seeall)

local TacMultiHitAreaActor = class("TacMultiHitAreaActor", TacActorBase)

TacMultiHitAreaActor.PhaseSpreadSlots = 6
TacMultiHitAreaActor.PhaseSpreadStepS = 0.017

function TacMultiHitAreaActor:onInitData()
	TacMultiHitAreaActor.super.onInitData(self)

	self._statusApplied = {}
	self._targetFilter = {
		relation = TacGasAssetEnum.TargetRelation.Enemy
	}
	self._targets = {}
	self.data = self:addComponentByObject(TacDataComponent.New())
	self.gameObject = self:addComponentByObject(TacGameObjectComponent.New())
	self.cue = self:addComponentByObject(TacCueComponent.New())
end

function TacMultiHitAreaActor:onSetData(uid, spawnParams)
	self.data:setData(uid, spawnParams.x, spawnParams.y, spawnParams.z)
	self.cue:setData()

	self._impactTimesS = spawnParams.impactTimesS
	self._cueType = spawnParams.cueType
	self._targetArea = spawnParams.targetArea
	self._forwardX = spawnParams.forwardX
	self._damageSpec = spawnParams.damageSpec
	self._statusSpec = spawnParams.statusSpec
	self._campId = spawnParams.damageSpec.casterCampId

	if self._damageSpec then
		self._damageSpec:addReference()
	end

	if self._statusSpec then
		self._statusSpec:addReference()
	end

	self._startTimeS = nil
	self._nextImpact = 1

	local baseOffsetS = spawnParams.impactTimeOffsetS or 0
	local phaseOffsetS = uid % TacMultiHitAreaActor.PhaseSpreadSlots * TacMultiHitAreaActor.PhaseSpreadStepS

	self._impactTimeOffsetS = baseOffsetS + phaseOffsetS
	self._endTimeS = math.max(TacCueAsset[self._cueType].duration, self._impactTimesS[#self._impactTimesS] + self._impactTimeOffsetS)
end

function TacMultiHitAreaActor:onEnable()
	self._startTimeS = self.world.simulation.elapsedTime

	self.cue:playCue(self._cueType, self._targetArea.shape.radius)
	self:_advanceSequence()
end

function TacMultiHitAreaActor:onDisable()
	self:_releaseImpactData()

	self._impactTimesS = nil
	self._cueType = nil
	self._targetArea = nil
	self._forwardX = nil
	self._campId = nil
	self._startTimeS = nil
	self._nextImpact = nil
	self._impactTimeOffsetS = nil
	self._endTimeS = nil
end

function TacMultiHitAreaActor:onRelease()
	self._damageSpec = nil
	self._statusSpec = nil
	self._statusApplied = nil
	self._targets = nil
	self._targetFilter = nil
	self.data = nil
	self.gameObject = nil
	self.cue = nil
end

function TacMultiHitAreaActor:_advanceSequence()
	local elapsedS = self.world.simulation.elapsedTime - self._startTimeS
	local impactTimesS = self._impactTimesS
	local impactCount = #impactTimesS

	while impactCount >= self._nextImpact do
		local impactTime = impactTimesS[self._nextImpact] + self._impactTimeOffsetS

		if impactTime > elapsedS + 1e-07 then
			self:runDelay(self._advanceSequence, self, impactTime - elapsedS)

			return
		end

		self._nextImpact = self._nextImpact + 1

		self:_applyImpact()
	end

	self:_releaseImpactData()
	self:destroy(math.max(0, self._endTimeS - elapsedS))
end

function TacMultiHitAreaActor:_applyImpact()
	local query = self.world.targetQuery
	local targets = query:collectArea(self._campId, self._targetArea, self.data.x, self.data.z, self._forwardX, self._targetFilter, self._targets)
	local damageSpec = self._damageSpec
	local statusSpec = self._statusSpec
	local statusApplied = self._statusApplied

	for _, target in ipairs(targets) do
		if query:isAlive(target) then
			target.effect:applyEffectSpecToSelf(damageSpec)

			if statusSpec then
				local targetUid = target.data.uid

				if not statusApplied[targetUid] and query:isAlive(target) then
					statusApplied[targetUid] = true

					target.effect:applyEffectSpecToSelf(statusSpec)
				end
			end
		end
	end
end

function TacMultiHitAreaActor:_releaseImpactData()
	tabletool.clear(self._statusApplied)
	tabletool.clear(self._targets)

	if self._damageSpec then
		self._damageSpec:removeReference()

		self._damageSpec = nil
	end

	if self._statusSpec then
		self._statusSpec:removeReference()

		self._statusSpec = nil
	end
end

return TacMultiHitAreaActor
