-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterActorGroupItemComp.lua

module("modules.logic.tac.tac.view.outer.TacOuterActorGroupItemComp", package.seeall)

local TacOuterActorGroupItemComp = class("TacOuterActorGroupItemComp", LuaCompBase)
local GpuAnimActorAsset = require("modules.logic.tac.pve.asset.TacGpuAnimActorAsset")
local OutlineColorId = UnityEngine.Shader.PropertyToID("_OutlineColor")
local MaskOffsetId = UnityEngine.Shader.PropertyToID("_MaskOffset")
local SpriteUVRectId = UnityEngine.Shader.PropertyToID("_SpriteUVRect")

function TacOuterActorGroupItemComp:ctor()
	self._isPlayIdle = false
	self._controller = nil
	self._loader = nil
	self._customMaterial = nil
	self._useStarVfx = false
	self._lastVfxSprite = nil
	self._isSyncingVfxUV = false
	self._spriteUVRect = Vector4.New(0, 0, 1, 1)
	self._vfxMaskOffset = Vector4.New(0, 0, 0, 0)
	self._mergeBounds = nil
end

function TacOuterActorGroupItemComp:init(go)
	self:__onInit()

	self.go = go
	self._goMerge = gohelper.findChild(go, "#image_Merge")

	self:setMergeVisible(false)
end

function TacOuterActorGroupItemComp:onEnable()
	self:_updateStarVfxTick()

	if self._useStarVfx then
		self:_syncStarVfxUVRect()
	end
end

function TacOuterActorGroupItemComp:onDisable()
	self:_stopStarVfxTick()
end

function TacOuterActorGroupItemComp:addEventListeners()
	return
end

function TacOuterActorGroupItemComp:removeEventListeners()
	return
end

function TacOuterActorGroupItemComp:onDestroy()
	self:_stopStarVfxTick()

	self._lastVfxSprite = nil

	if self._customMaterial then
		UnityEngine.Object.Destroy(self._customMaterial)

		self._customMaterial = nil
	end
end

function TacOuterActorGroupItemComp:initItem(actorData, isPlayIdle, loader)
	self._loader = loader
	self._isPlayIdle = isPlayIdle == true

	if not self.actorGroupItem then
		self.actorGroupItem = {}
		self.actorGroupItem.go = self.go
		self.actorGroupItem.actorRoot = gohelper.findChild(self.go, "#go_ActorRoot")
		self.actorGroupItem.actorItemGO = gohelper.findChild(self.actorGroupItem.actorRoot, "actor")
		self.actorGroupItem.actorItemList = {}

		gohelper.setActive(self.actorGroupItem.actorItemGO, false)
	end

	self.actorGroupItem.id = actorData.id
	self.actorGroupItem.level = actorData.level or 1
	self.actorGroupItem.flipX = actorData.flipX ~= false
	self.actorGroupItem.outlineColor = actorData.outlineColor
	self.actorGroupItem.actorConfig = TacBattleConfig.instance:getUnitConfig(actorData.id)
	self.actorGroupItem.actorOffsetConfig = TacOuterConfig.instance:getActorOffsetConfig(actorData.id, actorData.level)

	gohelper.setActive(self.actorGroupItem.go, true)
	self:refreshActorList(self.actorGroupItem)

	return self.actorGroupItem
end

