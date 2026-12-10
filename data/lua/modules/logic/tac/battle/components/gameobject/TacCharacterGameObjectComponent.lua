-- chunkname: @modules/logic/tac/battle/components/gameobject/TacCharacterGameObjectComponent.lua

module("modules.logic.tac.battle.components.gameobject.TacCharacterGameObjectComponent", package.seeall)

local TacCharacterGameObjectComponent = class("TacCharacterGameObjectComponent", TacGameObjectComponent)
local HitFlashId = UnityEngine.Shader.PropertyToID("_HitFlash")
local OutlineColorId = UnityEngine.Shader.PropertyToID("_OutlineColor")
local MaskOffsetId = UnityEngine.Shader.PropertyToID("_MaskOffset")
local MainTexId = UnityEngine.Shader.PropertyToID("_MainTex")

TacCharacterGameObjectComponent._outlineColors = {}

function TacCharacterGameObjectComponent:onInitData()
	self.materialPropertyBlock = UnityEngine.MaterialPropertyBlock.New()
	self._hitFlashValue = Vector4.New(1, 0.96, 0.9, 0)
	self._vfxMaskOffsetValue = Vector4.New(0, 0, 0, 0)
	self._hitScaleX, self._hitScaleY = 1, 1
	self._spriteScale = 1
	self._useStarVfx = false
	self._materialPropertyBlockDirty = false

	local chessType = self.parent.data.chessType

	self._isGpuAnim = self.world.resMgr:isGpuAnimChess(chessType)
	self._prefab = self.world.resMgr:getChessPrefab(chessType)

	TacCharacterGameObjectComponent.super.onInitData(self)
end

function TacCharacterGameObjectComponent:onEnable()
	self:_refreshStarVfx()
	self:_refreshOutline()
	self:setPosition(self.parent.data:getPosition())
	TacCharacterGameObjectComponent.super.onEnable(self)
end

function TacCharacterGameObjectComponent:onUnregister()
	if self.world and self.world.simulation then
		self.world.simulation:unmarkPropertyBlockDirty(self)
	end
end

function TacCharacterGameObjectComponent:onDisable()
	if self._spriteScale ~= 1 then
		self:setSpriteScale(1)
	end

	self._presentedFlipX = nil

	TacCharacterGameObjectComponent.super.onDisable(self)
end

function TacCharacterGameObjectComponent:onRelease()
	self._scaleTransform = nil
	self._spriteTransform = nil
	self._spriteRenderer = nil
	self._renderer = nil
	self._material = nil
	self._vfxMaterial = nil
	self._idleRect = nil
	self._hitRect = nil
	self._hitAnchorTransform = nil
	self._hitPivotTransform = nil
	self._hitFoot = nil
	self._hitFlippedFoot = nil
	self._hitFlashValue = nil
	self._vfxMaskOffsetValue = nil
	self._outlineColor = nil
	self.materialPropertyBlock = nil
	self._propertyBlockDirtyIndex = nil
	self._prefab = nil

	TacCharacterGameObjectComponent.super.onRelease(self)
end

function TacCharacterGameObjectComponent:_onGameObjectCreated()
	local data = self.parent.data
	local world = self.world

	self.go.name = "actor_" .. data.config.name
	self._scaleTransform = gohelper.findChild(self.go, "scale").transform
	self.scaleEffectTransform = gohelper.findChild(self.go, "scale/effect").transform
	self.noScaleEffectTransform = gohelper.findChild(self.go, "noScale/effect").transform

	local spriteGo = gohelper.findChild(self.go, "scale/sprite")

	self._spriteTransform = spriteGo.transform

	if self._isGpuAnim then
		local chessRes = world.resMgr:getChessRes(data.chessType)

		spriteGo:GetComponent("MeshFilter").sharedMesh = chessRes.mesh
		self._renderer = spriteGo:GetComponent("MeshRenderer")
		self._material = chessRes.material
		self._vfxMaterial = chessRes.vfxMaterial
		self._useStarVfx = false
		self._renderer.sharedMaterial = self._material
		self._idleRect = chessRes.idleRect
	else
		self._spriteRenderer = spriteGo:GetComponent("SpriteRenderer")
		self._renderer = self._spriteRenderer
		spriteGo:GetComponent("Animator").runtimeAnimatorController = world.resMgr:getChessAnimatorController(data.chessType)
	end

	transformhelper.setLocalRotation(self._spriteTransform, world.projection.sceneTiltAngle, 0, 0)

	self._renderer.sortingLayerName = TacBattleEnum.SpriteSortingLayer.Scene
	self._renderer.sortingOrder = TacBattleEnum.SpriteSortingOrder.Default

	local shadowGo = gohelper.findChild(self.go, "scale/shadow")
	local shadowRenderer = shadowGo:GetComponent("SpriteRenderer")

	shadowRenderer.sortingLayerName = TacBattleEnum.SpriteSortingLayer.Scene
	shadowRenderer.sortingOrder = TacBattleEnum.SpriteSortingOrder.Default

	local shadowScale = TacBattleConfig.instance:getActorSpriteConfig(data.chessType).shadowScale

	transformhelper.setLocalScale(shadowGo.transform, shadowScale, shadowScale, shadowScale)
