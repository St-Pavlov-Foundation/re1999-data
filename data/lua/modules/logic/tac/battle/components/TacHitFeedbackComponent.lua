-- chunkname: @modules/logic/tac/battle/components/TacHitFeedbackComponent.lua

module("modules.logic.tac.battle.components.TacHitFeedbackComponent", package.seeall)

local TacHitFeedbackComponent = class("TacHitFeedbackComponent", QComponent)

function TacHitFeedbackComponent:onInitData()
	self._shape = {
		active = false,
		tier = 0,
		y = 0,
		x = 0,
		readyTime = 0
	}
	self._flash = {
		active = false,
		weight = 0,
		tier = 0,
		readyTime = 0
	}
	self._time = 0
	self._lastPeriodicTime = -math.huge
	self._pendingRatio = 0
	self._pendingPeriodic = false
	self._pendingFatal = false
	self.lastDamageRatio = 0
	self.lastTier = 0
end

function TacHitFeedbackComponent:onRegister()
	self:addEventCb(self.parent, TacBattleEvent.OnDamageApplied_TacBattle, self._onDamageApplied, self)
	self:addEventCb(self.world, TacBattleEvent.OnActorDead_TacBattle, self._onActorDead, self)
end

function TacHitFeedbackComponent:onEnable()
	self._dead = not self.parent.health:isAlive()
	self._isResting = false
	self._lastPeriodicTime = -math.huge
	self.lastDamageRatio, self.lastTier = 0, 0

	if self.world and self.world.simulation then
		self.world.simulation:registerHitFeedback(self)
	end
end

function TacHitFeedbackComponent:onUnregister()
	if self.world and self.world.simulation then
		self.world.simulation:unregisterHitFeedback(self)
	end
end

function TacHitFeedbackComponent:onDisable()
	self:_reset()
end

function TacHitFeedbackComponent:onRelease()
	self:_reset()

	self._shape = nil
	self._flash = nil
end

function TacHitFeedbackComponent:_reset()
	self:_wake()

	self._pendingRatio = 0
	self._pendingPeriodic = false
	self._pendingFatal = false
	self._shape.active, self._shape.x, self._shape.y = false, 0, 0
	self._flash.active, self._flash.weight = false, 0
	self._shape.readyTime, self._flash.readyTime = self._time, self._time

	self:_applyFeedback()
	self.parent.gameObject:flushMaterialPropertyBlock()
end

function TacHitFeedbackComponent:_onActorDead(actor)
	if actor ~= self.parent then
		return
	end

	self._dead = true

	self:_reset()
end

function TacHitFeedbackComponent:_onDamageApplied(damage, _casterUid, _isCounterDamage, operationType, casterCampId, isSameCamp, maxHpBeforeDamage, isPeriodicDamage, isKill)
	if damage <= 0 or operationType ~= TacGasAssetEnum.GameplayEffectOperationType.Damage then
		return
	end

	if not casterCampId or isSameCamp then
		return
	end

	if self._dead and not isKill then
		return
	end

	self:_wake()

	if isPeriodicDamage then
		self._pendingPeriodic = true
	else
		self._pendingRatio = self._pendingRatio + damage / maxHpBeforeDamage
	end

	self._pendingFatal = self._pendingFatal or isKill
end

function TacHitFeedbackComponent:_rest()
	self._isResting = true
	self._restAnimTime = self.world.simulation.animTime

	self.world.simulation:unregisterHitFeedback(self)
end

function TacHitFeedbackComponent:_wake()
	if self._isResting then
		self._isResting = false
		self._time = self._time + self.world.simulation.animTime - self._restAnimTime

		if self.isEnable and self.world and self.world.simulation then
			self.world.simulation:registerHitFeedback(self)
		end
	end
end

