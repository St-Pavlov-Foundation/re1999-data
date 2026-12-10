-- chunkname: @modules/logic/tac/battle/components/health/TacHealthComponent.lua

module("modules.logic.tac.battle.components.health.TacHealthComponent", package.seeall)

local TacHealthComponent = class("TacHealthComponent", QComponent)

function TacHealthComponent:onInitData()
	assert(self.parent.attr, "[TacHealthComponent] 依赖 attr 组件")
	assert(self.parent.tag, "[TacHealthComponent] 依赖 tag 组件")
	assert(self.parent.animComponent, "[TacHealthComponent] 依赖 animComponent 组件")
end

function TacHealthComponent:onRegister()
	self:addEventCb(self.parent, TacBattleEvent.getAttributeChangeEvent(TacGasAssetEnum.Attribute.Hp), self._onHpChanged, self)
	self:addEventCb(self.parent, TacBattleEvent.getAttributeChangeEvent(TacGasAssetEnum.Attribute.MaxHp), self._onMaxHpChanged, self)
	self:addEventCb(self.parent, TacBattleEvent.OnOutOfHealth_TacBattle, self._onOutOfHealth, self)
end

function TacHealthComponent:onDisable()
	self:cancelTask(self._onCustomDeathExit, self)

	self._deathExitDelayS = nil
	self._deathExitCallback = nil
	self._deathExitCallbackObj = nil
end

function TacHealthComponent:isAlive()
	return not self.parent.tag:hasTag(TacGasAssetEnum.Tag.Dead)
end

function TacHealthComponent:getHpPercent()
	local maxHp = self.parent.attr:getValue(TacGasAssetEnum.Attribute.MaxHp)

	return maxHp > 0 and self.parent.attr:getValue(TacGasAssetEnum.Attribute.Hp) / maxHp or 0
end

function TacHealthComponent:_onHpChanged(newHp, oldHp)
	self.world:dispatchEvent(TacBattleEvent.OnActorHpChange_TacBattle, self.parent, newHp, oldHp)
end

function TacHealthComponent:_onMaxHpChanged(newMaxHp, oldMaxHp)
	self.world:dispatchEvent(TacBattleEvent.OnChessMaxHpChange_TacBattle, self.parent, newMaxHp - oldMaxHp)
end

function TacHealthComponent:setCustomDeathExit(delayS, callback, callbackObj)
	self._deathExitDelayS = delayS
	self._deathExitCallback = callback
	self._deathExitCallbackObj = callbackObj
end

function TacHealthComponent:_onOutOfHealth(casterUid, isPursuitLandingDamage)
	local actor = self.parent

	if not self:isAlive() then
		return
	end

	if not self.world.actorMgr:removeAliveChess(actor, self._notifyDeath, self) then
		self:_notifyDeath()
	end

	local source = self.world.actorMgr:getActor(casterUid)

	if source then
		source:dispatchEvent(TacBattleEvent.OnActorDefeated_TacBattle, actor, isPursuitLandingDamage)
	end

	if actor.ai then
		actor.ai:disableSelf()
	end

	if actor.abilitySystem then
		actor.abilitySystem:requestStopAbilities()
	end

	if actor.move then
		actor.move:stopMove()
	end

	self.world:dispatchEvent(TacBattleEvent.OnActorDead_TacBattle, actor)

	if self._deathExitDelayS then
		actor.animComponent:playAnimation(TacBattleAssetEnum.AnimState.Death)
		self:runDelay(self._onCustomDeathExit, self, self._deathExitDelayS)
	else
		actor.animComponent:playAnimation(TacBattleAssetEnum.AnimState.Death, self._destroyDeadActor, self)
	end
end

function TacHealthComponent:_notifyDeath()
	local actor = self.parent

	actor.tag:addTag(TacGasAssetEnum.Tag.Dead)

	if actor.tag:hasTag(TacGasAssetEnum.Tag.Negative) then
		self.world:dispatchEvent(TacBattleEvent.OnNegativeActorDead_TacBattle, actor)
	end
end

function TacHealthComponent:_onCustomDeathExit()
	local callback = self._deathExitCallback
	local callbackObj = self._deathExitCallbackObj

	self._deathExitDelayS = nil
	self._deathExitCallback = nil
	self._deathExitCallbackObj = nil

	callback(callbackObj, self.parent)
end

function TacHealthComponent:_destroyDeadActor()
	self.parent:destroy(0.5)
end

return TacHealthComponent
