-- chunkname: @modules/logic/tac/battle/gas/ability/TacGameplayAbilitySpec.lua

module("modules.logic.tac.battle.gas.ability.TacGameplayAbilitySpec", package.seeall)

local TacGameplayAbilitySpec = class("TacGameplayAbilitySpec", QComponent)

function TacGameplayAbilitySpec:onInitData(level, abilityId, abilityDefine)
	self.isStopped = false
	self.abilityId = abilityId
	self.abilityDefine = abilityDefine
	self.level = level
	self._castCount = 0
	self._cooldownTimer = nil
	self._cooldownEndTimeS = nil
	self._abilityInstances = {}
	self.castBlueprintEntryNodes = nil
	self.activationBlueprintEntryNodes = nil
	self._activationBlueprintHandler = nil
	self._owner = nil
	self.blueprintRunner = abilityDefine.blueprint and self:addComponentByObject(QBPRunner.New(QBPEnum.ExecutionFailurePolicy.AbortBranch))
end

function TacGameplayAbilitySpec:onInitialize()
	self._owner = self.parent.parent

	if self.blueprintRunner then
		local graph = TacBattleConfig.instance:getAbilityBlueprint(self.abilityId, self.abilityDefine)

		self.castBlueprintEntryNodes = graph.castEntryNodes

		if graph.createExtraBlueprint then
			self.activationBlueprintEntryNodes = {
				graph:createExtraBlueprint(self)
			}
		end
	end
end

function TacGameplayAbilitySpec:onDisable()
	self:cancelCooldown()
end

function TacGameplayAbilitySpec:onDispose()
	self:requestStopAbilities()
end

function TacGameplayAbilitySpec:onRelease()
	for i, v in ipairs(self._abilityInstances) do
		if not v.isDispose then
			v:release()
		end
	end

	self._abilityInstances = nil
	self.blueprintRunner = nil
	self.castBlueprintEntryNodes = nil
	self.activationBlueprintEntryNodes = nil
	self._activationBlueprintHandler = nil
	self._owner = nil
	self.abilityId = nil
	self.abilityDefine = nil
	self.level = nil
	self._castCount = nil
	self._cooldownTimer = nil
	self._cooldownEndTimeS = nil
end

function TacGameplayAbilitySpec:hasTag(tag)
	return self.abilityDefine:hasTag(tag)
end

function TacGameplayAbilitySpec:startActivationBlueprint()
	if self.isStopped then
		return
	end

	if self.activationBlueprintEntryNodes and #self.activationBlueprintEntryNodes > 0 then
		self._activationBlueprintHandler = self.blueprintRunner:createHandler(self.activationBlueprintEntryNodes, self, self._onActivationBlueprintStopped, self)

		self.blueprintRunner:executeByHandler(self._activationBlueprintHandler)
	end
end

function TacGameplayAbilitySpec:stopActivationBlueprint(isCancelled)
	if self._activationBlueprintHandler then
		self._activationBlueprintHandler:requestStop(isCancelled ~= false)
	end
end

function TacGameplayAbilitySpec:_onActivationBlueprintStopped()
	self._activationBlueprintHandler = nil
end

function TacGameplayAbilitySpec:canActivateAbility(caster, preferredTarget)
	local define = self.abilityDefine

	if self:isOnCooldown() or define.cooldownOnEnd and self:hasActiveAbility() or self:isActivationBlocked(caster) then
		return false
	end

	local levelAsset = define:getLevelAsset(self.level)
	local maxCastCount = levelAsset and levelAsset.maxActivateCount

	if maxCastCount and maxCastCount <= self._castCount then
		return false
	end

	if not define.targetSelection then
		return true
	end

	if self == caster.abilitySystem.basicAttackSpec then
		preferredTarget = preferredTarget or caster.ai:getCombatTarget()

		if not preferredTarget then
			return false
		end
	end

	local query = caster.world.targetQuery
	local range = define:getRange(self.level, caster)

	if preferredTarget then
		if not preferredTarget.isEnable or preferredTarget.isDispose then
			return false
		end

		if range and define.includeTargetRadius then
			range = range + preferredTarget.shape.radius
		end

		if query:matchesTarget(caster, define.targetSelection, preferredTarget, range) then
			return true, preferredTarget.data.uid
		end

		return false
	end

	local target = define:findTarget(caster, range)

	if target then
		return true, target.data.uid
	end

	return false
end

