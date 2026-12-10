-- chunkname: @modules/logic/tac/battle/gas/components/TacAbilitySystemComponent.lua

module("modules.logic.tac.battle.gas.components.TacAbilitySystemComponent", package.seeall)

local TacAbilitySystemComponent = class("TacAbilitySystemComponent", QComponent)

function TacAbilitySystemComponent:onInitData()
	self._abilitySpecs = {}
	self._abilitySpecsByPriority = {}
	self._damageSpecModifiers = {}
	self._abilitySpecsById = {}
	self._abilitySpecByTagCache = {}
end

function TacAbilitySystemComponent:onEnable()
	self:_createDefaultAbilities()
end

function TacAbilitySystemComponent:_createDefaultAbilities()
	local skipTeleport = self.parent.data.chessType == 10002 and self.parent.tag:hasTag(TacGasAssetEnum.Tag.Undead)

	for _, abilityId in ipairs(self.parent.data.abilityIds) do
		if abilityId ~= 30006 or not skipTeleport then
			self:createAbility(1, abilityId)
		end
	end
end

function TacAbilitySystemComponent:onDisable()
	local specs = self._abilitySpecs

	for index = #specs, 1, -1 do
		local spec = specs[index]

		spec:dispose()
		spec:release()
		self:removeComponentByObject(spec)
	end

	tabletool.clear(specs)
	tabletool.clear(self._abilitySpecsByPriority)
	tabletool.clear(self._damageSpecModifiers)
	tabletool.clear(self._abilitySpecsById)
	tabletool.clear(self._abilitySpecByTagCache)

	self.basicAttackSpec = nil
end

function TacAbilitySystemComponent:onRelease()
	self._abilitySpecs = nil
	self._abilitySpecsByPriority = nil
	self._damageSpecModifiers = nil
	self._abilitySpecsById = nil
	self._abilitySpecByTagCache = nil
	self.basicAttackSpec = nil
end

function TacAbilitySystemComponent:createAbility(level, abilityId)
	local abilityDefine = TacBattleConfig.instance:getAbilityDefine(abilityId)

	if not abilityDefine then
		return
	end

	local spec = self:addComponentByObject(TacGameplayAbilitySpec.New(level or 1, abilityId, abilityDefine))

	table.insert(self._abilitySpecs, spec)

	self._abilitySpecsById[abilityId] = spec

	tabletool.clear(self._abilitySpecByTagCache)

	if spec:hasTag(TacGasAssetEnum.Tag.BasicAttack) then
		self.basicAttackSpec = spec
	end

	if abilityDefine.isProactive then
		table.insert(self._abilitySpecsByPriority, spec)
	end

	if abilityDefine.onPrepareDamageSpec then
		table.insert(self._damageSpecModifiers, spec)
	end

	return spec
end

function TacAbilitySystemComponent:removeAbility(spec)
	tabletool.removeValue(self._abilitySpecs, spec)
	tabletool.removeValue(self._abilitySpecsByPriority, spec)

	if spec.abilityDefine.onPrepareDamageSpec then
		tabletool.removeValue(self._damageSpecModifiers, spec)
	end

	tabletool.clear(self._abilitySpecByTagCache)

	if self._abilitySpecsById[spec.abilityId] == spec then
		self._abilitySpecsById[spec.abilityId] = nil

		for _, other in ipairs(self._abilitySpecs) do
			if other.abilityId == spec.abilityId then
				self._abilitySpecsById[spec.abilityId] = other
			end
		end
	end

	if self.basicAttackSpec == spec then
		self.basicAttackSpec = self:getAbilitySpecByTag(TacGasAssetEnum.Tag.BasicAttack)
	end

	spec:dispose()
	spec:release()
	self:removeComponentByObject(spec)
end

function TacAbilitySystemComponent:activateAbilities()
	local uid = self.parent.data and self.parent.data.uid or 0
	local initialSpreadS = uid % 16 * 0.04

	for _, spec in ipairs(self._abilitySpecs) do
		spec.isStopped = false

		if spec.abilityDefine.startOnCooldown then
			spec:applyCooldown(self.parent, initialSpreadS)
		end
	end

	for _, spec in ipairs(self._abilitySpecs) do
		spec:startActivationBlueprint()

		if spec.abilityDefine.autoActivate and not spec:isOnCooldown() and not spec:isActivationBlocked(self.parent) then
			local ability = spec:createAbility(self.parent)

			spec:activateAbility(ability)
		end
	end

	table.sort(self._abilitySpecsByPriority, self._sortByPriority)
end

function TacAbilitySystemComponent:requestStopAbilities()
	for _, spec in ipairs(self._abilitySpecs) do
		spec:requestStopAbilities()
	end
end

function TacAbilitySystemComponent:interruptAbility(tag)
	for _, spec in ipairs(self._abilitySpecs) do
		if spec:hasTag(tag) then
			spec:requestStopActiveAbilities(true)
		end
	end
end

function TacAbilitySystemComponent:reduceSkillCooldowns(reductionS)
	for _, spec in ipairs(self._abilitySpecs) do
		if not spec:hasTag(TacGasAssetEnum.Tag.BasicAttack) then
			spec:reduceCooldown(reductionS)
		end
	end
end

function TacAbilitySystemComponent:prepareDamageSpec(effectSpec, caster)
	local modifiers = self._damageSpecModifiers

	for index = 1, #modifiers do
		local spec = modifiers[index]

		spec.abilityDefine:onPrepareDamageSpec(effectSpec, spec.level, caster)
	end
end

function TacAbilitySystemComponent:getBasicAttackRange(target)
	local spec = self.basicAttackSpec
	local define = spec.abilityDefine
	local range = define:getRange(spec.level, self.parent)

	if target and define.includeTargetRadius then
		range = range + target.shape.radius
	end

	return range
end

function TacAbilitySystemComponent:getAbilitySpec(abilityId)
	return self._abilitySpecsById[abilityId]
end

function TacAbilitySystemComponent:getAbilitySpecByTag(tag)
	local cached = self._abilitySpecByTagCache[tag]

	if cached ~= nil then
		return cached or nil
	end

	local spec = self:_findAbilitySpecByTag(tag)

	self._abilitySpecByTagCache[tag] = spec or false

	return spec
end

function TacAbilitySystemComponent:_findAbilitySpecByTag(tag)
	local matchedSpec

	for _, spec in ipairs(self._abilitySpecs) do
		if spec:hasTag(tag) then
			matchedSpec = spec
		end
	end

	return matchedSpec
end

function TacAbilitySystemComponent._sortByPriority(a, b)
	local aPriority = a.abilityDefine.priority
	local bPriority = b.abilityDefine.priority

	if aPriority == bPriority then
		return a.abilityId < b.abilityId
	end

	return bPriority < aPriority
end

function TacAbilitySystemComponent:getAbilitySpecsByPriority()
	return self._abilitySpecsByPriority
end

return TacAbilitySystemComponent
