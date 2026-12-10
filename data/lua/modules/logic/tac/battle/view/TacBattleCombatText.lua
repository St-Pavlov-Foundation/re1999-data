-- chunkname: @modules/logic/tac/battle/view/TacBattleCombatText.lua

module("modules.logic.tac.battle.view.TacBattleCombatText", package.seeall)

local TacBattleCombatText = class("TacBattleCombatText", LuaCompBase)
local CoinIconLayoutHalfWidth = 18

function TacBattleCombatText:init(viewGO)
	self.viewGO = viewGO
	self._canvasTr = viewGO.transform
	self._canvas = viewGO:GetComponent(typeof(UnityEngine.Canvas))
	self._coinTemplateGo = gohelper.findChild(viewGO, "EngineerCoin")
	self._maxPoolCount = 32
	self._topOffsetY = 0.2
	self._coinDuration = 1.05
	self._coinPopDuration = 0.16666666666666666
	self._coinFadeStart = 0.72
	self._coinHeadGap = 12
	self._activeItems = {}
	self._idleItems = {}
	self._coinLoader = nil
	self._coinTexture = nil
	self._canvas.enabled = false
end

function TacBattleCombatText:onDestroy()
	self:releaseResources()
end

function TacBattleCombatText:prepareCoinIcon()
	if self._coinLoader then
		return
	end

	local currency = CurrencyConfig.instance:getCurrencyCo(CurrencyEnum.CurrencyType.TacPveGold)
	local path = ResUrl.getCurrencyItemIcon(currency.icon)

	self._coinLoader = LoaderComponent.New()

	self._coinLoader:loadAsset(path, self._onCoinIconLoaded, self, nil, path)
end

function TacBattleCombatText:_onCoinIconLoaded(assetItem, path)
	local texture = assetItem:GetResource(path, typeof(UnityEngine.Texture2D))

	self._coinTexture = texture

	if not texture then
		return
	end

	local items = self._activeItems

	for index = 1, #items do
		local item = items[index]

		item.iconTexture = texture
		item.iconImage.texture = texture

		self:_applyItemFrame(item)
	end
end

function TacBattleCombatText:releaseResources()
	self:clear()

	for index = 1, #self._idleItems do
		local item = self._idleItems[index]

		if item.iconTexture then
			item.iconImage.texture = nil
			item.iconTexture = nil
		end
	end

	if self._coinLoader then
		self._coinLoader:releaseSelf()

		self._coinLoader = nil
	end

	self._coinTexture = nil
end

function TacBattleCombatText:getCreatedCount()
	return #self._activeItems + #self._idleItems
end