function TacGameplayAbilitySpec:isActivationBlocked(caster)
	if self.isStopped then
		return true
	end

	local blockedTags = self.abilityDefine.activationBlockedTags

	if blockedTags then
		for _, tag in ipairs(blockedTags) do
			if caster.tag:hasTag(tag) then
				return true
			end
		end
	end

	return self.abilityDefine.requiresMovement and (not caster.health:isAlive() or caster.tag:hasTag(TacGasAssetEnum.Tag.MovementBlocked) or caster.impulse:isApplyingImpulse())
end

function TacGameplayAbilitySpec:isAbilityActive(ability)
	return tabletool.indexOf(self._abilityInstances, ability) ~= nil
end

function TacGameplayAbilitySpec:hasActiveAbility()
	return #self._abilityInstances > 0
end

function TacGameplayAbilitySpec:createAbility(caster, targetUid)
	local poolMgr = self.world.tacPoolMgr
	local context = poolMgr.abilityContextPool:get(nil, self, caster, targetUid)

	return poolMgr.abilityPool:get(nil, context)
end

function TacGameplayAbilitySpec:activateAbility(ability)
	if self.isStopped then
		return false
	end

	table.insert(self._abilityInstances, ability)

	self._castCount = self._castCount + 1

	if not self.abilityDefine.cooldownOnEnd then
		self:applyCooldown(ability.context.caster)
	end

	ability:activateAbility()

	return true
end

function TacGameplayAbilitySpec:onAbilityStopped(ability)
	tabletool.removeValue(self._abilityInstances, ability)

	if self.abilityDefine.cooldownOnEnd then
		self:applyCooldown(ability.context.caster)
	end
end

function TacGameplayAbilitySpec:requestStopAbilities(isCancelled)
	if self.isStopped then
		return
	end

	self.isStopped = true

	self:cancelCooldown()
	self:stopActivationBlueprint(isCancelled)
	self:requestStopActiveAbilities(isCancelled)
end

function TacGameplayAbilitySpec:requestStopActiveAbilities(isCancelled)
	for index = #self._abilityInstances, 1, -1 do
		self._abilityInstances[index]:requestStopAbility(isCancelled)
	end
end

function TacGameplayAbilitySpec:cancelCooldown()
	self:cancelTask(self._onCooldownEnded, self)

	self._cooldownTimer = nil
	self._cooldownEndTimeS = nil
end

function TacGameplayAbilitySpec:_scheduleCooldown()
	self:cancelTask(self._onCooldownEnded, self)

	local remainingS = math.max(0, self._cooldownEndTimeS - self.world.simulation.elapsedTime)

	self._cooldownTimer = self:runDelay(self._onCooldownEnded, self, remainingS)
end

function TacGameplayAbilitySpec:applyCooldown(caster, extraDelayS)
	if self.isStopped or not self.isEnable then
		return
	end

	self:cancelCooldown()

	local cdS = self.abilityDefine:getCooldown(self.level, caster)

	if not cdS then
		return
	end

	if not self:hasTag(TacGasAssetEnum.Tag.BasicAttack) then
		cdS = cdS * (1 - caster.attr:getValue(TacGasAssetEnum.Attribute.CooldownReduction))
	end

	if extraDelayS and extraDelayS > 0 then
		cdS = cdS + extraDelayS
	end

	if cdS > 0 or self.abilityDefine.autoActivateOnCooldownEnd then
		self._cooldownEndTimeS = self.world.simulation.elapsedTime + math.max(cdS, 0)

		self:_scheduleCooldown()
	end
end

function TacGameplayAbilitySpec:reduceCooldown(reductionS)
	if reductionS <= 0 or not self:isOnCooldown() then
		return
	end

	local now = self.world.simulation.elapsedTime

	if now >= self._cooldownEndTimeS then
		return
	end

	self._cooldownEndTimeS = math.max(now, self._cooldownEndTimeS - reductionS)

	self:_scheduleCooldown()
end

function TacGameplayAbilitySpec:_onCooldownEnded()
	self._cooldownTimer = nil

	local endTimeS = self._cooldownEndTimeS

	if self.isStopped or not self.isEnable or not endTimeS then
		return
	end

	if endTimeS > self.world.simulation.elapsedTime then
		self:_scheduleCooldown()

		return
	end

	self._cooldownEndTimeS = nil

	local caster = self._owner

	caster:dispatchEvent(TacGameplayAbilityEvent.getCooldownEndedEvent(self.abilityId))

	if not self.isStopped and self.isEnable and self.abilityDefine.autoActivateOnCooldownEnd then
		local canActivate, targetUid = self:canActivateAbility(caster)

		if canActivate then
			local ability = self:createAbility(caster, targetUid)

			self:activateAbility(ability)
		end
	end
end

function TacGameplayAbilitySpec:isOnCooldown()
	return self._cooldownEndTimeS ~= nil
end

return TacGameplayAbilitySpec