function TacOuterActorGroupItemComp:refreshActorList(actorGroupItem)
	local controllerPath = string.format(TacEnum.ActorAnimatorPath, actorGroupItem.actorConfig.res)
	local assetItem = self._loader:getAssetItem(controllerPath)

	if not assetItem then
		logError("UI 角色动画加载失败：" .. controllerPath)

		return
	end

	self._controller = assetItem:GetResource()

	local actorOffsetList = GameUtil.splitString2(actorGroupItem.actorOffsetConfig.uiOffset, true)
	local scale = actorGroupItem.actorOffsetConfig.scale
	local spriteScaleX = actorGroupItem.flipX and -1 or 1
	local baseMaterial = gohelper.findChildImage(actorGroupItem.actorItemGO, "sprite").material
	local useStarVfx = TacEnum.EnableActorStarVfx and actorGroupItem.level >= TacBattleEnum.ActorStarVfxMinLevel and GpuAnimActorAsset[actorGroupItem.actorConfig.res] == true

	self._useStarVfx = useStarVfx
	self._lastVfxSprite = nil

	local material = baseMaterial

	if actorGroupItem.outlineColor or useStarVfx then
		if not self._customMaterial then
			self._customMaterial = UnityEngine.Object.Instantiate(baseMaterial)
		end

		if actorGroupItem.outlineColor then
			self._customMaterial:SetColor(OutlineColorId, GameUtil.parseColor(actorGroupItem.outlineColor))
		else
			self._customMaterial:SetColor(OutlineColorId, baseMaterial:GetColor(OutlineColorId))
		end

		if useStarVfx then
			local config = actorGroupItem.actorConfig

			self._customMaterial:EnableKeyword("ENABLE_VFX_MAP")
			self._customMaterial:SetFloat("__enable_vfx_map", 1)
			self._vfxMaskOffset:Set(config.offsetX or 0, config.offsetY or 0, 0, 0)
			self._customMaterial:SetVector(MaskOffsetId, self._vfxMaskOffset)
		else
			self._customMaterial:DisableKeyword("ENABLE_VFX_MAP")
			self._customMaterial:SetFloat("__enable_vfx_map", 0)
		end

		material = self._customMaterial
	end

	local shadowImage = gohelper.findChildImage(actorGroupItem.actorItemGO, "shadow")
	local shadowOffset = shadowImage.transform.anchoredPosition
	local spriteConfig = TacBattleConfig.instance:getActorSpriteConfig(actorGroupItem.id)
	local shadowPixelScale = 1 / (spriteConfig.uiPixelToWorldScale * shadowImage.sprite.pixelsPerUnit)
	local shadowScale = spriteConfig.shadowScale * shadowPixelScale

	for index, offsetData in ipairs(actorOffsetList) do
		local actorItem = actorGroupItem.actorItemList[index]

		if not actorItem then
			actorItem = {
				index = index,
				go = gohelper.create2d(actorGroupItem.actorRoot, "actorItem_" .. index)
			}

			local actorGo = gohelper.clone(actorGroupItem.actorItemGO, actorItem.go, "actor")

			actorItem.sprite = gohelper.findChildImage(actorGo, "sprite")
			actorItem.shadowTransform = gohelper.findChild(actorGo, "shadow").transform
			actorItem.animator = gohelper.findChildAnim(actorGo, "sprite")
			actorItem.mergeAnimator = gohelper.findComponentAnim(actorGo)

			gohelper.setActive(actorGo, true)

			actorGroupItem.actorItemList[index] = actorItem
		end

		actorItem.offsetData = offsetData
		actorItem.sprite.material = material

		if material == self._customMaterial then
			actorItem.sprite:SetMaterialDirty()
		end

		gohelper.setActive(actorItem.go, true)
		recthelper.setAnchor(actorItem.go.transform, offsetData[1], offsetData[2])
		transformhelper.setLocalScale(actorItem.go.transform, scale, scale, scale)
		recthelper.setAnchor(actorItem.shadowTransform, shadowOffset.x * shadowPixelScale, shadowOffset.y * shadowPixelScale)
		transformhelper.setLocalScale(actorItem.shadowTransform, shadowScale, shadowScale, shadowScale)
		self:_resetActorAnimations(actorItem)
		transformhelper.setLocalScale(actorItem.sprite.transform, spriteScaleX, 1, 1)
	end

	for index = #actorOffsetList + 1, #actorGroupItem.actorItemList do
		local actorItem = actorGroupItem.actorItemList[index]

		gohelper.setActive(actorItem.go, false)
		recthelper.setAnchor(actorItem.go.transform, 0, 0)
		transformhelper.setLocalScale(actorItem.go.transform, 1, 1, 1)
	end

	if useStarVfx then
		self:_syncStarVfxUVRect()
	end

	self:_updateStarVfxTick()

	if self._goMerge.activeSelf then
		self:_updateMergePosition()
	end
