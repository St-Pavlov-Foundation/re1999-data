-- chunkname: @modules/logic/handbook/view/HandbookSkinSuitDetailViewBase.lua

module("modules.logic.handbook.view.HandbookSkinSuitDetailViewBase", package.seeall)

local HandbookSkinSuitDetailViewBase = class("HandbookSkinSuitDetailViewBase", BaseView)

HandbookSkinSuitDetailViewBase.contentPath = "#go_scroll/Viewport/#go_storyStages"
HandbookSkinSuitDetailViewBase.scrollBgPath = "#go_scrollBg"
HandbookSkinSuitDetailViewBase.bgPathList = {
	"#go_scrollBg/Viewport/#go_contentBg/#simage_FullBG",
	"#go_scroll/Viewport/#go_storyStages/#simage_FullBG"
}
HandbookSkinSuitDetailViewBase.scrollableDiff = 50
HandbookSkinSuitDetailViewBase.descTextPath = "#go_scroll/Viewport/#go_storyStages/#txt_Descr"
HandbookSkinSuitDetailViewBase.descTextMaxNum = 3

function HandbookSkinSuitDetailViewBase:onInitView()
	self:initImageBg()

	self._skinItemRoot = gohelper.findChild(self.viewGO, HandbookSkinSuitDetailViewBase.contentPath)
	self._goscroll = gohelper.findChild(self.viewGO, "#go_scroll")
	self._scroll = self._goscroll and self._goscroll:GetComponent(gohelper.Type_ScrollRect)
	self._textSkinThemeDescr = gohelper.findChildText(self.viewGO, HandbookSkinSuitDetailViewBase.descTextPath)

	self:initDescTextList()

	self._viewAnimator = self.viewGO:GetComponent(gohelper.Type_Animator)
	self._bgTrans = self._imageBg and self._imageBg.transform

	if self._scroll and self._scroll.content and not self._panChildStartXList then
		local content = self._scroll.content

		self._panChildStartXList = {}

		for i = 1, content.childCount do
			local child = content:GetChild(i - 1)

			self._panChildStartXList[i] = {
				trans = child,
				x = child.anchoredPosition.x
			}
		end
	end

	self:initScrollBg()
	self:checkScrollable()

	if self._editableInitView then
		self:_editableInitView()
	end

	self:syncScrollBg()
end

function HandbookSkinSuitDetailViewBase:initImageBg()
	self._imageBg = nil

	for _, path in ipairs(HandbookSkinSuitDetailViewBase.bgPathList) do
		self._imageBg = gohelper.findChildSingleImage(self.viewGO, path)

		if self._imageBg then
			break
		end
	end
end

function HandbookSkinSuitDetailViewBase:initScrollBg()
	self._scrollBgContent = nil
	self._goscrollBg = gohelper.findChild(self.viewGO, HandbookSkinSuitDetailViewBase.scrollBgPath)

	if not self._goscrollBg then
		return
	end

	self._scrollBg = self._goscrollBg:GetComponent(gohelper.Type_ScrollRect)

	if not self._scrollBg then
		return
	end

	self._scrollBg.horizontal = false
	self._scrollBg.vertical = false
	self._scrollBgContent = self._scrollBg.content

	if self._scrollBgContent then
		self._scrollBgStartX = self._scrollBgContent.anchoredPosition.x
	end

	if self._scroll then
		self._scrollStartProgress = self._scroll.horizontalNormalizedPosition
	end
end

function HandbookSkinSuitDetailViewBase:checkScrollable()
	if not self._scroll then
		return
	end

	local wasPan = self._bgPanMode

	self._bgPanMode = false

	self:_restorePanChildren()
	self:_calcContentVisualBounds()

	local scrollWidth

	if self._scrollBg then
		if self._contentVisualMinX then
			scrollWidth = self._contentVisualMaxX - self._contentVisualMinX
		else
			local content = self._scroll.content

			scrollWidth = content and recthelper.getWidth(content) or 0
		end
	else
		scrollWidth = self:getBgWidth()
	end

	local uiRoot = ViewMgr.instance:getUIRoot()
	local uiRootWidth = uiRoot and recthelper.getWidth(uiRoot.transform) or 0

	if scrollWidth - uiRootWidth < HandbookSkinSuitDetailViewBase.scrollableDiff then
		self:_calcPanFgOffsetRange()

		local fgTravel = (self._panFgMaxOffset or 0) - (self._panFgMinOffset or 0)

		if self._scrollBg and fgTravel >= HandbookSkinSuitDetailViewBase.scrollableDiff then
			self._bgPanMode = true
			self._scroll.horizontal = true
			self._scroll.vertical = false
		else
			self._scroll.horizontal = false
			self._scroll.vertical = false
		end
	end

	if wasPan and not self._bgPanMode then
		self:_restorePanChildren()
	end