function TacHitFeedbackComponent:tickPresentation(dt)
	if self._isResting then
		return
	end

	local data = self.parent.data

	if not self.isEnable or not TacHitFeedbackAsset.enabled or not data.visible or not self.world.simulation:isRunning() then
		if self._pendingRatio > 0 or self._pendingPeriodic or self._shape.active or self._flash.active then
			self:_reset()
		end

		return
	end

	local feedback = TacHitFeedbackAsset.feedbackByChessType[data.chessType]
	local colorEnabled = TacHitFeedbackAsset.colorEnabled and (not feedback or feedback.colorEnabled ~= false)

	if not TacHitFeedbackAsset.shapeEnabled and self._shape.active then
		self:_finishShape()
	end

	if not colorEnabled and self._flash.active then
		self:_finishFlash()
	end

	if dt <= 0 then
		self:_applyFeedback()

		return
	end

	self._time = self._time + dt

	if not self._shape.active and not self._flash.active and self._pendingRatio <= 0 and not self._pendingPeriodic then
		if self:_applyFeedback() then
			self:_rest()
		end

		return
	end

	self:_advanceShape(dt)
	self:_advanceFlash(dt)
	self:_consumePendingDamage(feedback, colorEnabled)
	self:_applyFeedback()
end

function TacHitFeedbackComponent:_consumePendingDamage(feedback, colorEnabled)
	local ratio = self._pendingRatio
	local tier = 0

	if ratio > 0 then
		tier = self:_getTier(ratio)
		self.lastDamageRatio, self.lastTier = ratio, tier

		if tier > 0 and TacHitFeedbackAsset.shapeEnabled and not self._dead and not self._pendingFatal then
			self:_requestShape(tier, feedback)
		end
	end

	if colorEnabled then
		if tier > 0 or ratio > 0 and self._pendingFatal then
			self:_requestFlash(math.max(tier, 1), false, self._pendingFatal)
		elseif self._pendingPeriodic then
			self:_requestFlash(0, true, self._pendingFatal)
		end
	end

	self._pendingRatio = 0
	self._pendingPeriodic = false
	self._pendingFatal = false
end

function TacHitFeedbackComponent:_getTier(ratio)
	local tiers = TacHitFeedbackAsset.tiers

	for index = #tiers, 1, -1 do
		if ratio >= tiers[index].minRatio then
			return index
		end
	end

	return 0
end

function TacHitFeedbackComponent:_requestShape(tier, feedback)
	local state, now = self._shape, self._time

	if now < state.readyTime then
		return
	end

	local active = state.active
	local minUpgradeDuration = feedback and feedback.minShapeUpgradeDuration or TacHitFeedbackAsset.minShapeUpgradeDuration

	if active and (tier <= state.tier or now + minUpgradeDuration > state.windowEnd) then
		return
	end

	local settings = TacHitFeedbackAsset.tiers[tier]

	state.windowEnd = active and state.windowEnd or now + TacHitFeedbackAsset.shapeWindow

	local duration = math.min(settings.shapeDuration, state.windowEnd - now)

	if duration <= 0 then
		return
	end

	state.active, state.tier, state.elapsed = true, tier, 0
	state.duration = duration
	state.fromX, state.fromY = state.x, state.y

	local shapeTiers = feedback and feedback.shapeTiers
	local shape = shapeTiers and shapeTiers[tier] or settings

	state.peakX, state.peakY = shape.width, -shape.height
	state.blendDuration = 0

	if active then
		state.blendDuration = feedback and feedback.upgradeBlendDuration or math.min(TacHitFeedbackAsset.upgradeBlendDuration, duration * 0.25)
	end

	state.holdDuration = math.min(settings.shapeHoldDuration, (duration - state.blendDuration) * 0.5)
	state.reboundRatio = settings.reboundRatio

	if not active then
		state.x, state.y = state.peakX, state.peakY
	end
end

