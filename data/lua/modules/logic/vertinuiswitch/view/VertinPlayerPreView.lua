-- chunkname: @modules/logic/vertinuiswitch/view/VertinPlayerPreView.lua

module("modules.logic.vertinuiswitch.view.VertinPlayerPreView", package.seeall)

local VertinPlayerPreView = class("VertinPlayerPreView", PlayerView)

VertinPlayerPreView.ResIndex = 5

function VertinPlayerPreView:_getPreviewParent()
	local parentGo = gohelper.findChild(self.viewGO, "root/#go_middle/#go_player")

	if not gohelper.isNil(parentGo) then
		self._isPopupChain = false

		return parentGo
	end

	parentGo = gohelper.findChild(self.viewGO, "root")

	if gohelper.isNil(parentGo) then
		parentGo = gohelper.create2d(self.viewGO, "root")

		local width = recthelper.getWidth(self.viewGO.transform)
		local height = recthelper.getHeight(self.viewGO.transform)

		recthelper.setAnchor(parentGo.transform, 0.5, 0.5)
		recthelper.setSize(parentGo.transform, width, height)

		local goBg2 = gohelper.findChild(self.viewGO, "#go_bg2")

		if not gohelper.isNil(goBg2) then
			parentGo.transform:SetSiblingIndex(goBg2.transform:GetSiblingIndex() + 1)
		end
	end

	self._isPopupChain = true

	self:_applyGetViewTransform(parentGo)

	return parentGo
end

function VertinPlayerPreView:_applyGetViewTransform(go)
	local transform = go.transform

	if not self._previewOriginPos then
		local pos = transform.anchoredPosition

		self._previewOriginPos = {
			x = pos.x,
			y = pos.y
		}
	end

	local scale = VertinUISwitchEnum.PlayerViewScale.GetView
	local offset = VertinUISwitchEnum.PlayerViewOffset.GetView

	transformhelper.setLocalScale(transform, scale, scale, 1)

	transform.anchoredPosition = Vector2(self._previewOriginPos.x + offset[1], self._previewOriginPos.y + offset[2])
end

function VertinPlayerPreView:_compensateBgScale(parentGo)
	local scale = parentGo.transform.localScale.x

	if not scale or scale <= 0 or math.abs(scale - 1) < 0.001 then
		return
	end

	local goBg = gohelper.findChild(self.viewGO, "#go_bgroot/#go_bg")

	if not gohelper.isNil(goBg) then
		transformhelper.setLocalScale(goBg.transform, 1 / scale, 1 / scale, 1)
	end
end

function VertinPlayerPreView:_onScreenResize()
	if gohelper.isNil(self._previewParent) then
		return
	end

	if self._isPopupChain then
		self:_resizePopupRoot(self._previewParent)
		self:_compensateBgScale(self._previewParent)
	else
		self:_applyBgCoverFullScreen()
	end
end

function VertinPlayerPreView:_resizePopupRoot(rootGo)
	local parentTf = rootGo.transform.parent

	if parentTf == nil then
		return
	end

	recthelper.setSize(rootGo.transform, recthelper.getWidth(parentTf), recthelper.getHeight(parentTf))
end

function VertinPlayerPreView:_onBgPrefabLoaded(instGO, bgComp)
	self:_applyBgCoverFullScreen(instGO)
end

function VertinPlayerPreView:_applyBgCoverFullScreen(instGO)
	if self._isPopupChain or gohelper.isNil(self._previewParent) then
		return
	end

	if gohelper.isNil(instGO) then
		instGO = gohelper.findChild(self.viewGO, "#go_bgroot/#go_bg")

		if gohelper.isNil(instGO) then
			return
		end
	end

	local goBottomLine = self:_findChildByName(instGO, "bottomLineBg")

	if not gohelper.isNil(goBottomLine) then
		gohelper.setActive(goBottomLine, false)
	end

	local goBgImg = self:_findChildByName(instGO, "#simage_bg")

	if gohelper.isNil(goBgImg) then
		goBgImg = self:_findChildByName(instGO, "#simage_bgimg")
	end

	if gohelper.isNil(goBgImg) then
		return
	end

	local parentW = recthelper.getWidth(self._previewParent.transform)
	local parentH = recthelper.getHeight(self._previewParent.transform)
	local uiRootGo = ViewMgr.instance:getUIRoot()

	if not gohelper.isNil(uiRootGo) then
		parentW = math.max(parentW, recthelper.getWidth(uiRootGo.transform))
		parentH = math.max(parentH, recthelper.getHeight(uiRootGo.transform))
	end

	local w = recthelper.getWidth(goBgImg.transform)
	local h = recthelper.getHeight(goBgImg.transform)
	local parentScale = self._previewParent.transform.localScale.x

	if not w or w <= 0 then
		w = parentW
	end

	if not h or h <= 0 then
		h = parentH
	end

	if w <= 0 or h <= 0 or not parentScale or parentScale <= 0 then
		return
	end

	local coverScale = math.max(parentW / w, parentH / h) / parentScale
	local bgAdapter = goBgImg:GetComponent(typeof(ZProj.UIBgSelfAdapter))

	if bgAdapter then
		bgAdapter.enabled = false
	end

	transformhelper.setLocalScale(goBgImg.transform, coverScale, coverScale, 1)

	local offset = VertinUISwitchEnum.PlayerViewOffset.Preview
	local rt = goBgImg.transform

	if not self._bgImgOriginPos then
		local pos = rt.anchoredPosition

		self._bgImgOriginPos = {
			x = pos.x,
			y = pos.y
		}
	end

	rt.anchoredPosition = Vector2(self._bgImgOriginPos.x - offset[1] / parentScale, self._bgImgOriginPos.y - offset[2] / parentScale)
end