end

function HandbookSkinSuitDetailViewBase:_applyPanCompensation()
	if not self._bgPanMode or not self._panReady or not self._panChildStartXList then
		return
	end

	local content = self._scroll and self._scroll.content

	if not content then
		return
	end

	for _, entry in ipairs(self._panChildStartXList) do
		local pos = entry.trans.anchoredPosition

		pos.x = entry.x
		entry.trans.anchoredPosition = pos
	end
end

function HandbookSkinSuitDetailViewBase:_restorePanChildren()
	if not self._panChildStartXList then
		return
	end

	for _, entry in ipairs(self._panChildStartXList) do
		local pos = entry.trans.anchoredPosition

		pos.x = entry.x
		entry.trans.anchoredPosition = pos
	end
end

function HandbookSkinSuitDetailViewBase:_recapturePanBaseline()
	if not self._bgPanMode or not self._scroll or not self._scroll.content then
		return
	end

	local content = self._scroll.content

	self._panChildStartXList = {}

	for i = 1, content.childCount do
		local child = content:GetChild(i - 1)

		self._panChildStartXList[i] = {
			trans = child,
			x = child.anchoredPosition.x
		}
	end

	self:_calcPanFgOffsetRange()

	self._panReady = true

	self:_applyPanCompensation()
end

function HandbookSkinSuitDetailViewBase:_calcPanFgOffsetRange()
	self._panFgMinOffset = 0
	self._panFgMaxOffset = 0

	local content = self._scroll and self._scroll.content
	local viewport = self:getContentViewport()

	if not content or not viewport then
		return
	end

	local minX, maxX

	for _, txt in ipairs(self._descTextList or {}) do
		if txt then
			local bounds = UnityEngine.RectTransformUtility.CalculateRelativeRectTransformBounds(content, txt.transform)

			minX = minX and math.min(minX, bounds.min.x) or bounds.min.x
			maxX = maxX and math.max(maxX, bounds.max.x) or bounds.max.x
		end
	end

	if not minX then
		return
	end

	local half = recthelper.getWidth(viewport) / 2

	self._panFgMinOffset = math.min(0, half - maxX)
	self._panFgMaxOffset = math.max(0, -half - minX)
end

function HandbookSkinSuitDetailViewBase:_onPanLateUpdate()
	if not self._panReady then
		local anim = self._viewAnimator

		if not anim or anim:GetCurrentAnimatorStateInfo(0).normalizedTime >= 1 then
			self:_recapturePanBaseline()
		end

		return
	end

	self:_applyPanCompensation()
end

function HandbookSkinSuitDetailViewBase:_calcContentVisualBounds()
	self._contentVisualMinX = nil
	self._contentVisualMaxX = nil

	local content = self._scroll and self._scroll.content

	if not content or not self._skinItemGoList then
		return
	end

	local minX, maxX

	for _, photoGo in ipairs(self._skinItemGoList) do
		if photoGo then
			local frameGo = gohelper.findChild(photoGo, "image_Frame") or gohelper.findChild(photoGo, "root") or photoGo
			local bounds = UnityEngine.RectTransformUtility.CalculateRelativeRectTransformBounds(content, frameGo.transform)

			minX = minX and math.min(minX, bounds.min.x) or bounds.min.x
			maxX = maxX and math.max(maxX, bounds.max.x) or bounds.max.x
		end
	end

	self._contentVisualMinX = minX
	self._contentVisualMaxX = maxX
end

function HandbookSkinSuitDetailViewBase:getBgWidth()
	if not self._bgTrans then
		return 0
	end

	local bgWidth = recthelper.getWidth(self._bgTrans)

	for i = 1, self._bgTrans.childCount do
		local child = self._bgTrans:GetChild(i - 1)

		if child then
			bgWidth = bgWidth + recthelper.getWidth(child)
		end
	end

	return bgWidth
end