end

function TacCharacterGameObjectComponent:_syncPosition()
	return
end

function TacCharacterGameObjectComponent:tickPresentation()
	local data = self.parent.data
	local visible = data.visible

	if self._isVisible ~= visible then
		self:_refreshVisible()
	end

	if visible and self._spriteRenderer and self._presentedFlipX ~= data.flipX then
		self:setDirection()
	end
end

function TacCharacterGameObjectComponent:_onScaleChanged(scale)
	transformhelper.setLocalScale(self._scaleTransform, scale, scale, scale)
end

function TacCharacterGameObjectComponent:setDirection()
	local spriteRenderer = self._spriteRenderer

	if not spriteRenderer then
		return
	end

	local flipX = self.parent.data.flipX

	if self._presentedFlipX ~= flipX then
		spriteRenderer.flipX = flipX
		self._presentedFlipX = flipX
	end
end

function TacCharacterGameObjectComponent:setSpriteScale(scale)
	if self._spriteScale == scale or not self._spriteTransform then
		return
	end

	self._spriteScale = scale

	transformhelper.setLocalScale(self._spriteTransform, scale, scale, 1)
end

function TacCharacterGameObjectComponent:isGpuAnim()
	return self._isGpuAnim
end

function TacCharacterGameObjectComponent:getRenderer()
	return self._renderer
end

function TacCharacterGameObjectComponent:getSpriteTransform()
	return self._spriteTransform
end

function TacCharacterGameObjectComponent:_refreshStarVfx()
	if not self._isGpuAnim then
		return
	end

	local data = self.parent.data
	local useStarVfx = TacEnum.EnableActorStarVfx and (data.level or 1) >= TacBattleEnum.ActorStarVfxMinLevel

	if self._useStarVfx ~= useStarVfx then
		self._useStarVfx = useStarVfx
		self._renderer.sharedMaterial = useStarVfx and self._vfxMaterial or self._material
	end

	if useStarVfx then
		local config = data.config

		self._vfxMaskOffsetValue:Set(config.offsetX or 0, config.offsetY or 0, 0, 0)
		self.materialPropertyBlock:SetVector(MaskOffsetId, self._vfxMaskOffsetValue)
		self:markMaterialPropertyBlockDirty()
	end
end

function TacCharacterGameObjectComponent:_refreshOutline()
	local campId = self.parent.data.campId
	local outlineColor = TacCharacterGameObjectComponent._outlineColors[campId]

	if not outlineColor then
		local outline = campId == TacBattleAssetEnum.CampId.Enemy and TacBattleEnum.ActorOutline.Enemy or TacBattleEnum.ActorOutline.Player

		outlineColor = GameUtil.parseColor(outline.color)
		TacCharacterGameObjectComponent._outlineColors[campId] = outlineColor
	end

	self._outlineColor = outlineColor

	if self._isGpuAnim then
		local propertyBlock = self.materialPropertyBlock

		self._renderer:GetPropertyBlock(propertyBlock)
		self:_writeOwnProperties(propertyBlock)
		self:markMaterialPropertyBlockDirty()
	else
		self:applyMaterialPropertyBlock()
	end
end

function TacCharacterGameObjectComponent:_writeOwnProperties(propertyBlock)
	propertyBlock:SetColor(OutlineColorId, self._outlineColor)
	propertyBlock:SetVector(HitFlashId, self._hitFlashValue)

	if self._useStarVfx then
		propertyBlock:SetVector(MaskOffsetId, self._vfxMaskOffsetValue)
	end
end

function TacCharacterGameObjectComponent:applyMaterialPropertyBlock()
	local propertyBlock = self.materialPropertyBlock

	if not self._isGpuAnim then
		self._renderer:GetPropertyBlock(propertyBlock)

		local sprite = self._spriteRenderer.sprite

		if sprite then
			propertyBlock:SetTexture(MainTexId, sprite.texture)
		end

		self:_writeOwnProperties(propertyBlock)
	end

	self._renderer:SetPropertyBlock(propertyBlock)

	self._materialPropertyBlockDirty = false

	if self._propertyBlockDirtyIndex and self.world and self.world.simulation then
		self.world.simulation:unmarkPropertyBlockDirty(self)
	end
