-- chunkname: @modules/logic/versionactivity4_2/aisling/view/AislingCellItem.lua

module("modules.logic.versionactivity4_2.aisling.view.AislingCellItem", package.seeall)

local AislingCellItem = class("AislingCellItem")

function AislingCellItem:ctor(go, x, y)
	self.go = go
	self.transform = go.transform
	self.x = x
	self.y = y
	self._imageBase = gohelper.onceAddComponent(go, gohelper.Type_Image)

	if self._imageBase then
		self._imageBase.raycastTarget = false
		self._imageBase.enabled = false
	end

	self._imageWall = gohelper.findChildImage(go, AislingEnum.CellWallNodeName)

	if self._imageWall then
		self._imageWall.canvasRenderer:SetAlpha(AislingEnum.WallImageAlphaScale)
	end

	self._wallTransform = self._imageWall and self._imageWall.transform or nil
	self._wallDirection = AislingEnum.DefaultWallDirection
	self._baseMaterial = nil
end

function AislingCellItem:getGo()
	return self.go
end

function AislingCellItem:getIndex()
	return self.x, self.y
end

function AislingCellItem:setSize(width, height)
	recthelper.setSize(self.transform, width, height)
end

function AislingCellItem:setPosition(x, y)
	transformhelper.setLocalPosXY(self.transform, x, y)
end

function AislingCellItem:setActive(isActive)
	gohelper.setActive(self.go, isActive)
end

function AislingCellItem:setNodeType(nodeType)
	self.nodeType = nodeType
end

function AislingCellItem:getNodeType()
	return self.nodeType
end

function AislingCellItem:getWallImage()
	return self._imageWall
end

function AislingCellItem:setWallDirection(direction)
	local angle = AislingEnum.WallDirectionAngle[direction]

	if not angle then
		direction = AislingEnum.DefaultWallDirection
		angle = AislingEnum.WallDirectionAngle[direction]
	end

	self._wallDirection = direction

	if not self._wallTransform then
		return
	end

	transformhelper.setLocalRotation(self._wallTransform, 0, 0, angle)
end

function AislingCellItem:getWallDirection()
	return self._wallDirection
end

function AislingCellItem:randomWallDirection()
	local directionList = AislingEnum.WallDirectionRandomList

	self:setWallDirection(directionList[math.random(1, #directionList)])
end

function AislingCellItem:setBaseMaterial(material)
	if not self._imageBase then
		return
	end

	if not material or not self._imageWall then
		self:clearBaseSprite()

		return
	end

	if self._baseMaterial == material then
		return
	end

	self._baseMaterial = material
	self._imageBase.sprite = self._imageWall.sprite
	self._imageBase.material = material
	self._imageBase.enabled = self._imageBase.sprite ~= nil
end

function AislingCellItem:clearBaseSprite()
	if not self._imageBase then
		return
	end

	self._baseMaterial = nil
	self._imageBase.sprite = nil
	self._imageBase.enabled = false
end

return AislingCellItem
