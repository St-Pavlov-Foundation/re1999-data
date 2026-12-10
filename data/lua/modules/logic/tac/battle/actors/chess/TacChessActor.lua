-- chunkname: @modules/logic/tac/battle/actors/chess/TacChessActor.lua

module("modules.logic.tac.battle.actors.chess.TacChessActor", package.seeall)

local TacChessActor = class("TacChessActor", TacActorBase)

function TacChessActor:onInitData(chessType)
	TacChessActor.super.onInitData(self)

	self.data = self:addComponentByObject(TacChessDataComponent.New(chessType))
	self.tag = self:addComponentByObject(TacTagComponent.New())
	self.shape = self:addComponentByObject(TacCircleShapeComponent.New())
	self.gameObject = self:addComponentByObject(TacCharacterGameObjectComponent.New())
	self.animComponent = self:addComponentByObject(TacAnimComponent.New())
	self.cue = self:addComponentByObject(TacCueComponent.New())
	self.damageAbsorption = self:addComponentByObject(TacDamageAbsorptionComponent.New())
	self.attr = self:addComponentByObject(TacAttributeComponent.New())
	self.healthSet = self:addComponentByObject(TacHealthSet.New())
	self.collision = self:addComponentByObject(TacCollisionComponent.New())
	self.impulse = self:addComponentByObject(TacImpulseComponent.New())
	self.move = self:addComponentByObject(TacChessMoveComponent.New())
	self.effect = self:addComponentByObject(TacGameplayEffectComponent.New())
	self.abilitySystem = self:addComponentByObject(TacAbilitySystemComponent.New())
	self.ai = self:addComponentByObject(TacChessAIComponent.New())
	self.bridge = self:addComponentByObject(TacBattleBridgeComponent.New())
	self.health = self:addComponentByObject(TacHealthComponent.New())
	self.hitFeedback = self:addComponentByObject(TacHitFeedbackComponent.New())
end

function TacChessActor:onSetData(uid, campId, chessData, x, y, z)
	self.data:setData(uid, campId, chessData, x, y, z)
	self.tag:setData(chessData.tags)
	self.attr:setData()
	self.shape:setData()
	self.move:setData()
	self.cue:setData()
end

function TacChessActor:onRegister()
	self.world.actorMgr:addChessActor(self)
end

function TacChessActor:onUnregister()
	self.world.actorMgr:removeChessActor(self)

	self.runSmokeGroup = nil
	self._runSmokeId = nil
end

function TacChessActor:setRunPresentationEnabled(enabled)
	if enabled then
		self.animComponent:playRunAnimation()
		self:_playRunSmoke()
	else
		self.animComponent:stopRunAnimation()

		if self._runSmokeId then
			self.cue:removeCue(self._runSmokeId)

			self._runSmokeId = nil
		end
	end
end

function TacChessActor:_playRunSmoke()
	local group = self.runSmokeGroup

	if not group or self._runSmokeId then
		return
	end

	local count = #group
	local position, offsetX

	if count == 1 then
		offsetX = self.shape.baseRadius
	else
		local leftX, rightX = math.huge, -math.huge
		local sumY, sumZ = 0, 0

		for i = 1, count do
			local member = group[i]
			local data, radius = member.data, member.shape.radius

			leftX = math.min(leftX, data.x - radius)
			rightX = math.max(rightX, data.x + radius)
			sumY, sumZ = sumY + data.y, sumZ + data.z
		end

		local x = self:getForwardX() > 0 and leftX or rightX

		position = Vector3.New(x, sumY / count, sumZ / count)
	end

	self._runSmokeId = self.cue:playCue(TacBattleAssetEnum.CueType.TpdsRun, nil, offsetX, position)
end

return TacChessActor