end

function TacOuterActorGroupItemComp:_updateStarVfxTick()
	local shouldSync = self._useStarVfx and self._isPlayIdle and not gohelper.isNil(self.go) and self.go.activeInHierarchy

	if shouldSync then
		if not self._isSyncingVfxUV then
			self._isSyncingVfxUV = true

			LateUpdateBeat:Add(self._syncStarVfxUVRect, self)
		end
	else
		self:_stopStarVfxTick()
	end
end

function TacOuterActorGroupItemComp:_stopStarVfxTick()
	if self._isSyncingVfxUV then
		self._isSyncingVfxUV = false

		LateUpdateBeat:Remove(self._syncStarVfxUVRect, self)
	end
end

function TacOuterActorGroupItemComp:_syncStarVfxUVRect()
	if not self._useStarVfx or not self._customMaterial or not self.actorGroupItem then
		return
	end

	local firstItem = self.actorGroupItem.actorItemList[1]

	if not firstItem or not firstItem.go.activeSelf then
		return
	end

	local image = firstItem.sprite
	local sprite = image.sprite

	if not sprite or sprite == self._lastVfxSprite then
		return
	end

	local texture = sprite.texture

	if not texture or texture.width <= 0 or texture.height <= 0 then
		return
	end

	local rect = sprite.textureRect
	local invWidth = 1 / texture.width
	local invHeight = 1 / texture.height

	self._spriteUVRect:Set(rect.x * invWidth, rect.y * invHeight, rect.width * invWidth, rect.height * invHeight)
	self._customMaterial:SetVector(SpriteUVRectId, self._spriteUVRect)

	local renderMaterial = image.materialForRendering

	if renderMaterial and renderMaterial ~= self._customMaterial then
		renderMaterial:SetVector(SpriteUVRectId, self._spriteUVRect)
	end

	self._lastVfxSprite = sprite
end

function TacOuterActorGroupItemComp:_resetActorAnimations(actorItem)
	local mergeAnimator = actorItem.mergeAnimator
	local clips = mergeAnimator.runtimeAnimatorController.animationClips

	for index = 0, clips.Length - 1 do
		if clips[index].name == "actor_ui_dile" then
			clips[index]:SampleAnimation(mergeAnimator.gameObject, 0)

			break
		end
	end

	local animator = actorItem.animator

	animator.runtimeAnimatorController = self._controller

	self._controller.animationClips[0]:SampleAnimation(animator.gameObject, 0)

	animator.enabled = self._isPlayIdle

	if actorItem.go.activeInHierarchy then
		mergeAnimator:Play("dile", 0, 0)
		mergeAnimator:Update(0)

		if self._isPlayIdle then
			animator:Play(TacBattleAssetEnum.AnimState.Idle, 0, 0)
			animator:Update(0)
		end
	end
end

function TacOuterActorGroupItemComp:setSpriteColor(colorStr)
	for _, actorItem in ipairs(self.actorGroupItem.actorItemList) do
		SLFramework.UGUI.GuiHelper.SetColor(actorItem.sprite, colorStr)
	end
end

function TacOuterActorGroupItemComp:setMergeVisible(visible, boundsTransform)
	self._mergeBounds = boundsTransform

	if visible then
		self:_updateMergePosition()
	end

	gohelper.setActive(self._goMerge, visible)
end

