-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_30004.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_30004", package.seeall)

local TacAbilityBlueprint_30004 = class("TacAbilityBlueprint_30004", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_30004:ctor(abilityDefine)
	TacAbilityBlueprint_30004.super.ctor(self, abilityDefine)

	self.chargeTimeout = 3
	self.chargeHitTime = 0.3333333333333333
	self.speedUpdateInterval = 0.2
	self.contactCheckInterval = 0.2
	self.contactTolerance = 0.1
	self._impactScratch = {}
	self._reverseImpactScratch = {}
end

function TacAbilityBlueprint_30004:createBlueprint()
	local preparation = QBPNode_Repeat.New(0, nil, true)

	preparation:addRepeat(self, self._updatePreparation)

	local charge = QBPNode_Repeat.New(0, nil, true)

	charge:addRepeat(self, self._updateCharge)

	local sequence = QBPNode_Sequence.New()

	sequence:addNode(QBPNode_Action.New(self, self._startPreparation, QBPEnum.ActionMode.Context))
	sequence:addNode(preparation)
	sequence:addNode(QBPNode_Action.New(self, self._startCharge, QBPEnum.ActionMode.Context))
	sequence:addNode(charge)
	sequence:addNode(QBPNode_Action.New(self, self._waitChargeAnimationEnd, QBPEnum.ActionMode.Context))

	local endNode = QBPNode_Stop.New()

	endNode:next(QBPNode_Action.New(self, self._finishCharge, QBPEnum.ActionMode.Context))

	local eventType = TacBattleEnum.GameplayTagEventType.Added
	local deadEvent = TacBattleEvent.getOnGameplayTagEvent(TacGasAssetEnum.Tag.Dead, eventType)
	local targetDeadNode = QBPNode_EventEntry_Ability.New(deadEvent, true, TacBattleEnum.AbilityEventSource.Target)

	targetDeadNode:next(QBPNode_Action.New(self, self._onTargetDead, QBPEnum.ActionMode.Context))

	local rootNode = QBPNode_EventEntry_Ability.New(TacBattleEvent.getOnGameplayTagEvent(TacGasAssetEnum.Tag.Root, eventType))

	rootNode:next(QBPNode_EventSend_AbilityEnd.New())

	local stunNode = QBPNode_EventEntry_Ability.New(TacBattleEvent.getOnGameplayTagEvent(TacGasAssetEnum.Tag.Stun, eventType))

	stunNode:next(QBPNode_EventSend_AbilityEnd.New())

	return QBPNode_Start.New(sequence), endNode, rootNode, stunNode, targetDeadNode
end

function TacAbilityBlueprint_30004:_startPreparation(context)
	local actor = context.context.caster
	local target = actor.world.targetQuery:getAliveActor(context.context.targetUid)

	if not self:_canContinue(actor) or not target then
		return context:requestStopAbility(false)
	end

	local dataMap = context.handler.dataMap

	dataMap.levelAsset = self.abilityDefine:getLevelAsset(context.context.spec.level)
	dataMap.targetUid = target.data.uid
	dataMap.targetX, dataMap.targetZ = target.data:getPositionXZ()
	dataMap.targetRadius = target.shape.radius
	dataMap.preparationStartTime = actor.world.simulation.elapsedTime
	dataMap.nextSpeedUpdateTime = dataMap.preparationStartTime + self.speedUpdateInterval

	actor.ai:setPreferredTargetUid(nil)

	if actor.tag:hasTag(TacGasAssetEnum.Tag.CavalryChargeGrowth) then
		local growthSpec = actor.world.gameplayAbilitySystem:createEffectSpec(self.abilityDefine.effectDefines.growth, actor, self.abilityDefine)

		actor.effect:applyEffectSpecToSelf(growthSpec)
	end

	local effectSpec = actor.world.gameplayAbilitySystem:createEffectSpec(self.abilityDefine.effectDefines.moveSpeed, actor)

	dataMap.chargeEffectId = actor.effect:applyEffectSpecToSelf(effectSpec)
	dataMap.chargeCueId = actor.cue:playCue(TacBattleAssetEnum.CueType.GsqsSkill1)

	local x, z, otherX, otherZ, distance = self:_getPreparationPositions(actor, dataMap.levelAsset)

	dataMap.preparationX, dataMap.preparationZ = x, z
	dataMap.preparationOtherX, dataMap.preparationOtherZ = otherX, otherZ
	dataMap.preparationTurnDistance = distance * 0.25

	actor.move:moveTo(x, z)
end

function TacAbilityBlueprint_30004:_getPreparationPositions(actor, levelAsset)
	local x, z = actor.data:getPositionXZ()
	local angle = math.random() * math.pi * 2
	local dx, dz = math.cos(angle), math.sin(angle)
	local radius = levelAsset.preparationMoveRadius
	local distance, reverseDistance = radius, radius
	local mapMgr = actor.world.mapMgr

	for _, edge in ipairs(mapMgr.boundaryEdges) do
		local direction = dx * edge.normalX + dz * edge.normalZ
		local clearance = math.max(0, (x - edge.startX) * edge.normalX + (z - edge.startZ) * edge.normalZ - actor.shape.radius)

		if direction < 0 then
			distance = math.min(distance, clearance / -direction)
		elseif direction > 0 then
			reverseDistance = math.min(reverseDistance, clearance / direction)
		end
	end

	if radius > distance + reverseDistance then
		local centerX, centerZ = mapMgr.mapCenter.x - x, mapMgr.mapCenter.z - z
		local centerDistance = math.sqrt(centerX * centerX + centerZ * centerZ)

		if centerDistance > distance + reverseDistance then
			centerX, centerZ = centerX / centerDistance, centerZ / centerDistance
			centerDistance = math.min(centerDistance, radius)

			for _, edge in ipairs(mapMgr.boundaryEdges) do
				local direction = centerX * edge.normalX + centerZ * edge.normalZ

				if direction < 0 then
					local clearance = (x - edge.startX) * edge.normalX + (z - edge.startZ) * edge.normalZ - actor.shape.radius

					centerDistance = math.min(centerDistance, math.max(clearance, 0) / -direction)
				end
			end

			if centerDistance > distance + reverseDistance then
				dx, dz, distance, reverseDistance = centerX, centerZ, centerDistance, 0
			end
		end
	end

	if distance < reverseDistance then
		dx, dz, distance, reverseDistance = -dx, -dz, reverseDistance, distance
	end

	local otherDistance = reverseDistance > 0.1 and -reverseDistance or distance * 0.25

	return x + dx * distance, z + dz * distance, x + dx * otherDistance, z + dz * otherDistance, distance - otherDistance
end

function TacAbilityBlueprint_30004:_updatePreparation(handler)
	local actor = handler.context.context.caster

	if not self:_canContinue(actor) then
		handler.context:requestStopAbility(false)

		return true
	end

	local dataMap = handler.dataMap
	local levelAsset = dataMap.levelAsset
	local now = actor.world.simulation.elapsedTime
	local elapsed = now - dataMap.preparationStartTime
	local finished = elapsed + 1e-06 >= levelAsset.preparationDuration

	if finished or now + 1e-06 >= dataMap.nextSpeedUpdateTime then
		dataMap.nextSpeedUpdateTime = now + self.speedUpdateInterval

		local progress = finished and 1 or elapsed / levelAsset.preparationDuration

		actor.effect:updateSetByCallerMagnitude(dataMap.chargeEffectId, TacGasAssetEnum.SetByCallerTag.MoveSpeedBonus, levelAsset.speedAddRatio * progress)
	end

	if finished then
		return true
	end

	local dx, dz = dataMap.preparationX - actor.data.x, dataMap.preparationZ - actor.data.z
	local turnDistance = math.min(dataMap.preparationTurnDistance, math.max(0.1, actor.attr:getValue(TacGasAssetEnum.Attribute.MoveSpeed) * actor.world.simulation.deltaTime))

	if dx * dx + dz * dz <= turnDistance * turnDistance then
		dataMap.preparationX, dataMap.preparationOtherX = dataMap.preparationOtherX, dataMap.preparationX
		dataMap.preparationZ, dataMap.preparationOtherZ = dataMap.preparationOtherZ, dataMap.preparationZ

		actor.move:moveTo(dataMap.preparationX, dataMap.preparationZ)
	end

	return false
end

function TacAbilityBlueprint_30004:_onTargetDead(context)
	local dataMap = context.handler.dataMap
	local target = context.world.actorMgr:getActor(context.context.targetUid)

	if target then
		dataMap.targetX, dataMap.targetZ = target.data:getPositionXZ()
		dataMap.targetRadius = target.shape.radius
	end

	dataMap.targetUid = nil
end

function TacAbilityBlueprint_30004:_startCharge(context)
	local actor = context.context.caster
	local dataMap = context.handler.dataMap

	dataMap.isCharging = true
	dataMap.chargeExpireTime = actor.world.simulation.elapsedTime + self.chargeTimeout
	dataMap.nextContactCheckTime = actor.world.simulation.elapsedTime

	actor.collision:setIgnoreAllyCollision(true)
	actor.ai:setChargingAbility(context)
end

function TacAbilityBlueprint_30004:_updateCharge(handler)
	local context = handler.context
	local actor = context.context.caster
	local dataMap = handler.dataMap

	if not dataMap.isCharging or not self:_canContinue(actor) then
		return true
	end

	local now = actor.world.simulation.elapsedTime
	local target = actor.world.targetQuery:getAliveActor(dataMap.targetUid)

	if target then
		dataMap.targetX, dataMap.targetZ = target.data:getPositionXZ()
		dataMap.targetRadius = target.shape.radius
	end

	local targetX, targetZ = dataMap.targetX, dataMap.targetZ
	local dx, dz = targetX - actor.data.x, targetZ - actor.data.z
	local distanceSqr = dx * dx + dz * dz
	local contactRadius = actor.shape.radius + dataMap.targetRadius
	local hitRange = contactRadius + self.contactTolerance
	local hitActor

	if target and distanceSqr <= hitRange * hitRange then
		hitActor = target
	elseif dataMap.chargeHitTime or now >= dataMap.nextContactCheckTime then
		dataMap.nextContactCheckTime = now + self.contactCheckInterval
		hitActor = actor.world.targetQuery:findBest(actor, self.abilityDefine.targetSelection, actor.shape.radius + self.contactTolerance, true)
	end

	if hitActor then
		self:_resolveCollision(context, hitActor)

		return true
	end

	if dataMap.chargeHitTime then
		if now + 1e-06 >= dataMap.chargeHitTime then
			self:_stopCharge(context)

			return true
		end
	elseif now + 1e-06 >= dataMap.chargeExpireTime then
		return true
	end

	self:_updateChargeMovement(context, distanceSqr, contactRadius)
end

function TacAbilityBlueprint_30004:_waitChargeAnimationEnd(context)
	local endTime = context.handler.dataMap.chargeAnimationEndTime

	if endTime then
		local remainingS = endTime - context.world.simulation.elapsedTime

		if remainingS > 1e-06 then
			context:runDelay(context.finishAbility, context, remainingS)

			return
		end
	end

	context:finishAbility()
end

function TacAbilityBlueprint_30004:_updateChargeMovement(context, distanceSqr, contactRadius)
	local actor = context.context.caster
	local dataMap = context.handler.dataMap
	local targetX, targetZ = dataMap.targetX, dataMap.targetZ

	if dataMap.moveX ~= targetX or dataMap.moveZ ~= targetZ or dataMap.stopRadius ~= contactRadius then
		dataMap.moveX, dataMap.moveZ, dataMap.stopRadius = targetX, targetZ, contactRadius

		actor.move:moveTo(targetX, targetZ, contactRadius)
		actor.move:setDirectMovement(true)
	end

	if not dataMap.chargeHitTime then
		local leadRange = contactRadius + math.max(0, actor.attr:getValue(TacGasAssetEnum.Attribute.MoveSpeed)) * self.chargeHitTime

		if distanceSqr <= leadRange * leadRange then
			self:_startImpactAnimation(context)
		end
	end
end

function TacAbilityBlueprint_30004:_startImpactAnimation(context)
	local dataMap = context.handler.dataMap

	if dataMap.chargeHitTime then
		return
	end

	local actor = context.context.caster
	local startTime = actor.world.simulation.elapsedTime

	dataMap.chargeHitTime = startTime + self.chargeHitTime
	dataMap.chargeAnimationEndTime = startTime + actor.animComponent.animationDurations[TacBattleAssetEnum.AnimState.Skill1]
	dataMap.chargeAnimationHandle = actor.animComponent:playAnimation(TacBattleAssetEnum.AnimState.Skill1)
end

function TacAbilityBlueprint_30004:_resolveCollision(context, hitActor)
	local actor = context.context.caster
	local otherAbility = hitActor.ai:getChargingAbility()

	if otherAbility and (not otherAbility.handler.dataMap.isCharging or not self:_canContinue(hitActor)) then
		otherAbility = nil
	end

	self:_startImpactAnimation(context)

	if otherAbility then
		self:_startImpactAnimation(otherAbility)
	end

	local impact = self:_captureImpact(context, hitActor, self._impactScratch)
	local reverseImpact = otherAbility and self:_captureImpact(otherAbility, actor, self._reverseImpactScratch)

	self:_stopCharge(context)

	if otherAbility then
		self:_stopCharge(otherAbility)
	end

	self:_applyImpactImpulse(impact)

	if reverseImpact then
		self:_applyImpactImpulse(reverseImpact)
	end

	self:_applyImpactDamage(impact)
	tabletool.clear(impact)

	if reverseImpact then
		self:_applyImpactDamage(reverseImpact)
		tabletool.clear(reverseImpact)
	end
end

function TacAbilityBlueprint_30004:_captureImpact(ability, target, impact)
	tabletool.clear(impact)

	impact.levelAsset = ability.handler.dataMap.levelAsset

	local actor = ability.context.caster
	local define = ability.abilityDefine
	local actorX, actorZ = actor.data:getPositionXZ()
	local targetX, targetZ = target.data:getPositionXZ()
	local levelAsset = impact.levelAsset
	local directionX, directionZ = targetX - actorX, targetZ - actorZ

	if directionX * directionX + directionZ * directionZ <= 1e-06 then
		directionX, directionZ = actor:getForwardX(), 0
	end

	local brakingDeceleration = levelAsset.knockbackBrakingDeceleration

	if actor.tag:hasTag(TacGasAssetEnum.Tag.CavalryChargeTraining) then
		brakingDeceleration = brakingDeceleration / (1 + levelAsset.trainingKnockbackDistanceBonus)
	end

	if actor.tag:hasTag(TacGasAssetEnum.Tag.CavalryChargeArmorBreak) then
		impact.defenseReductionSpec = actor.effect:createEffectSpec(42009, define)

		impact.defenseReductionSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.ReductionRate, levelAsset.defenseReductionRate)

		impact.chargeHitCountSpec = actor.effect:createEffectSpec(41004, define)
	end

	impact.caster = actor
	impact.target = target
	impact.effectSpec = self:createDamageEffectSpec(40001, actor, TacGasAssetEnum.Attribute.Attack, levelAsset.damagePower, define)
	impact.directionX, impact.directionZ = directionX, directionZ
	impact.impulse = levelAsset.knockbackSpeed * actor.collision.mass
	impact.brakingDeceleration = brakingDeceleration

	return impact
