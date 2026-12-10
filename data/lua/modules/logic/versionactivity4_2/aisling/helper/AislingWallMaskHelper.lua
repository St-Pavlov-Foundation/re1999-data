-- chunkname: @modules/logic/versionactivity4_2/aisling/helper/AislingWallMaskHelper.lua

module("modules.logic.versionactivity4_2.aisling.helper.AislingWallMaskHelper", package.seeall)

local AislingWallMaskHelper = class("AislingWallMaskHelper")
local baseTexId = UnityEngine.Shader.PropertyToID("_BaseTex")
local baseUVId = UnityEngine.Shader.PropertyToID("_BaseUV")
local maskUVId = UnityEngine.Shader.PropertyToID("_MaskUV")

function AislingWallMaskHelper:ctor()
	self._texture = nil
	self._texWidth = 0
	self._texHeight = 0
	self._textureAssetMO = nil
	self._textureAssetId = nil
	self._baseMaterial = nil
	self._materialAssetMO = nil
	self._materialAssetId = nil
	self._textureLoadFailed = false
	self._materialLoadFailed = false
	self._maskSprite = nil
	self._maskUV = nil
	self._loading = false
	self._pendingCount = 0
	self._loadCallback = nil
	self._loadCallbackObj = nil
	self._cellMaterialCache = {}
end

function AislingWallMaskHelper:load(callback, callbackObj)
	if self:isLoadFinished() then
		if callback then
			callback(callbackObj)
		end

		return
	end

	self._loadCallback = callback
	self._loadCallbackObj = callbackObj

	self:_startLoad()
end

function AislingWallMaskHelper:_startLoad()
	if self._loading then
		return
	end

	local needTexture = not self._texture
	local needMaterial = not self._baseMaterial

	self._loading = true
	self._pendingCount = (needTexture and 1 or 0) + (needMaterial and 1 or 0)

	if self._pendingCount == 0 then
		self._loading = false

		self:_onLoadFinish()

		return
	end

	if needTexture then
		self._textureAssetId = ResMgr.getAbAsset(AislingEnum.WallMaskResPath, self._onTextureLoaded, self, self._textureAssetId)
	end

	if needMaterial then
		self._materialAssetId = ResMgr.getAbAsset(AislingEnum.WallMaskMaterialResPath, self._onMaterialLoaded, self, self._materialAssetId)
	end
end

function AislingWallMaskHelper:_onTextureLoaded(assetMO)
	self._textureAssetId = nil

	local texture = assetMO and assetMO.IsLoadSuccess and assetMO:getResource() or nil

	if texture then
		self._textureAssetMO = assetMO
		self._texture = texture
		self._texWidth = texture.width
		self._texHeight = texture.height
	else
		self._textureLoadFailed = true

		logError(string.format("[AislingWallMaskHelper] 墙体底图加载失败:%s", AislingEnum.WallMaskResPath))
	end

	self:_onLoadStep()
end

function AislingWallMaskHelper:_onMaterialLoaded(assetMO)
	self._materialAssetId = nil

	local material = assetMO and assetMO.IsLoadSuccess and assetMO:getResource() or nil

	if material then
		self._materialAssetMO = assetMO
		self._baseMaterial = material
	else
		self._materialLoadFailed = true

		logError(string.format("[AislingWallMaskHelper] 墙体遮罩材质加载失败:%s", AislingEnum.WallMaskMaterialResPath))
	end

	self:_onLoadStep()
end

function AislingWallMaskHelper:_onLoadStep()
	self._pendingCount = self._pendingCount - 1

	if self._pendingCount > 0 then
		return
	end

	self._loading = false

	self:_onLoadFinish()
end

function AislingWallMaskHelper:_onLoadFinish()
	if not self:isLoadFinished() then
		self._loadCallback, self._loadCallbackObj = nil

		return
	end

	local callback, callbackObj = self._loadCallback, self._loadCallbackObj

	self._loadCallback, self._loadCallbackObj = nil

	if callback then
		callback(callbackObj)
	end
end

function AislingWallMaskHelper:isReady()
	return self._texture ~= nil and self._baseMaterial ~= nil and self._maskUV ~= nil
end

function AislingWallMaskHelper:isLoadFinished()
	if self._textureLoadFailed or self._materialLoadFailed then
		return true
	end

	return self._texture ~= nil and self._baseMaterial ~= nil
end

function AislingWallMaskHelper:setMaskSprite(sprite)
	if not sprite or self._maskSprite == sprite then
		return
	end

	self._maskSprite = sprite

	self:_refreshMaskUV()