function VertinPlayerPreView:_findChildByName(go, name)
	if gohelper.isNil(go) then
		return nil
	end

	if go.name == name then
		return go
	end

	local tf = go.transform

	for i = 0, tf.childCount - 1 do
		local found = self:_findChildByName(tf:GetChild(i).gameObject, name)

		if not gohelper.isNil(found) then
			return found
		end
	end

	return nil
end

function VertinPlayerPreView:onInitView()
	local parentGo = self:_getPreviewParent()

	self._previewParent = parentGo

	local path = self.viewContainer:getSetting().otherRes[VertinPlayerPreView.ResIndex]

	self._previewGO = self:getResInst(path, parentGo, "playerPreview")
	self.viewGO = self._previewGO

	VertinPlayerPreView.super.onInitView(self)
	self:_hidePreviewEntryButtons()

	if self._isPopupChain then
		self:_compensateBgScale(parentGo)
	end
end

function VertinPlayerPreView:_hidePreviewEntryButtons()
	local goPersonalCard = gohelper.findChild(self.viewGO, "btn_personalcard")

	if not gohelper.isNil(goPersonalCard) then
		gohelper.setActive(goPersonalCard, false)
	end

	if self._btnchange then
		gohelper.setActive(self._btnchange.gameObject, false)
	end
end

function VertinPlayerPreView:onOpen()
	self.viewParam = self.viewParam or {}
	self.viewParam.playerInfo = PlayerModel.instance:getPlayinfo()
	self.viewParam.playerSelf = true

	if self.viewParam.styleId and self._bgComp then
		self._bgComp:setPreviewVertinSkinId(self.viewParam.styleId)
	end

	if self._bgComp then
		self._bgComp:setBgLoadedCallback(self._onBgPrefabLoaded, self)
	end

	VertinPlayerPreView.super.onOpen(self)
	self:_hidePreviewEntryButtons()
	self:_ensureAchievementView()

	if self._isUIHidden then
		self._isUIHidden = false

		self:_playUIVisibleAnim(true)
	end
end

function VertinPlayerPreView:_ensureAchievementView()
	if not self._achievementView then
		self._achievementView = PlayerViewAchievement.New()
		self._achievementView.viewParam = self.viewParam

		self:addChildView(self._achievementView)
	end

	local achievementView = self._achievementView

	if not achievementView._has_onInitView then
		achievementView:onInitViewInternal()
	end

	if not achievementView._has_addEvents then
		achievementView:addEventsInternal()
	end

	if not achievementView._has_onOpen then
		achievementView:onOpenInternal()
	end
end

function VertinPlayerPreView:_closeAchievementView()
	local achievementView = self._achievementView

	if not achievementView then
		return
	end

	if achievementView._has_onOpen then
		achievementView:onCloseInternal()
	end

	if achievementView._has_addEvents then
		achievementView:removeEventsInternal()
	end
end

function VertinPlayerPreView:updateBg()
	VertinPlayerPreView.super.updateBg(self)
	self:_applyBgCoverFullScreen()
end

function VertinPlayerPreView:addEvents()
	VertinPlayerPreView.super.addEvents(self)
	self:addEventCb(VertinUISwitchController.instance, VertinUISwitchEvent.SelectVertinStyle, self._onSelectVertinStyle, self)
	self:addEventCb(GameGlobalMgr.instance, GameStateEvent.OnScreenResize, self._onScreenResize, self)

	if self._isPopupChain then
		self:addEventCb(VertinUISwitchController.instance, VertinUISwitchEvent.PreviewSceneSwitchUIVisible, self._onPreviewUIVisible, self)
	else
		self:addEventCb(MainSceneSwitchController.instance, MainSceneSwitchEvent.SceneSwitchUIVisible, self._onPreviewUIVisible, self)
	end
end

function VertinPlayerPreView:removeEvents()
	VertinPlayerPreView.super.removeEvents(self)
	self:removeEventCb(VertinUISwitchController.instance, VertinUISwitchEvent.SelectVertinStyle, self._onSelectVertinStyle, self)
	self:removeEventCb(GameGlobalMgr.instance, GameStateEvent.OnScreenResize, self._onScreenResize, self)

	if self._isPopupChain then
		self:removeEventCb(VertinUISwitchController.instance, VertinUISwitchEvent.PreviewSceneSwitchUIVisible, self._onPreviewUIVisible, self)
	else
		self:removeEventCb(MainSceneSwitchController.instance, MainSceneSwitchEvent.SceneSwitchUIVisible, self._onPreviewUIVisible, self)
	end

	self:_closeAchievementView()
end

function VertinPlayerPreView:_onSelectVertinStyle(styleId)
	if self._bgComp then
		self._bgComp:setPreviewVertinSkinId(styleId)
		self:updateBg()
	end
end

function VertinPlayerPreView:_onPreviewUIVisible(visible)
	self._isUIHidden = not visible

	self:_playUIVisibleAnim(visible)
end

function VertinPlayerPreView:_playUIVisibleAnim(visible)
	if not self._viewAnim then
		return
	end

	self._viewAnim:Play(visible and UIAnimationName.Back or UIAnimationName.Hide, 0, 0)
end

function VertinPlayerPreView:onClose()
	if self._bgComp then
		self._bgComp:setPreviewVertinSkinId(nil)
		self._bgComp:setBgLoadedCallback(nil)
	end

	self:_closeAchievementView()
end

function VertinPlayerPreView:onDestroyView()
	VertinPlayerPreView.super.onDestroyView(self)

	local achievementView = self._achievementView

	if not achievementView then
		return
	end

	self._achievementView = nil

	if achievementView._has_onInitView then
		achievementView:onDestroyViewInternal()
	else
		achievementView:tryCallMethodName("__onDispose")
	end
end

return VertinPlayerPreView
