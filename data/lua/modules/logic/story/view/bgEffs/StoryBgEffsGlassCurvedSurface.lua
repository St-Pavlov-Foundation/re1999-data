-- chunkname: @modules/logic/story/view/bgEffs/StoryBgEffsGlassCurvedSurface.lua

module("modules.logic.story.view.bgEffs.StoryBgEffsGlassCurvedSurface", package.seeall)

local StoryBgEffsGlassCurvedSurface = class("StoryBgEffsGlassCurvedSurface", StoryBgEffsBase)

function StoryBgEffsGlassCurvedSurface:init(bgCo)
	StoryBgEffsGlassCurvedSurface.super.init(self, bgCo)

	self._filterPrefabPath = "ui/viewres/story/bg/storybg_crt_v4a2.prefab"

	table.insert(self._resList, self._filterPrefabPath)

	self._effLoaded = false
	self.paramData = {
		_CurveX = {
			0,
			0.13
		},
		_CurveY = {
			0,
			0.05
		}
	}

	GameGlobalMgr.instance:registerCallback(GameStateEvent.OnScreenResize, self._onScreenSizeChange, self)
end

function StoryBgEffsGlassCurvedSurface:_onScreenSizeChange()
	if not self._bgCo then
		return
	end

	self:setBg()
	gohelper.setActive(self._filterGo, false)
	gohelper.setActive(self._filterGo, true)
end

function StoryBgEffsGlassCurvedSurface:onLoadFinished()
	StoryBgEffsGlassCurvedSurface.super.onLoadFinished(self)

	self._effLoaded = true

	local prefAssetItem = self._loader:getAssetItem(self._filterPrefabPath)
	local parentGO = StoryViewMgr.instance:getStoryLeadRoleSpineView()

	self._filterGo = gohelper.clone(prefAssetItem:GetResource(), parentGO)
	self._img = self._filterGo:GetComponent(gohelper.Type_Image)
	self._mat = self._img.material
	self.maskImage = gohelper.findChildImage(self._filterGo, "Image")

	self:playEffect()
end

function StoryBgEffsGlassCurvedSurface:reset(bgCo)
	StoryBgEffsGlassCurvedSurface.super.reset(self, bgCo)
	self:playEffect()
end

function StoryBgEffsGlassCurvedSurface:playEffect()
	if not self._effLoaded then
		return
	end

	if not self._bgCo then
		return
	end

	self:setBg()

	if self._bgCo.effRate == 0 then
		self:fade(0, 1)
	else
		self:fade(1, 0)
	end
end

function StoryBgEffsGlassCurvedSurface:setBg()
	local parentGO = gohelper.findChild(ViewMgr.instance:getUIRoot(), "POPUPBlur")

	gohelper.addChild(parentGO, self._filterGo)
	gohelper.setAsFirstSibling(self._filterGo)

	local blitEffSecond = StoryViewMgr.instance:getStoryBlitEffSecond()

	self._mat:SetTexture("_MainTex", blitEffSecond.capturedTexture)
	self:setFrontBtnCanvas(true)
end

function StoryBgEffsGlassCurvedSurface:fade(startVal, endVal)
	self:_killTween()

	self._endVal = endVal

	local transTime = self._bgCo.effTimes[GameLanguageMgr.instance:getVoiceTypeStoryIndex()]

	if transTime and transTime > 0.1 then
		self:_setParamVal(startVal)

		self._filterTweenId = ZProj.TweenHelper.DOTweenFloat(startVal, endVal, transTime, self._setParamVal, self.onDistortFinish, self)
	else
		self:onDistortFinish()
	end

	local transTime2 = self._bgCo.effDelayTimes[GameLanguageMgr.instance:getVoiceTypeStoryIndex()]

	if transTime2 and transTime2 > 0.1 then
		self:_setColorVal(startVal)

		self._filterTweenId2 = ZProj.TweenHelper.DOTweenFloat(startVal, endVal, transTime2, self._setColorVal, self.onFadeFinish, self)
	else
		self:onFadeFinish()
	end
end

function StoryBgEffsGlassCurvedSurface:onDistortFinish()
	self:_setParamVal(self._endVal)

	if self._endVal == 0 then
		self:callFinished()
	end
end

function StoryBgEffsGlassCurvedSurface:onFadeFinish()
	self:_setColorVal(self._endVal)
end

function StoryBgEffsGlassCurvedSurface:_setColorVal(val)
	if not self._mat then
		return
	end

	if not self._color then
		self._color = Color(1, 1, 1, 1)
	end

	self._color.a = val

	self._mat:SetColor("_MainColor", self._color)
end

function StoryBgEffsGlassCurvedSurface:_setParamVal(val)
	if not self._mat then
		return
	end

	for key, param in pairs(self.paramData) do
		self._mat:SetFloat(key, val * (param[2] - param[1]) + param[1])
	end

	ZProj.UGUIHelper.SetColorAlpha(self.maskImage, val)
end

function StoryBgEffsGlassCurvedSurface:_killTween()
	if self._filterTweenId then
		ZProj.TweenHelper.KillById(self._filterTweenId)

		self._filterTweenId = nil
	end

	if self._filterTweenId2 then
		ZProj.TweenHelper.KillById(self._filterTweenId2)

		self._filterTweenId2 = nil
	end
end

function StoryBgEffsGlassCurvedSurface:setFrontBtnCanvas(isVisible)
	StoryViewMgr.instance:setFrontBtnCrtfilterVisible(isVisible)
end

function StoryBgEffsGlassCurvedSurface:destroy()
	self:setFrontBtnCanvas(false)
	self:_killTween()
	GameGlobalMgr.instance:unregisterCallback(GameStateEvent.OnScreenResize, self._onScreenSizeChange, self)

	if self._filterGo then
		gohelper.destroy(self._filterGo)

		self._filterGo = nil
	end

	StoryBgEffsGlassCurvedSurface.super.destroy(self)
end

return StoryBgEffsGlassCurvedSurface