function TacOuterActorGroupItemComp:getBounds(relativeTransform)
	local left, bottom = math.huge, math.huge
	local right, top = -math.huge, -math.huge

	for _, actorItem in ipairs(self.actorGroupItem.actorItemList) do
		if actorItem.go.activeSelf then
			local spriteTransform = actorItem.sprite.transform
			local rect = spriteTransform.rect

			for corner = 1, 4 do
				local x = corner <= 2 and rect.xMin or rect.xMax
				local y = corner % 2 == 1 and rect.yMin or rect.yMax
				local position = relativeTransform:InverseTransformPoint(spriteTransform:TransformPoint(x, y, 0))

				left = math.min(left, position.x)
				bottom = math.min(bottom, position.y)
				right = math.max(right, position.x)
				top = math.max(top, position.y)
			end
		end
	end

	return left, bottom, right, top
end

function TacOuterActorGroupItemComp:_updateMergePosition()
	local mergeTransform = self._goMerge.transform
	local rootTransform = mergeTransform.parent
	local _, _, right, top = self:getBounds(rootTransform)
	local rect = mergeTransform.rect
	local scaleX, scaleY = transformhelper.getLocalScale(mergeTransform)
	local offset = TacEnum.MergeArrowOffset
	local x = right + (offset.x - rect.xMin) * scaleX
	local y = top + (offset.y - rect.yMax) * scaleY

	if self._mergeBounds then
		local bounds = self._mergeBounds.rect
		local min = rootTransform:InverseTransformPoint(self._mergeBounds:TransformPoint(bounds.xMin, bounds.yMin, 0))
		local max = rootTransform:InverseTransformPoint(self._mergeBounds:TransformPoint(bounds.xMax, bounds.yMax, 0))

		x = math.max(min.x - rect.xMin * scaleX, math.min(x, max.x - rect.xMax * scaleX))
		y = math.max(min.y - rect.yMin * scaleY, math.min(y, max.y - rect.yMax * scaleY))
	end

	transformhelper.setLocalPosXY(mergeTransform, x, y)
end

function TacOuterActorGroupItemComp:playMergeAnimation()
	for _, actorItem in ipairs(self.actorGroupItem.actorItemList) do
		if actorItem.go.activeSelf then
			actorItem.mergeAnimator:Play("merge", 0, 0)
			actorItem.mergeAnimator:Update(0)
		end
	end
end

function TacOuterActorGroupItemComp:setLimitHeight(limitHeight, notSelfScale)
	if not self.actorGroupItem or not limitHeight or limitHeight <= 0 then
		return
	end

	local maxHeight = 0

	for _, actorItem in ipairs(self.actorGroupItem.actorItemList) do
		if actorItem.go.activeSelf then
			local itemScaleX, itemScaleY = transformhelper.getLocalScale(actorItem.go.transform)
			local height = recthelper.getHeight(actorItem.sprite.transform) * itemScaleY
			local width = recthelper.getWidth(actorItem.sprite.transform) * itemScaleX
			local size = math.max(height, width)

			maxHeight = math.max(maxHeight, size)
		end
	end

	local scale = 1

	if limitHeight < maxHeight then
		scale = limitHeight / maxHeight
	end

	if not notSelfScale then
		scale = scale * self.actorGroupItem.actorOffsetConfig.scale
	end

	transformhelper.setLocalScale(self.actorGroupItem.go.transform, scale, scale, scale)

	local mergeScale = 1 / scale

	transformhelper.setLocalScale(self._goMerge.transform, mergeScale, mergeScale, mergeScale)

	if self._goMerge.activeSelf then
		self:_updateMergePosition()
	end
end

function TacOuterActorGroupItemComp:setActorInGridCenter()
	local minY, maxY

	for _, actorItem in ipairs(self.actorGroupItem.actorItemList) do
		local anchorY = recthelper.getAnchorY(actorItem.go.transform)

		minY = minY and Mathf.Min(minY, anchorY) or anchorY
		maxY = maxY and Mathf.Max(maxY, anchorY) or anchorY
	end

	local center = (minY - maxY) / 2

	recthelper.setAnchorY(self.actorGroupItem.actorRoot.transform, center)
end

return TacOuterActorGroupItemComp