end

function TacAbilityBlueprint_30004:_applyImpactImpulse(impact)
	impact.target.impulse:applyImpulse(impact.directionX, impact.directionZ, impact.impulse, impact.levelAsset.knockbackSpeedLimit, impact.brakingDeceleration)
	impact.target.cue:playCue(TacBattleAssetEnum.CueType.GsqsHit)
end

function TacAbilityBlueprint_30004:_applyImpactDamage(impact)
	local caster, target = impact.caster, impact.target

	caster.effect:applyEffectSpecToTarget(impact.effectSpec, target)

	if impact.defenseReductionSpec then
		local handle = caster.effect:applyEffectSpecToTarget(impact.defenseReductionSpec, target)

		if handle then
			caster.effect:applyEffectSpecToTarget(impact.chargeHitCountSpec, target)
		end
	end

	if caster.health:isAlive() then
		caster.ai:setPreferredTargetUid(target.health:isAlive() and target.data.uid or nil)
	end
end

function TacAbilityBlueprint_30004:_stopCharge(context)
	local dataMap = context.handler.dataMap

	if dataMap.isCharging == false then
		return
	end

	local actor = context.context.caster

	dataMap.isCharging = false

	actor.collision:setIgnoreAllyCollision(false)

	if actor.ai:getChargingAbility() == context then
		actor.ai:setChargingAbility(nil)
	end

	actor.move:stopMove()

	if dataMap.chargeEffectId then
		actor.effect:removeEffect(dataMap.chargeEffectId)

		dataMap.chargeEffectId = nil
	end

	if dataMap.chargeCueId then
		actor.cue:removeCue(dataMap.chargeCueId)

		dataMap.chargeCueId = nil
	end
end

function TacAbilityBlueprint_30004:_finishCharge(context)
	context:cancelTask(context.finishAbility, context)
	self:_stopCharge(context)

	local dataMap = context.handler.dataMap

	if dataMap.chargeAnimationHandle then
		context.context.caster.animComponent:stopAnimation(dataMap.chargeAnimationHandle)

		dataMap.chargeAnimationHandle = nil
	end
end

function TacAbilityBlueprint_30004:_canContinue(actor)
	return actor.health:isAlive() and not actor.move:isMovementBlocked() and not actor.impulse:isApplyingImpulse()
end

return TacAbilityBlueprint_30004