function HandbookSkinSuitDetailViewBase:syncScrollBg()
	if not self._scrollBgContent or not self._scroll or not self._scroll.horizontal then
		return
	end

	if self._scrollBgStartX == nil then
		return
	end

	local bgPos = self._scrollBgContent.anchoredPosition

	if self._bgPanMode then
		local content = self._scroll.content
		local offsetX = content and content.anchoredPosition.x or 0
		local fgOffset = math.min(math.max(offsetX, self._panFgMinOffset or 0), self._panFgMaxOffset or 0)

		bgPos.x = self._scrollBgStartX + fgOffset
	else
		if self._scrollStartProgress == nil then
			return
		end

		local travel = self._bgScrollTravel or 0

		if travel <= 0 then
			return
		end

		bgPos.x = self._scrollBgStartX + travel * (self._scrollStartProgress - self._scroll.horizontalNormalizedPosition)
	end

	self._scrollBgContent.anchoredPosition = bgPos
end

function HandbookSkinSuitDetailViewBase:_clampScrollToVisualBounds()
	if self._bgPanMode then
		return
	end

	if not self._scrollBg or not self._scroll or not self._scroll.horizontal then
		return
	end

	if not self._contentVisualMinX then
		return
	end

	local content = self._scroll.content
	local viewport = self:getContentViewport()

	if not content or not viewport then
		return
	end

	local viewportWidth = recthelper.getWidth(viewport)
	local scrollable = recthelper.getWidth(content) - viewportWidth

	if scrollable <= 0 then
		return
	end

	local half = viewportWidth / 2
	local pmin = math.max(0, (self._contentVisualMinX + half) / scrollable + 0.5)
	local pmax = math.min(1, (self._contentVisualMaxX - half) / scrollable + 0.5)

	if pmax <= pmin then
		return
	end

	local progress = self._scroll.horizontalNormalizedPosition
	local clamped = math.min(math.max(progress, pmin), pmax)

	if math.abs(clamped - progress) > 0.0001 then
		self._scroll.horizontalNormalizedPosition = clamped
	end
end

function HandbookSkinSuitDetailViewBase:_calcBgVisualBounds()
	if not self._scrollBgContent or not self._bgTrans then
		return nil, nil
	end

	local bgRoot = self._scrollBgContent
	local minX, maxX

	local function encapsulate(trans)
		local bounds = UnityEngine.RectTransformUtility.CalculateRelativeRectTransformBounds(bgRoot, trans)

		minX = minX and math.min(minX, bounds.min.x) or bounds.min.x
		maxX = maxX and math.max(maxX, bounds.max.x) or bounds.max.x
	end

	encapsulate(self._bgTrans)

	for i = 1, self._bgTrans.childCount do
		local child = self._bgTrans:GetChild(i - 1)

		if child then
			encapsulate(child)
		end
	end

	return minX, maxX
end

function HandbookSkinSuitDetailViewBase:_calcBgScrollTravel()
	local minX, maxX = self:_calcBgVisualBounds()

	if not minX or not self._scrollBg then
		return 0
	end

	local viewport = self._scrollBg.viewport

	if not viewport then
		local vp = self:getContentViewport()

		viewport = vp and vp.transform
	end

	if not viewport then
		return 0
	end

	local bgRoot = self._scrollBgContent
	local corners = viewport:GetWorldCorners()
	local vpMaxX

	for i = 0, 3 do
		local localPos = bgRoot:InverseTransformPoint(corners[i])

		vpMaxX = vpMaxX and math.max(vpMaxX, localPos.x) or localPos.x
	end

	self._bgRightOverflow = math.max(0, maxX - vpMaxX)

	return self._bgRightOverflow
end

function HandbookSkinSuitDetailViewBase:getContentViewport()
	if not self._scroll then
		return nil
	end

	return self._scroll.viewport or gohelper.findChild(self._goscroll, "Viewport")
end

function HandbookSkinSuitDetailViewBase:addEvents()
	self:addEventCb(ViewMgr.instance, ViewEvent.OnOpenViewFinish, self.onViewOpenedFinish, self)
	self:addEventCb(HandbookController.instance, HandbookEvent.MarkHandbookSkinSuitRedDot, self.refreshSkinRedDot, self)
end

function HandbookSkinSuitDetailViewBase:removeEvents()
	self:removeEventCb(HandbookController.instance, HandbookEvent.MarkHandbookSkinSuitRedDot, self.refreshSkinRedDot, self)
end