end

function AislingWallMaskHelper:_refreshMaskUV()
	local sprite = self._maskSprite

	if not sprite then
		return
	end

	local texture = sprite.texture

	if not texture then
		logError("[AislingWallMaskHelper] 围墙体贴图缺失, 无法生成底图遮罩")

		self._maskSprite = nil

		return
	end

	local texWidth, texHeight = texture.width, texture.height

	if texWidth <= 0 or texHeight <= 0 then
		return
	end

	local textureRect = sprite.textureRect
	local rect = sprite.rect
	local offset = sprite.textureRectOffset
	local left = textureRect.x - offset.x
	local bottom = textureRect.y - offset.y

	self._maskUV = Vector4.New(left / texWidth, bottom / texHeight, rect.width / texWidth, rect.height / texHeight)
end

function AislingWallMaskHelper:getCellMaterial(cols, rows, x, y)
	if not self._baseMaterial or not self._texture or not self._maskUV then
		return nil
	end

	if x < 0 or y < 0 or cols <= x or rows <= y then
		return nil
	end

	local key = string.format("%d_%d_%d_%d", cols, rows, x, y)
	local material = self._cellMaterialCache[key]

	if material then
		return material
	end

	material = UnityEngine.Object.Instantiate(self._baseMaterial)

	material:SetTexture(baseTexId, self._texture)
	material:SetVector(maskUVId, self._maskUV)
	material:SetVector(baseUVId, self:_getCellBaseUV(cols, rows, x, y))

	self._cellMaterialCache[key] = material

	return material
end

function AislingWallMaskHelper:_getCellBaseUV(cols, rows, x, y)
	local cropLeft, cropTop, cropWidth, cropHeight = self:_getCropRect(cols, rows)
	local cellWidth = cropWidth / cols
	local cellHeight = cropHeight / rows
	local left = self:_roundPixel(cropLeft + cellWidth * x)
	local right = self:_roundPixel(cropLeft + cellWidth * (x + 1))
	local top = self:_roundPixel(cropTop + cellHeight * y)
	local bottom = self:_roundPixel(cropTop + cellHeight * (y + 1))
	local rectWidth = math.max(right - left, 1)
	local rectHeight = math.max(bottom - top, 1)

	return Vector4.New(left / self._texWidth, (self._texHeight - bottom) / self._texHeight, rectWidth / self._texWidth, rectHeight / self._texHeight)
end

function AislingWallMaskHelper:_getCropRect(cols, rows)
	local boardAspect = cols / rows
	local texAspect = self._texWidth / self._texHeight
	local cropWidth, cropHeight

	if boardAspect <= texAspect then
		cropHeight = self._texHeight
		cropWidth = self._texHeight * boardAspect
	else
		cropWidth = self._texWidth
		cropHeight = self._texWidth / boardAspect
	end

	local left = (self._texWidth - cropWidth) * AislingEnum.WallMaskCropAnchorX
	local top = (self._texHeight - cropHeight) * AislingEnum.WallMaskCropAnchorY

	return left, top, cropWidth, cropHeight
end

function AislingWallMaskHelper:_roundPixel(value)
	return math.floor(value + 0.5)
end

function AislingWallMaskHelper:clearCellMaterials()
	for _, material in pairs(self._cellMaterialCache) do
		if material then
			UnityEngine.Object.Destroy(material)
		end
	end

	self._cellMaterialCache = {}
end

function AislingWallMaskHelper:release()
	self:clearCellMaterials()

	if self._textureAssetId then
		ResMgr.removeCallBack(self._textureAssetId)

		self._textureAssetId = nil
	end

	if self._materialAssetId then
		ResMgr.removeCallBack(self._materialAssetId)

		self._materialAssetId = nil
	end

	self._loading = false
	self._pendingCount = 0
	self._loadCallback, self._loadCallbackObj = nil
	self._textureLoadFailed = false
	self._materialLoadFailed = false

	if self._textureAssetMO then
		self._textureAssetMO:release()

		self._textureAssetMO = nil
	end

	if self._materialAssetMO then
		self._materialAssetMO:release()

		self._materialAssetMO = nil
	end

	self._baseMaterial = nil
	self._maskSprite = nil
	self._maskUV = nil
	self._texture = nil
	self._texWidth = 0
	self._texHeight = 0
end

AislingWallMaskHelper.instance = AislingWallMaskHelper.New()

return AislingWallMaskHelper