function TacHitFeedbackComponent:_advanceShape(dt)
	local state = self._shape

	if not state.active then
		return
	end

	state.elapsed = state.elapsed + dt

	if state.elapsed >= state.duration or self._time >= state.windowEnd then
		self:_finishShape()

		return
	end

	if state.elapsed < state.blendDuration then
		local t = self:_smooth(state.elapsed / state.blendDuration)

		state.x = state.fromX + (state.peakX - state.fromX) * t
		state.y = state.fromY + (state.peakY - state.fromY) * t

		return
	end

	local holdDuration = state.holdDuration
	local elapsed = state.elapsed - state.blendDuration

	if elapsed < holdDuration then
		state.x, state.y = state.peakX, state.peakY

		return
	end

	local t = (elapsed - holdDuration) / (state.duration - state.blendDuration - holdDuration)
	local reboundRatio = state.reboundRatio
	local factor

	if t < TacHitFeedbackAsset.reboundPoint then
		factor = 1 - (1 + reboundRatio) * self:_smooth(t / TacHitFeedbackAsset.reboundPoint)
	else
		factor = -reboundRatio * (1 - self:_smooth((t - TacHitFeedbackAsset.reboundPoint) / (1 - TacHitFeedbackAsset.reboundPoint)))
	end

	state.x, state.y = state.peakX * factor, state.peakY * factor
end

function TacHitFeedbackComponent:_finishShape()
	local state = self._shape

	state.active, state.x, state.y = false, 0, 0
	state.readyTime = self._time + TacHitFeedbackAsset.shapeRest
end

function TacHitFeedbackComponent:_smooth(t)
	return t * t * (3 - 2 * t)
end

function TacHitFeedbackComponent:_requestFlash(tier, periodic, fatal)
	local state, now = self._flash, self._time

	if periodic and (now - self._lastPeriodicTime < TacHitFeedbackAsset.periodicInterval or state.active and not state.periodic) then
		return
	end

	if not fatal then
		if now < state.readyTime then
			return
		end

		if state.active and (tier < state.tier or tier == state.tier and now - state.startTime < TacHitFeedbackAsset.colorRetriggerInterval) then
			return
		end
	end

	local settings = not periodic and TacHitFeedbackAsset.tiers[tier] or nil
	local duration = settings and settings.flashDuration or TacHitFeedbackAsset.periodicDuration

	state.windowEnd = state.active and state.windowEnd or now + TacHitFeedbackAsset.colorWindow

	if fatal then
		duration = math.min(duration, TacHitFeedbackAsset.fatalFlashDuration)
		state.windowEnd = now + duration
	else
		duration = math.min(duration, state.windowEnd - now)
	end

	if duration <= 0 then
		return
	end

	state.active, state.tier, state.periodic = true, tier, periodic
	state.startTime, state.elapsed, state.duration = now, 0, duration
	state.peakWeight = settings and settings.flashWeight or TacHitFeedbackAsset.periodicWeight
	state.weight = state.peakWeight

	local color = periodic and TacHitFeedbackAsset.periodicColor or TacHitFeedbackAsset.directColor

	state.r, state.g, state.b = color[1], color[2], color[3]

	if periodic then
		self._lastPeriodicTime = now
	end
end

function TacHitFeedbackComponent:_advanceFlash(dt)
	local state = self._flash

	if not state.active then
		return
	end

	state.elapsed = state.elapsed + dt

	if state.elapsed >= state.duration or self._time >= state.windowEnd then
		self:_finishFlash()

		return
	end

	local t = 1 - state.elapsed / state.duration

	state.weight = state.peakWeight * t * t
end

function TacHitFeedbackComponent:_finishFlash()
	local state = self._flash

	state.active, state.weight = false, 0
	state.readyTime = self._time + TacHitFeedbackAsset.colorRest
end

function TacHitFeedbackComponent:_applyFeedback()
	local shape, flash = self._shape, self._flash
	local gameObject = self.parent.gameObject
	local applied = gameObject:setHitFeedbackScale(1 + shape.x, 1 + shape.y)

	gameObject:setHitFlash(flash.r or 1, flash.g or 0.96, flash.b or 0.9, flash.weight)

	return applied
end

return TacHitFeedbackComponent
