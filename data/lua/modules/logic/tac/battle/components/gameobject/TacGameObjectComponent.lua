-- chunkname: @modules/logic/tac/battle/components/gameobject/TacGameObjectComponent.lua

module("modules.logic.tac.battle.components.gameobject.TacGameObjectComponent", package.seeall)

local TacGameObjectComponent = class("TacGameObjectComponent", QComponent)

function TacGameObjectComponent:onInitData(...)
	self.go = nil
	self.transform = nil
	self.scaleEffectTransform = nil
	self.noScaleEffectTransform = nil

	self:_createGameObject()
end

function TacGameObjectComponent:onRegister()
	self:addEventCb(self.parent, TacBattleEvent.OnActorScaleChange_TacBattle, self._onScaleChanged, self)
end

function TacGameObjectComponent:onEnable()
	if not self._prefab then
		self.go.name = "actor_" .. self.parent.data.uid
	end

	self:_onScaleChanged(self.parent.data.scale)
	self:tickPresentation()
end

function TacGameObjectComponent:tickPresentation()
	self:_refreshVisible()

	if not self.parent.data.visible then
		return
	end

	self:_syncPosition()
	self:setDirection()
end

function TacGameObjectComponent:onDisable()
	self.go:SetActive(false)

	self._isVisible = nil
end

function TacGameObjectComponent:onRelease()
	if self.go then
		UnityEngine.Object.Destroy(self.go)
	end

	self.go = nil
	self.transform = nil
	self.scaleEffectTransform = nil
	self.noScaleEffectTransform = nil
end

function TacGameObjectComponent:_createGameObject()
	local parentTransform = self.world.tacPoolMgr.actorPoolGo.transform

	if self._prefab then
		self.go = UnityEngine.Object.Instantiate(self._prefab, Vector3.New(0, 0, 0), Quaternion.Euler(0, 0, 0), parentTransform)
	else
		self.go = UnityEngine.GameObject.New("actor")

		self.go.transform:SetParent(parentTransform, false)
	end

	self.transform = self.go.transform

	self:_onGameObjectCreated()
	self.go:SetActive(false)
end

function TacGameObjectComponent:_getPosition(x, y, z)
	return x, y, z
end

function TacGameObjectComponent:_getRotation(x, y, z)
	return 0, 0, 0
end

function TacGameObjectComponent:_onGameObjectCreated()
	self.scaleEffectTransform = self.transform
	self.noScaleEffectTransform = self.transform
end

function TacGameObjectComponent:_syncPosition()
	self:setPosition(self.parent.data:getPosition())
end

function TacGameObjectComponent:setPosition(x, y, z)
	if self.transform then
		transformhelper.setPos(self.transform, self:_getPosition(x, y, z))
	end
end

function TacGameObjectComponent:setDirection()
	return
end

function TacGameObjectComponent:_onScaleChanged(scale)
	transformhelper.setLocalScale(self.transform, scale, scale, scale)
end

function TacGameObjectComponent:_refreshVisible()
	local visible = self.parent.data.visible

	if self._isVisible ~= visible then
		self.go:SetActive(visible)

		self._isVisible = visible
	end
end

return TacGameObjectComponent
