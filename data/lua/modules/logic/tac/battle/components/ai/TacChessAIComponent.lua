-- chunkname: @modules/logic/tac/battle/components/ai/TacChessAIComponent.lua

module("modules.logic.tac.battle.components.ai.TacChessAIComponent", package.seeall)

local TacChessAIComponent = class("TacChessAIComponent", QComponent)

TacChessAIComponent.TargetStuckTimeS = 1
TacChessAIComponent.EnemySelection = {
	relation = TacGasAssetEnum.TargetRelation.Enemy,
	order = TacGasAssetEnum.TargetOrder.Nearest
}

function TacChessAIComponent:ctor(...)
	TacChessAIComponent.super.ctor(self, ...)

	self.activeSelf = false
end

function TacChessAIComponent:onInitData()
	assert(self.parent.data, "[TacChessAIComponent] 依赖 data 组件")
	assert(self.parent.move, "[TacChessAIComponent] 依赖 move 组件")

	self._preferredTargetUid = nil
	self._preferredBestDistanceSquared = nil
	self._preferredStuckTimeS = 0
	self._chargingAbility = nil

	local behaviorTreeName = self.parent.data.config.behavoirTree
	local tree = TacBattleConfig.instance:getBehaviorTree(behaviorTreeName)

	self._btRunner = self:addComponentByObject(QBTRunner.New(tree, {
		executionMode = QBTDefine.ExecutionMode.Looped,
		owner = self
	}))
end

function TacChessAIComponent:tickPrePhysics(dt)
	if self.isEnable then
		self._btRunner:tick(QBTDefine.TickGroup.PrePhysics, dt)
	end
end

function TacChessAIComponent:onDisable()
	self.activeSelf = false
	self._chargingAbility = nil

	self:setPreferredTargetUid(nil)

	for _, key in pairs(TacBattleEnum.BlackboardKey) do
		self._btRunner.blackboard:set(key, nil)
	end

	self.parent.move:stopMove()
end

function TacChessAIComponent:onRelease()
	self._preferredTargetUid = nil
	self._preferredBestDistanceSquared = nil
	self._preferredStuckTimeS = nil
	self._chargingAbility = nil
	self._btRunner = nil

	TacChessAIComponent.super.onRelease(self)
end

function TacChessAIComponent:getPreferredTarget()
	if not self._preferredTargetUid then
		return
	end

	local actor = self.parent
	local target = actor.world.targetQuery:getAliveActor(self._preferredTargetUid)

	if target and target.data.campId ~= actor.data.campId then
		return target
	end

	self:setPreferredTargetUid(nil)
end

function TacChessAIComponent:getCombatTarget()
	local target = self:getPreferredTarget()

	if not target then
		local actor = self.parent

		target = actor.world.targetQuery:findBest(actor, TacChessAIComponent.EnemySelection)

		self:setPreferredTargetUid(target and target.data.uid)
	end

	return target
end

function TacChessAIComponent:setPreferredTargetUid(uid)
	self._preferredTargetUid = uid
	self._preferredBestDistanceSquared = nil
	self._preferredStuckTimeS = 0
end

function TacChessAIComponent:updatePreferredTarget(dt)
	local target = self:getPreferredTarget()

	if not target or dt <= 0 then
		return
	end

	local actor = self.parent

	if actor.impulse:isApplyingImpulse() or target.impulse:isApplyingImpulse() or actor.tag:hasTag(TacGasAssetEnum.Tag.MovementBlocked) then
		self._preferredBestDistanceSquared = nil
		self._preferredStuckTimeS = 0

		return
	end

	local range = actor.abilitySystem:getBasicAttackRange(target)
	local dx, dz = target.data.x - actor.data.x, target.data.z - actor.data.z
	local distanceSquared = dx * dx + dz * dz

	if distanceSquared <= range * range then
		self._preferredBestDistanceSquared = nil
		self._preferredStuckTimeS = 0
	elseif not self._preferredBestDistanceSquared or distanceSquared < self._preferredBestDistanceSquared - 0.01 then
		self._preferredBestDistanceSquared = distanceSquared
		self._preferredStuckTimeS = 0
	else
		self._preferredStuckTimeS = self._preferredStuckTimeS + dt

		if self._preferredStuckTimeS + 1e-06 >= TacChessAIComponent.TargetStuckTimeS then
			self:setPreferredTargetUid(nil)
		end
	end
end

function TacChessAIComponent:setChargingAbility(ability)
	self._chargingAbility = ability
end

function TacChessAIComponent:getChargingAbility()
	return self._chargingAbility
end

return TacChessAIComponent
