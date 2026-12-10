-- chunkname: @modules/logic/story/view/bgTrans/StoryBgTransMelt.lua

module("modules.logic.story.view.bgTrans.StoryBgTransMelt", package.seeall)

local StoryBgTransMelt = class("StoryBgTransMelt", StoryBgTransBase)

function StoryBgTransMelt:init(startValue, endValue, time)
	self._startValue = startValue
	self._endValue = endValue
	self._time = time
	self.transPrefabPath = "ui/viewres/story/bg/storybg_melt.prefab"

	table.insert(self._resList, self.transPrefabPath)

	self.startParam = {
		1,
		0.12,
		0.3,
		0
	}
	self.endParam = {
		-1.8,
		0.12,
		0.3,
		0
	}
end

function StoryBgTransMelt:start(callback, callbackObj)
	StoryBgTransMelt.super.start(self)

	self._finishedCallback = callback
	self._finishedCallbackObj = callbackObj

	self:loadRes()
end

function StoryBgTransMelt:onLoadFinished()
	local parentGO = gohelper.findChild(ViewMgr.instance:getUIRoot(), "POPUP_SECOND")
	local transEffAssetItem = self._loader:getAssetItem(self.transPrefabPath)

	self._transEffectGo = gohelper.clone(transEffAssetItem:GetResource(), parentGO)
	self._img = self._transEffectGo:GetComponent(gohelper.Type_Image)
	self._mat = self._img.material

	self:setBg()
	self:onSwitchBg()
	self:fade(self._startValue, self._endValue, self._time)
end

function StoryBgTransMelt:setBg()
	gohelper.setAsFirstSibling(self._filterGo)

	local blitEff = StoryViewMgr.instance:getStoryBlitEff()

	self._mat:SetTexture("_MainTex", blitEff.capturedTexture)
end

function StoryBgTransMelt:_killTween()
	if self._tweenId then
		ZProj.TweenHelper.KillById(self._tweenId)

		self._tweenId = nil
	end
end

function StoryBgTransMelt:fade(startVal, endVal, transTime)
	self:_killTween()

	self._endVal = endVal

	if transTime and transTime > 0.1 then
		self:_setParamVal(startVal)

		self._tweenId = ZProj.TweenHelper.DOTweenFloat(startVal, endVal, transTime, self._setParamVal, self.onFadeFinish, self)
	else
		self:onFadeFinish()
	end
end

function StoryBgTransMelt:_setParamVal(val)
	if not self._mat then
		return
	end

	local x = Mathf.Lerp(self.startParam[1], self.endParam[1], val)
	local y = Mathf.Lerp(self.startParam[2], self.endParam[2], val)
	local z = Mathf.Lerp(self.startParam[3], self.endParam[3], val)
	local w = Mathf.Lerp(self.startParam[4], self.endParam[4], val)
	local vec = Vector4.New(x, y, z, w)

	self._mat:SetVector("_Control", vec)
end

function StoryBgTransMelt:onFadeFinish()
	self:_setParamVal(self._endVal)
	self:onTransFinished()
end

function StoryBgTransMelt:onTransFinished()
	if self._finishedCallback then
		self._finishedCallback(self._finishedCallbackObj)
	end
end

function StoryBgTransMelt:_clearTrans()
	self:_killTween()

	if self._transEffectGo then
		gohelper.destroy(self._transEffectGo)

		self._transEffectGo = nil
	end

	self._finishedCallback = nil
	self._finishedCallbackObj = nil
end

function StoryBgTransMelt:destroy()
	StoryBgTransMelt.super.destroy(self)
	self:_clearTrans()
end

return StoryBgTransMelt
