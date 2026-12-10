-- chunkname: @modules/logic/versionactivity4_2/aisling/view/AislingUnitItem.lua

module("modules.logic.versionactivity4_2.aisling.view.AislingUnitItem", package.seeall)

local AislingUnitItem = class("AislingUnitItem")

function AislingUnitItem:ctor(go, nodeType)
	self.go = go
	self.transform = go.transform
	self.nodeType = nodeType
	self._iconGo = gohelper.findChild(go, AislingEnum.IconNodeName)
	self._typeGoDict = {}
	self._typeImageDict = {}

	for eatNodeType, typeNodeName in pairs(AislingEnum.EatTypeNodeName) do
		self._typeGoDict[eatNodeType] = gohelper.findChild(go, typeNodeName)
		self._typeImageDict[eatNodeType] = gohelper.findChildImage(go, typeNodeName .. "/" .. AislingEnum.IconNodeName)
	end

	self._animator = gohelper.findChildComponent(go, "", gohelper.Type_Animator)
	self._finishGo = gohelper.findChild(go, AislingEnum.ExitFinishNodeName)

	self:_refreshIcon()
end

function AislingUnitItem:getGo()
	return self.go
end

function AislingUnitItem:getNodeType()
	return self.nodeType
end

function AislingUnitItem:setNodeType(nodeType)
	if self.nodeType == nodeType then
		return
	end

	self.nodeType = nodeType

	self:_refreshIcon()
end

function AislingUnitItem:_refreshIcon()
	local beanType = self.nodeType and AislingEnum.MapNodeTypeToBeanType[self.nodeType]

	if not beanType then
		return
	end

	gohelper.setActive(self._iconGo, false)

	local beanIconName = string.format(AislingEnum.BeanIconNameFormat, beanType)

	for eatNodeType, typeGo in pairs(self._typeGoDict) do
		local isCurType = eatNodeType == self.nodeType

		gohelper.setActive(typeGo, isCurType)

		if isCurType and self._typeImageDict[eatNodeType] then
			UISpriteSetMgr.instance:setV4a2AislingSprite(self._typeImageDict[eatNodeType], beanIconName)
		end
	end
end

function AislingUnitItem:playOpen()
	if not self._animator then
		return
	end

	self._animator:Play(AislingEnum.EatItemAnim.Open, 0, 0)
end

function AislingUnitItem:playClose(callback, callbackObj)
	if not self._animator then
		if callback then
			callback(callbackObj, self)
		end

		return
	end

	self._closeCallback = callback
	self._closeCallbackObj = callbackObj

	ZProj.ProjAnimatorPlayer.Get(self.go):Play(AislingEnum.EatItemAnim.Close, self._onCloseAnimFinish, self)
end

function AislingUnitItem:_onCloseAnimFinish()
	local callback, callbackObj = self._closeCallback, self._closeCallbackObj

	self._closeCallback, self._closeCallbackObj = nil

	if not callback then
		return
	end

	callback(callbackObj, self)
end

function AislingUnitItem:setPosition(x, y)
	transformhelper.setLocalPosXY(self.transform, x, y)
end

function AislingUnitItem:setScale(scale)
	transformhelper.setLocalScale(self.transform, scale, scale, scale)
end

function AislingUnitItem:getPosition()
	local anchoredPosition = self.transform.anchoredPosition

	return anchoredPosition.x, anchoredPosition.y
end

function AislingUnitItem:setActive(isActive)
	gohelper.setActive(self.go, isActive)
end

function AislingUnitItem:playFinish()
	if not self._finishGo then
		return
	end

	gohelper.setActive(self._finishGo, false)
	gohelper.setActive(self._finishGo, true)
end

return AislingUnitItem
