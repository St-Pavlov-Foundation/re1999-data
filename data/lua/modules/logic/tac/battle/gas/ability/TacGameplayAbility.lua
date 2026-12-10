-- chunkname: @modules/logic/tac/battle/gas/ability/TacGameplayAbility.lua

module("modules.logic.tac.battle.gas.ability.TacGameplayAbility", package.seeall)

local TacGameplayAbility = class("TacGameplayAbility", QComponent)

function TacGameplayAbility:onInitData()
	self._effectHandles = {}
	self.context = nil
	self.abilityDefine = nil
	self.handler = nil
end

function TacGameplayAbility:onSetData(context)
	self.context = context
	self.abilityDefine = context.spec.abilityDefine
	self.handler = nil

	tabletool.clear(self._effectHandles)
end

function TacGameplayAbility:onDisable()
	local context = self.context

	self.context = nil
	self.abilityDefine = nil
	self.handler = nil

	tabletool.clear(self._effectHandles)

	if context and self.world and self.world.tacPoolMgr then
		self.world.tacPoolMgr.abilityContextPool:recycle(context)
	end
end

function TacGameplayAbility:onRelease()
	self._effectHandles = nil
	self.handler = nil
	self.context = nil
	self.abilityDefine = nil
end

function TacGameplayAbility:addAbilityStoppedListener(context, callback, callbackObj)
	context:bindEvent(self, TacGameplayAbilityEvent.AbilityStopped, callback, callbackObj)
end

function TacGameplayAbility:activateAbility()
	local context = self.context

	if self.abilityDefine.isMoveStop then
		context.caster.move:stopMove()
	end

	self:_addActivationOwnedTags()
	context.caster:dispatchEvent(TacBattleEvent.OnAbilityActivated_TacBattle, context)
	self:_applyEffects()

	if context.targetDirectionX then
		context.caster.data:setDirection(context.targetDirectionX)
	end

	local spec = context.spec
	local runner = spec.blueprintRunner

	if runner then
		self.handler = runner:createHandler(spec.castBlueprintEntryNodes, self, self._onAbilityStopped, self)

		runner:executeByHandler(self.handler)
	end
end

function TacGameplayAbility:finishAbility()
	self:requestStopAbility(false)
end

function TacGameplayAbility:requestStopAbility(isCancelled)
	isCancelled = isCancelled ~= false

	if self.handler then
		self.handler:requestStop(isCancelled)
	else
		self:_onAbilityStopped(isCancelled)
	end
end

function TacGameplayAbility:_onAbilityStopped(isCancelled)
	self:_removeEffects()
	self:_removeActivationOwnedTags()
	self.context.spec:onAbilityStopped(self)
	self:dispatchEvent(TacGameplayAbilityEvent.AbilityStopped, isCancelled)

	if self.world and self.world.tacPoolMgr then
		self.world.tacPoolMgr.abilityPool:recycle(self)
	else
		self:release()
	end
end

function TacGameplayAbility:_applyEffects()
	local caster = self.context.caster
	local effectSpecs = self.abilityDefine:onCreateEffectSpecs(self.context.spec.level, caster)

	if effectSpecs then
		for _, effectSpec in ipairs(effectSpecs) do
			local handle = caster.effect:applyEffectSpecToSelf(effectSpec)

			if handle then
				table.insert(self._effectHandles, handle)
			end
		end
	end
end

function TacGameplayAbility:_removeEffects()
	for _, handle in ipairs(self._effectHandles) do
		self.context.caster.effect:removeEffect(handle)
	end
end

function TacGameplayAbility:_addActivationOwnedTags()
	local tags = self.abilityDefine.activationOwnedTags

	if tags then
		for _, tag in ipairs(tags) do
			self.context.caster.tag:addTag(tag)
		end
	end
end

function TacGameplayAbility:_removeActivationOwnedTags()
	local tags = self.abilityDefine.activationOwnedTags

	if tags then
		for _, tag in ipairs(tags) do
			self.context.caster.tag:removeTag(tag)
		end
	end
end

return TacGameplayAbility