function TacBattleCombatText:prewarm()
	if self:getCreatedCount() >= self._maxPoolCount then
		return
	end

	local item = self:_createItem()

	self:_setItemAmount(item, 1)

	self._idleItems[#self._idleItems + 1] = item
end

function TacBattleCombatText:showCoin(actor, coinCount)
	local item = table.remove(self._idleItems) or self:_createItem()
	local worldPos = actor.gameObject:getSpriteTopPosition(self._topOffsetY)

	item.worldX, item.worldY, item.worldZ = worldPos.x, worldPos.y, worldPos.z
	item.elapsed = 0

	local value = math.floor(math.abs(coinCount) + 0.5)

	self:_setItemAmount(item, value)

	if self._coinTexture and item.iconTexture ~= self._coinTexture then
		item.iconTexture = self._coinTexture
		item.iconImage.texture = self._coinTexture
	end

	self:_projectItem(item)

	self._activeItems[#self._activeItems + 1] = item

	if #self._activeItems == 1 then
		self._canvas.enabled = true
	end
end

function TacBattleCombatText:_setItemAmount(item, value)
	if item.displayedAmount == value then
		return
	end

	item.text.text = "+" .. value

	local amountHalfWidth = math.max(item.text.preferredWidth * 0.5, CoinIconLayoutHalfWidth)

	recthelper.setAnchor(item.iconTr, -CoinIconLayoutHalfWidth - amountHalfWidth, 0)

	item.displayedAmount = value
end

function TacBattleCombatText:update(dt)
	local items = self._activeItems
	local count = #items

	if count == 0 or dt <= 0 then
		return
	end

	local duration = self._coinDuration

	for index = count, 1, -1 do
		local item = items[index]
		local elapsed = item.elapsed + dt

		if duration <= elapsed then
			self:_recycleItemAt(index)
		else
			item.elapsed = elapsed

			self:_applyItemFrame(item)
		end
	end

	if #items == 0 then
		self._canvas.enabled = false
	end
end

function TacBattleCombatText:refreshLayout()
	local items = self._activeItems

	for index = 1, #items do
		self:_projectItem(items[index])
	end
end

function TacBattleCombatText:clear()
	local items = self._activeItems

	if #items == 0 then
		return
	end

	for index = #items, 1, -1 do
		self:_recycleItemAt(index)
	end

	self._canvas.enabled = false
end

function TacBattleCombatText:_createItem()
	local go = gohelper.clone(self._coinTemplateGo, self.viewGO, "EngineerCoin")

	gohelper.setActive(go, true)

	local text = go:GetComponent(gohelper.Type_TextMesh)
	local textRenderer = text.canvasRenderer

	textRenderer:SetAlpha(0)

	local iconImage = gohelper.findChildComponent(go, "icon", gohelper.Type_RawImage)
	local iconRenderer = iconImage.canvasRenderer

	iconRenderer:SetAlpha(0)

	return {
		lastTextAlpha = 0,
		lastIconScale = 1,
		lastIconAlpha = 0,
		rootTr = go.transform,
		text = text,
		textRenderer = textRenderer,
		iconTr = iconImage.transform,
		iconImage = iconImage,
		iconRenderer = iconRenderer
	}
end

function TacBattleCombatText:_recycleItemAt(index)
	local items = self._activeItems
	local item = items[index]
	local lastIndex = #items

	if index < lastIndex then
		items[index] = items[lastIndex]
	end

	items[lastIndex] = nil

	if item.lastTextAlpha ~= 0 then
		item.lastTextAlpha = 0

		item.textRenderer:SetAlpha(0)
	end

	if item.lastIconAlpha ~= 0 then
		item.lastIconAlpha = 0

		item.iconRenderer:SetAlpha(0)
	end

	local idleItems = self._idleItems

	if #idleItems < self._maxPoolCount then
		idleItems[#idleItems + 1] = item
	else
		gohelper.destroy(item.rootTr.gameObject)
	end
end

function TacBattleCombatText:_projectItem(item)
	item.startX, item.startY = recthelper.worldPosToAnchorPosXYZ(item.worldX, item.worldY, item.worldZ, self._canvasTr)
	item.lastY = nil

	self:_applyItemFrame(item)
end

function TacBattleCombatText:_applyItemFrame(item)
	local t = item.elapsed
	local fade = self:_smoothStep((t - self._coinFadeStart) / (self._coinDuration - self._coinFadeStart))
	local lift = 32 * self:_smoothStep(t / 0.32) - 12 * self:_smoothStep((t - 0.26) / 0.2) + 10 * fade
	local y = item.startY + self._coinHeadGap + lift

	if not item.lastY then
		item.lastY = y

		recthelper.setAnchor(item.rootTr, item.startX + CoinIconLayoutHalfWidth, y)
	elseif item.lastY ~= y then
		item.lastY = y

		recthelper.setAnchorY(item.rootTr, y)
	end

	local textAlpha = self:_smoothStep((t - 0.1) / 0.13) * (1 - fade)

	if item.lastTextAlpha ~= textAlpha then
		item.lastTextAlpha = textAlpha

		item.textRenderer:SetAlpha(textAlpha)
	end

	if item.iconTexture then
		local popDuration = self._coinPopDuration
		local scale = 1.2 * self:_smoothStep(t / popDuration) - 0.2 * self:_smoothStep((t - popDuration) / popDuration)

		if item.lastIconScale ~= scale then
			item.lastIconScale = scale

			transformhelper.setLocalScale(item.iconTr, scale, scale, 1)
		end

		local iconAlpha = 1 - fade

		if item.lastIconAlpha ~= iconAlpha then
			item.lastIconAlpha = iconAlpha

			item.iconRenderer:SetAlpha(iconAlpha)
		end
	end
end

function TacBattleCombatText:_smoothStep(t)
	if t <= 0 then
		return 0
	end

	if t >= 1 then
		return 1
	end

	return t * t * (3 - 2 * t)
end

return TacBattleCombatText