end

function TacCharacterGameObjectComponent:markMaterialPropertyBlockDirty()
	self._materialPropertyBlockDirty = true

	if self.world and self.world.simulation then
		self.world.simulation:markPropertyBlockDirty(self)
	end
end

function TacCharacterGameObjectComponent:flushMaterialPropertyBlock()
	if self._materialPropertyBlockDirty then
		self:applyMaterialPropertyBlock()
	end
end

function TacCharacterGameObjectComponent:setHitFlash(r, g, b, weight)
	local value = self._hitFlashValue

	if value.w == weight and (weight == 0 or value.x == r and value.y == g and value.z == b) then
		return
	end

	value:Set(r, g, b, weight)
	self.materialPropertyBlock:SetVector(HitFlashId, value)
	self:markMaterialPropertyBlockDirty()
end

function TacCharacterGameObjectComponent:cacheHitFeedbackGeometry()
	if self._hitRect then
		return true
	end

	local minX, minY, maxX, maxY = self:getSpriteLocalRect()

	if not minX or maxX <= minX or maxY <= minY then
		return false
	end

	local sprite = self._spriteTransform
	local scaleTransform = self._scaleTransform
	local anchor = UnityEngine.GameObject.New("hitAnchor").transform

	anchor:SetParent(scaleTransform, false)

	anchor.localPosition = sprite.localPosition
	anchor.localRotation = sprite.localRotation

	transformhelper.setLocalScale(anchor, 1, 1, 1)

	local pivot = UnityEngine.GameObject.New("hitPivot").transform

	pivot:SetParent(scaleTransform, false)
	sprite:SetParent(pivot, false)

	local footX = (minX + maxX) * 0.5

	self._hitFoot = scaleTransform:InverseTransformPoint(anchor:TransformPoint(footX, minY, 0))
	self._hitFlippedFoot = scaleTransform:InverseTransformPoint(anchor:TransformPoint(-footX, minY, 0))
	self._hitRect = {
		minX,
		minY,
		maxX,
		maxY
	}
	self._hitAnchorTransform = anchor
	self._hitPivotTransform = pivot

	return true
end

function TacCharacterGameObjectComponent:setHitFeedbackScale(x, y)
	local flipX = self.parent.data.flipX

	if self._hitScaleX == x and self._hitScaleY == y and (x == 1 and y == 1 or self._hitPivotFlipX == flipX) then
		return true
	end

	if not self:cacheHitFeedbackGeometry() then
		return false
	end

	local foot = flipX and self._hitFlippedFoot or self._hitFoot
	local pivot = self._hitPivotTransform

	transformhelper.setLocalScale(pivot, x, y, y)
	transformhelper.setLocalPos(pivot, (1 - x) * foot.x, (1 - y) * foot.y, (1 - y) * foot.z)

	self._hitScaleX, self._hitScaleY = x, y
	self._hitPivotFlipX = flipX

	return true
end

function TacCharacterGameObjectComponent:getSpriteLocalRect()
	if self._idleRect then
		local rect = self._idleRect

		return rect.x, rect.y, rect.x + rect.z, rect.y + rect.w
	end

	local sprite = self._spriteRenderer and self._spriteRenderer.sprite

	if not sprite then
		return nil
	end

	local bounds = sprite.bounds

	return bounds.min.x, bounds.min.y, bounds.max.x, bounds.max.y
end

function TacCharacterGameObjectComponent:_getAttachmentRect()
	local rect = self._hitRect

	if rect then
		return rect[1], rect[2], rect[3], rect[4]
	end

	return self:getSpriteLocalRect()
end

function TacCharacterGameObjectComponent:getSpriteCenterPositionXYZ()
	local minX, minY, maxX, maxY = self:_getAttachmentRect()

	if not minX then
		return self.parent.data:getPosition()
	end

	local centerX = (minX + maxX) * 0.5 * (self.parent.data.flipX and -1 or 1)
	local anchor = self._hitAnchorTransform or self._spriteTransform

	return SLFramework.TransformHelper.LocalPosToWorldPos(anchor, centerX, (minY + maxY) * 0.5, 0, 0, 0, 0)
end

function TacCharacterGameObjectComponent:getSpriteTopPosition(offset)
	local minX, _, maxX, maxY = self:_getAttachmentRect()

	if not minX then
		return Vector3.New(self.parent.data:getPosition())
	end

	local anchor = self._hitAnchorTransform or self._spriteTransform
	local position = anchor:TransformPoint((minX + maxX) * 0.5, maxY, 0)

	return Vector3.New(position.x, position.y + (offset or 0), position.z)
end

return TacCharacterGameObjectComponent