function HandbookSkinSuitDetailViewBase:_editableInitView()
	self.animatorPlayer = ZProj.ProjAnimatorPlayer.Get(self.viewGO)
	self._scrollRectWrap = SLFramework.UGUI.ScrollRectWrap.Get(self._goscroll)

	if self._scrollRectWrap then
		self._scrollRectWrap:AddOnValueChanged(self._onScrollValueChanged, self)
	end
end

function HandbookSkinSuitDetailViewBase:_getPhotoRootGo(photoCount)
	self._skinItemGoList = self:getUserDataTb_()

	for i = 1, photoCount do
		self._skinItemGoList[i] = gohelper.findChild(self.viewGO, "#go_scroll/Viewport/#go_storyStages/handbookskinitem/photo" .. i)
	end
end

function HandbookSkinSuitDetailViewBase:onOpen()
	logNormal(string.format("[Handbook] onOpen time: %.3f, viewName: %s", Time.realtimeSinceStartup, tostring(self.viewContainer.viewName)))

	local viewParam = self.viewParam

	self._skinSuitId = viewParam and viewParam.skinThemeGroupId
	self._isSuitSwitch = viewParam and viewParam.suitSwitch
	self._skinSuitCfg = HandbookConfig.instance:getSkinSuitCfg(self._skinSuitId)
	self._skinSuitGroupId = self._skinSuitCfg.highId

	local skinIdStr = self._skinSuitCfg.skinContain

	self._skinIdList = string.splitToNumber(skinIdStr, "|")

	self:addSwitchSuitBtns()

	if self._isSuitSwitch and self._viewAnimator then
		if self._viewAnimator:HasState(0, UnityEngine.Animator.StringToHash(UIAnimationName.Open)) then
			self._viewAnimator:Play(UIAnimationName.Open, 0, 1)
		elseif self._viewAnimator:HasState(0, UnityEngine.Animator.StringToHash("skinsuitdetailview_open")) then
			self._viewAnimator:Play("skinsuitdetailview_open", 0, 1)
		end
	end

	self:_getPhotoRootGo(#self._skinIdList)
	self:_refreshSkinItems()
	self:checkScrollable()

	self._bgScrollTravel = self:_calcBgScrollTravel()

	if self._bgPanMode then
		self._scroll.horizontalNormalizedPosition = self._scrollStartProgress or 0.5
		self._panReady = false

		if not self._panLateHandle then
			self._panLateHandle = LateUpdateBeat:CreateListener(self._onPanLateUpdate, self)

			LateUpdateBeat:AddListener(self._panLateHandle)
		end
	end

	self:syncScrollBg()
	TaskDispatcher.cancelTask(self._delayedScrollAndCheckVisible, self)
	TaskDispatcher.runDelay(self._delayedScrollAndCheckVisible, self, 0.01)
	self:_refreshDesc()
	self:_refreshBg()
	self:_initScrollBarColor()
	self:_initScrollBarHandleSize()

	if HandbookController.instance:isHandbookSkinSuitNewRedDotShow(self._skinSuitId) then
		HandbookController.instance:markHandbookSkinNewRedDotShow(self._skinSuitId)
	end
end

function HandbookSkinSuitDetailViewBase:refreshUI()
	return
end

function HandbookSkinSuitDetailViewBase:refreshBtnStatus()
	return
end

function HandbookSkinSuitDetailViewBase:initDescTextList()
	self._descTextList = self:getUserDataTb_()

	for i = 1, HandbookSkinSuitDetailViewBase.descTextMaxNum do
		if i == 1 then
			self._descTextList[i] = self._textSkinThemeDescr
		else
			local path = HandbookSkinSuitDetailViewBase.descTextPath .. tostring(i)

			self._descTextList[i] = gohelper.findChildText(self.viewGO, path) or gohelper.findChildTextMesh(self.viewGO, path)
		end
	end
end

function HandbookSkinSuitDetailViewBase:_refreshDesc()
	for i = 1, #self._descTextList do
		local txt = self._descTextList[i]

		if txt then
			txt.text = ""
		end
	end

	local writeIndex = 1
	local des = self._skinSuitCfg.des

	if not string.nilorempty(des) then
		for _, desc in ipairs(string.split(des, "|")) do
			writeIndex = self:_writeSkinSuitDescText(writeIndex, desc)
		end
	end

	local includeSuit = self._skinSuitCfg.includeSuit

	if not string.nilorempty(includeSuit) then
		for _, suitId in ipairs(string.splitToNumber(includeSuit, "#")) do
			local suitCfg = HandbookConfig.instance:getSkinSuitCfg(suitId)
			local txt = self._descTextList[writeIndex]

			if suitCfg and txt and not string.nilorempty(suitCfg.des) then
				txt.text = suitCfg.des
			end

			writeIndex = writeIndex + 1
		end
	end
end

function HandbookSkinSuitDetailViewBase:_writeSkinSuitDescText(index, des)
	local txt = self._descTextList[index]

	if txt then
		txt.text = des

		return index + 1
	end

	local lastTxt = self:_getLastDescText()

	if lastTxt then
		lastTxt.text = string.nilorempty(lastTxt.text) and des or lastTxt.text .. "\n" .. des
	end

	return index + 1
end

function HandbookSkinSuitDetailViewBase:_getLastDescText()
	for i = #self._descTextList, 1, -1 do
		if self._descTextList[i] then
			return self._descTextList[i]
		end
	end
end

function HandbookSkinSuitDetailViewBase:_refreshBg()
	return
end

function HandbookSkinSuitDetailViewBase:_refreshSkinItems()
	self._skinItemList = {}

	for i = 1, #self._skinIdList do
		local skinItemGo = self._skinItemGoList[i]

		if skinItemGo then
			local skinItem = MonoHelper.addNoUpdateLuaComOnceToGo(skinItemGo, HandbookSkinItem, self)

			skinItem:setData(self._skinSuitId)
			skinItem:refreshItem(self._skinIdList[i])
			table.insert(self._skinItemList, skinItem)
		end
	end
end

function HandbookSkinSuitDetailViewBase:_scrollToFirstUnlockRedDotSkin()
	if self._bgPanMode then
		return
	end

	if not self._scroll or not self._scroll.horizontal then
		return
	end

	if not self._skinItemList then
		return
	end

	local targetSkinItem

	for i = 1, #self._skinItemList do
		local skinItem = self._skinItemList[i]

		if skinItem and skinItem._skinId and HandbookController.instance:isHandbookSkinUnlockRedDotShow(skinItem._skinId) then
			targetSkinItem = skinItem

			break
		end
	end

	if not targetSkinItem then
		return
	end

	local content = self._scroll.content

	if not content then
		return
	end

	local viewport = self._scroll.viewport

	viewport = viewport or gohelper.findChild(self._goscroll, "Viewport").transform

	if not viewport then
		return
	end

	local contentWidth = recthelper.getWidth(content)
	local viewportWidth = recthelper.getWidth(viewport)
	local maxScroll = math.max(0, contentWidth - viewportWidth)

	if maxScroll <= 0 then
		return
	end

	local itemTrans = targetSkinItem.viewGO.transform
	local itemLocalPos = content:InverseTransformPoint(itemTrans.position)
	local itemLocalX = itemLocalPos.x
	local contentRect = content.rect
	local contentPivot = content.pivot
	local itemWidth = recthelper.getWidth(itemTrans)
	local itemPivot = itemTrans.pivot
	local targetLeftRelativeToPivot = itemLocalX - itemWidth * itemPivot.x
	local targetPosFromLeft = targetLeftRelativeToPivot + contentRect.width * contentPivot.x
	local targetPosFromCenter = targetPosFromLeft + itemWidth / 2 - viewportWidth / 2

	self._scroll.horizontalNormalizedPosition = GameUtil.saturate(targetPosFromCenter / maxScroll)

	self:syncScrollBg()
end

function HandbookSkinSuitDetailViewBase:_delayedScrollAndCheckVisible()
	self:_scrollToFirstUnlockRedDotSkin()
end

function HandbookSkinSuitDetailViewBase:_checkVisibleItemsUnlockVx()
	if not self._skinItemList then
		return
	end

	if not HandbookController.instance:isHandbookSkinSuitNewRedDotShow(self._skinSuitId) then
		return
	end

	for _, skinItem in ipairs(self._skinItemList) do
		if skinItem and skinItem.tryRefreshUnlockVx then
			skinItem:tryRefreshUnlockVx()
		end
	end
end

function HandbookSkinSuitDetailViewBase:_onScrollValueChanged()
	if self._bgPanMode then
		self:_applyPanCompensation()
		self:_clampPanProgressToForeground()
	end

	self:_checkVisibleItemsUnlockVx()
	self:syncScrollBg()
	self:_refreshScrollBarColor()
	self:_forceScrollBarHandleSize()
	self:_clampScrollToVisualBounds()
end

function HandbookSkinSuitDetailViewBase:_clampPanProgressToForeground()
	if not self._bgPanMode or not self._scroll then
		return
	end

	local content = self._scroll.content
	local viewport = self:getContentViewport()

	if not content or not viewport then
		return
	end

	local scrollable = recthelper.getWidth(content) - recthelper.getWidth(viewport)

	if scrollable <= 0 then
		return
	end

	local pmin = math.max(0, 0.5 - (self._panFgMaxOffset or 0) / scrollable)
	local pmax = math.min(1, 0.5 - (self._panFgMinOffset or 0) / scrollable)

	if pmax <= pmin then
		return
	end

	local progress = self._scroll.horizontalNormalizedPosition
	local clamped = math.min(math.max(progress, pmin), pmax)

	if math.abs(clamped - progress) > 0.0001 then
		self._scroll.horizontalNormalizedPosition = clamped
	end
end

local scrollBarColorImagePathList = {
	"#go_scroll/Scrollbar Horizontal",
	"#go_scroll/Scrollbar Horizontal/#go_point1_1",
	"#go_scroll/Scrollbar Horizontal/#go_point1_2",
	"#go_scroll/Scrollbar Horizontal/Sliding Area/Handle/Handle_1"
}

function HandbookSkinSuitDetailViewBase:_initScrollBarColor()
	self._scrollBarColorList = nil
	self._scrollBarColorImages = nil

	local colorStrList = HandbookEnum.ScrollBarColor and HandbookEnum.ScrollBarColor[self._skinSuitId]

	if not colorStrList or #colorStrList < 2 then
		return
	end

	local images = {}

	for _, path in ipairs(scrollBarColorImagePathList) do
		local image = gohelper.findChildImage(self.viewGO, path)

		if image then
			table.insert(images, image)
		end
	end

	if #images == 0 then
		return
	end

	self._scrollBarColorImages = images
	self._scrollBarColorList = {}

	for _, colorStr in ipairs(colorStrList) do
		table.insert(self._scrollBarColorList, GameUtil.parseColor(colorStr))
	end

	self:_refreshScrollBarColor()
end

function HandbookSkinSuitDetailViewBase:_refreshScrollBarColor()
	if not self._scrollBarColorList then
		return
	end

	local colorList = self._scrollBarColorList
	local progress = GameUtil.saturate(self._scroll and self._scroll.horizontalNormalizedPosition or 0)
	local pos = progress * (#colorList - 1)
	local index = math.min(math.floor(pos), #colorList - 2)
	local t = pos - index
	local c1, c2 = colorList[index + 1], colorList[index + 2]
	local color = Color.New(c1.r + (c2.r - c1.r) * t, c1.g + (c2.g - c1.g) * t, c1.b + (c2.b - c1.b) * t, c1.a + (c2.a - c1.a) * t)

	for _, image in ipairs(self._scrollBarColorImages) do
		image.color = color
	end
end

function HandbookSkinSuitDetailViewBase:_initScrollBarHandleSize()
	self._scrollBarHandleWidth = nil
	self._scrollBarHandleRect = gohelper.findChildComponent(self.viewGO, "#go_scroll/Scrollbar Horizontal/Sliding Area/Handle", gohelper.Type_RectTransform)
	self._scrollBarTrackRect = gohelper.findChildComponent(self.viewGO, "#go_scroll/Scrollbar Horizontal/Sliding Area", gohelper.Type_RectTransform)

	if not self._scrollBarHandleRect or not self._scrollBarTrackRect then
		return
	end

	self._scrollBarHandleWidth = HandbookEnum.ScrollBarHandleWidth and HandbookEnum.ScrollBarHandleWidth[self._skinSuitId]

	if not self._scrollBarHandleWidth then
		self._scrollBarHandleWidth = self:_calcHandleWidthFromPoints()
	end

	if not self._scrollBarHandleWidth then
		return
	end

	self._handleSizeLateHandle = LateUpdateBeat:CreateListener(self._onHandleSizeLateUpdate, self)

	LateUpdateBeat:AddListener(self._handleSizeLateHandle)
	self:_forceScrollBarHandleSize()
end

function HandbookSkinSuitDetailViewBase:_calcHandleWidthFromPoints()
	local barGo = gohelper.findChild(self.viewGO, "#go_scroll/Scrollbar Horizontal")

	if not barGo then
		return nil
	end

	local trackWidth = self._scrollBarTrackRect.rect.width

	if trackWidth <= 0 then
		return nil
	end

	local minX, maxX
	local barTrans = barGo.transform

	for i = 1, barTrans.childCount do
		local child = barTrans:GetChild(i - 1)

		if child and string.find(child.name, "^#go_point") then
			local bounds = UnityEngine.RectTransformUtility.CalculateRelativeRectTransformBounds(self._scrollBarTrackRect, child)
			local centerX = (bounds.min.x + bounds.max.x) / 2

			minX = minX and math.min(minX, centerX) or centerX
			maxX = maxX and math.max(maxX, centerX) or centerX
		end
	end

	if not minX or not maxX or minX == maxX then
		return nil
	end

	local width = trackWidth - (maxX - minX)

	if width <= 0 or trackWidth <= width then
		return nil
	end

	return width
end

function HandbookSkinSuitDetailViewBase:_onHandleSizeLateUpdate()
	self:_forceScrollBarHandleSize()
end

function HandbookSkinSuitDetailViewBase:_forceScrollBarHandleSize()
	if not self._scrollBarHandleRect or not self._scrollBarHandleWidth then
		return
	end

	local trackWidth = self._scrollBarTrackRect.rect.width

	if trackWidth <= 0 then
		return
	end

	local sizeRatio = self._scrollBarHandleWidth / trackWidth
	local value = GameUtil.saturate(self._scroll and self._scroll.horizontalNormalizedPosition or 0)
	local movement = value * (1 - sizeRatio)

	self._scrollBarHandleRect.anchorMin = Vector2.New(movement, 0)
	self._scrollBarHandleRect.anchorMax = Vector2.New(movement + sizeRatio, 1)
end

function HandbookSkinSuitDetailViewBase:addSwitchSuitBtns()
	local btnAsset = self.viewContainer:getSetting().otherRes[1]

	self.goBtns = self.viewContainer:getResInst(btnAsset, self.viewGO)
	self._btnLeftSuit = gohelper.findChildButton(self.goBtns, "#btn_Left")
	self._btnRightSuit = gohelper.findChildButton(self.goBtns, "#btn_Right")
	self._goRedDotLeft = gohelper.findChild(self.goBtns, "#btn_Left/#go_reddot")
	self._goRedDotRight = gohelper.findChild(self.goBtns, "#btn_Right/#go_reddot")
	self._handbookSkinRedDotLeft = RedDotController.instance:addNotEventRedDot(self._goRedDotLeft)

	self._handbookSkinRedDotLeft:setShowType(RedDotEnum.Style.Green)
	self._handbookSkinRedDotLeft:setCheckShowRedDotFunc(self.refreshRedDot, self)
	self._handbookSkinRedDotLeft:refreshRedDot()

	self._handbookSkinRedDotRight = RedDotController.instance:addNotEventRedDot(self._goRedDotRight)

	self._handbookSkinRedDotRight:setShowType(RedDotEnum.Style.Green)
	self._handbookSkinRedDotRight:setCheckShowRedDotFunc(self.refreshRedDot, self)
	self._handbookSkinRedDotRight:refreshRedDot()

	local suitCfgList = HandbookConfig.instance:getSkinSuitCfgListInGroup(self._skinSuitGroupId, true)

	self._suitCount = #suitCfgList

	table.sort(suitCfgList, HandbookSkinSuitDetailViewBase._suitCfgSort)

	self.suitCfgList = suitCfgList

	for idx, suitCfg in ipairs(suitCfgList) do
		if suitCfg.id == self._skinSuitId then
			self._preSuitIdx = idx - 1
			self._curSuitIdx = idx
			self._nextSuitIdx = idx + 1

			break
		end
	end

	local hasPreSuit = self._preSuitIdx and self._preSuitIdx >= 1
	local hasNextSuit = self._nextSuitIdx and self._nextSuitIdx <= self._suitCount

	if hasPreSuit then
		self._btnLeftSuit:AddClickListener(self._onClickLeftSuit, self)
	else
		gohelper.setActive(self._btnLeftSuit.gameObject, false)

		self._btnLeftSuit = nil
	end

	if hasNextSuit then
		self._btnRightSuit:AddClickListener(self._onClickRightSuit, self)
	else
		gohelper.setActive(self._btnRightSuit.gameObject, false)

		self._btnRightSuit = nil
	end

	self:refreshSkinRedDot()
end

function HandbookSkinSuitDetailViewBase:refreshRedDot()
	return true
end

function HandbookSkinSuitDetailViewBase:_findNextRedDotSuitId(direction)
	local idx = self._curSuitIdx + direction

	while idx >= 1 and idx <= self._suitCount do
		local suitCfg = self.suitCfgList[idx]

		if HandbookController.instance:isHandbookSkinSuitNewRedDotShow(suitCfg.id) then
			return suitCfg.id
		end

		idx = idx + direction
	end

	return nil
end

function HandbookSkinSuitDetailViewBase:_onClickLeftSuit()
	local suitId = self._preRedDotSuitId or self.suitCfgList[self._preSuitIdx] and self.suitCfgList[self._preSuitIdx].id

	if suitId then
		self:OpenOtherSuitView(suitId)
	end
end

function HandbookSkinSuitDetailViewBase:_onClickRightSuit()
	local suitId = self._nextRedDotSuitId or self.suitCfgList[self._nextSuitIdx] and self.suitCfgList[self._nextSuitIdx].id

	if suitId then
		self:OpenOtherSuitView(suitId)
	end
end

function HandbookSkinSuitDetailViewBase:refreshSkinRedDot()
	local hasPreSuit = self._preSuitIdx and self._preSuitIdx >= 1
	local hasNextSuit = self._nextSuitIdx and self._nextSuitIdx <= self._suitCount

	if hasPreSuit then
		self._preRedDotSuitId = self:_findNextRedDotSuitId(-1)

		gohelper.setActive(self._goRedDotLeft, self._preRedDotSuitId ~= nil)
	end

	if hasNextSuit then
		self._nextRedDotSuitId = self:_findNextRedDotSuitId(1)

		gohelper.setActive(self._goRedDotRight, self._nextRedDotSuitId ~= nil)
	end
end

function HandbookSkinSuitDetailViewBase:OpenOtherSuitView(suitId)
	local viewName = HandbookSkinScene.SkinSuitId2SuitView[suitId]

	if viewName then
		local viewParam = {
			suitSwitch = true,
			skinThemeGroupId = suitId
		}

		self._openOtherSuitView = viewName

		ViewMgr.instance:openView(viewName, viewParam, true)
	end
end

function HandbookSkinSuitDetailViewBase:onViewOpenedFinish(viewName)
	logNormal(string.format("[Handbook] onViewOpenedFinish time: %.3f, viewName: %s, self.viewName: %s, skinSuitId: %s", Time.realtimeSinceStartup, tostring(viewName), tostring(self.viewContainer.viewName), tostring(self._skinSuitId)))

	if self._openOtherSuitView == viewName then
		self:closeThis()
	end

	if viewName == self.viewContainer.viewName then
		logNormal(string.format("[Handbook] onViewOpenedFinish -> _checkVisibleItemsUnlockVx time: %.3f, skinSuitId: %s", Time.realtimeSinceStartup, tostring(self._skinSuitId)))
		self:_checkVisibleItemsUnlockVx()
	end
end

function HandbookSkinSuitDetailViewBase._suitCfgSort(cfg1, cfg2)
	if cfg1.show == 1 and cfg2.show == 0 then
		return true
	elseif cfg1.show == 0 and cfg2.show == 1 then
		return false
	else
		return cfg1.id > cfg2.id
	end
end

function HandbookSkinSuitDetailViewBase:onClose()
	TaskDispatcher.cancelTask(self._delayedScrollAndCheckVisible, self)

	self._panReady = false

	if self._panLateHandle then
		LateUpdateBeat:RemoveListener(self._panLateHandle)

		self._panLateHandle = nil
	end

	self:_restorePanChildren()

	if self._handleSizeLateHandle then
		LateUpdateBeat:RemoveListener(self._handleSizeLateHandle)

		self._handleSizeLateHandle = nil
	end

	self._scrollBarHandleRect = nil
	self._scrollBarTrackRect = nil
	self._scrollBarHandleWidth = nil

	if self._scrollRectWrap then
		self._scrollRectWrap:RemoveOnValueChanged()

		self._scrollRectWrap = nil
	end

	if self._btnRightSuit then
		self._btnRightSuit:RemoveClickListener()

		self._btnRightSuit = nil
	end

	if self._btnLeftSuit then
		self._btnLeftSuit:RemoveClickListener()

		self._btnLeftSuit = nil
	end
end

function HandbookSkinSuitDetailViewBase:onDestroyView()
	return
end

return HandbookSkinSuitDetailViewBase
