-- chunkname: @modules/logic/tac/pvp/view/loading/TacPvpLoadingView.lua

module("modules.logic.tac.pvp.view.loading.TacPvpLoadingView", package.seeall)

local TacPvpLoadingView = class("TacPvpLoadingView", BaseView)
local CloseFadeDuration = 0.16666666666666666

function TacPvpLoadingView:onInitView()
	self._animator = gohelper.findComponentAnim(self.viewGO)
	self._animatorPlayer = SLFramework.AnimatorPlayer.Get(self.viewGO)
	self._animPrefix = nil
	self._entryCallback = nil
	self._entryCallbackObj = nil
	self._sceneCallback = nil
	self._sceneCallbackObj = nil
	self._loadingTweenId = nil
	self._loadingBg = gohelper.findChildComponent(self.viewGO, "BG", gohelper.Type_CanvasGroup)
	self._goProgress = gohelper.findChild(self.viewGO, "progress")
	self._imageFill = gohelper.findChildImage(self._goProgress, "#image_fill")
	self._goProgressGlow = gohelper.findChild(self._goProgress, "#go_progressitem/current/glow")
end

function TacPvpLoadingView:onOpen()
	self._openAnimationFinished = false
	self._matchResultPending = false
	self._progressGlowPlayed = false
	self._animPrefix = self.viewParam == SceneType.TacPvp and "ui" or "sence"
	self._isContinue = self._animPrefix == "ui" and GameSceneMgr.instance:getScene(SceneType.TacPvp).pvpHandler.isContinue
	self._loadingProgressFinished = not self._isContinue
	self._imageFill.fillAmount = 0

	gohelper.setActive(self._goProgressGlow, false)
	gohelper.setActive(self._goProgress, true)
end

function TacPvpLoadingView:onClose()
	TaskDispatcher.cancelTask(self._onOpenAnimationFinish, self)
	TaskDispatcher.cancelTask(self._onLoadingProgressFinish, self)
	TaskDispatcher.cancelTask(self._fadeProgress, self)
	self._animatorPlayer:Stop()

	if self._loadingTweenId then
		ZProj.TweenHelper.KillById(self._loadingTweenId, false)

		self._loadingTweenId = nil
	end

	self._entryCallback = nil
	self._entryCallbackObj = nil
	self._sceneCallback = nil
	self._sceneCallbackObj = nil
end

function TacPvpLoadingView:playOpenAnimation()
	local animName = self._animPrefix == "ui" and "ui_open" or "scence_open"

	if self._isContinue then
		animName = "ui_loop"
	end

	self._animator.enabled = true

	self._animator:Play(animName, 0, 0)
	self._animator:Update(0)

	if self._isContinue then
		self._animator.enabled = false
		self._loadingProgressY = recthelper.getAnchorY(self._goProgress.transform)

		transformhelper.setLocalScale(self._goProgress.transform, 0.9, 0.9, 0.9)

		self._loadingTweenId = ZProj.TweenHelper.DOTweenFloat(0, 0.5, 0.16666666666666666, self._onLoadingFillUpdate, self._onLoadingFillFinish, self, nil, EaseType.OutQuad)

		self:_onOpenAnimationFinish()

		return
	end

	if self._animPrefix == "ui" then
		AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_xianjing_expedition_start)
	end

	local duration = GameUtil.getMotionDuration(self._animator, "tacpvploadingview_" .. animName)

	TaskDispatcher.runDelay(self._onOpenAnimationFinish, self, duration)
end

function TacPvpLoadingView:_onOpenAnimationFinish()
	self._openAnimationFinished = true

	self.viewContainer:onPlayOpenTransitionFinish()

	if self._matchResultPending then
		self:_playMatchProgress()
	end
end

function TacPvpLoadingView:_onLoadingFillUpdate(value)
	self._imageFill.fillAmount = value
end

function TacPvpLoadingView:_onLoadingFillFinish()
	self._loadingTweenId = nil

	local fadeStartTime = self:_getCloseProgressTiming()

	self:_onProgressUpdate(fadeStartTime or 1)

	self._loadingBg.alpha = 1
	self._sceneProgressY = recthelper.getAnchorY(self._goProgress.transform)

	recthelper.setAnchorY(self._goProgress.transform, self._loadingProgressY)
	TaskDispatcher.runDelay(self._onLoadingProgressFinish, self, 1)
end

function TacPvpLoadingView:_onLoadingProgressFinish()
	self._loadingProgressFinished = true

	if self._sceneCallback then
		self:_playSceneTransition()
	end
end

function TacPvpLoadingView:playSceneTransition(callback, callbackObj)
	self._sceneCallback = callback
	self._sceneCallbackObj = callbackObj

	if self._loadingProgressFinished then
		self:_playSceneTransition()
	end
end

function TacPvpLoadingView:_playSceneTransition()
	local callback, callbackObj = self._sceneCallback, self._sceneCallbackObj

	self._sceneCallback = nil
	self._sceneCallbackObj = nil

	local duration = GameUtil.getMotionDuration(self._animator, "tacpvploadingview_to_sence")

	if self._isContinue then
		self._loadingTweenId = ZProj.TweenHelper.DOTweenFloat(0, 1, duration, self._onLoadingSceneUpdate, nil, self, nil, EaseType.Linear)
	else
		self._animatorPlayer:Play("to_sence", nil, nil)
	end

	callback(callbackObj, duration)
end

function TacPvpLoadingView:_onLoadingSceneUpdate(progress)
	local value = progress * progress * (3 - 2 * progress)

	self._loadingBg.alpha = 1 - value

	recthelper.setAnchorY(self._goProgress.transform, self._loadingProgressY + (self._sceneProgressY - self._loadingProgressY) * value)
end

function TacPvpLoadingView:playMatchResult(entryCallback, entryCallbackObj)
	self._entryCallback = entryCallback
	self._entryCallbackObj = entryCallbackObj
	self._matchResultPending = true

	if self._openAnimationFinished then
		self:_playMatchProgress()
	end
end

function TacPvpLoadingView:_playMatchProgress()
	self._matchResultPending = false

	self._animatorPlayer:Stop()

	if self._isContinue then
		self:_fadeProgress()
	else
		local fadeStartTime, duration = self:_getCloseProgressTiming()

		if not fadeStartTime then
			self:_onMatchProgressFinish()

			return
		end

		self:_onProgressUpdate(0)

		self._loadingTweenId = ZProj.TweenHelper.DOTweenFloat(0, fadeStartTime, duration - CloseFadeDuration, self._onProgressUpdate, self._onProgressFinish, self, nil, EaseType.OutQuad)
	end
end

function TacPvpLoadingView:_getCloseProgressTiming()
	local clipName = "tacpvploadingview_" .. self._animPrefix .. "_close"
	local duration = GameUtil.getMotionDuration(self._animator, clipName)

	if duration <= CloseFadeDuration then
		logError(string.format("[TAC PVP] 匹配关闭动画时长异常: clip=%s, duration=%s", clipName, tostring(duration)))

		return nil
	end

	return 1 - CloseFadeDuration / duration, duration
end

function TacPvpLoadingView:_onProgressUpdate(normalizedTime)
	self._animator.enabled = true

	self._animator:Play(self._animPrefix .. "_close", 0, normalizedTime)
	self._animator:Update(0)

	self._animator.enabled = false
	self._imageFill.fillAmount = math.min(self._imageFill.fillAmount, 0.5)

	if not self._progressGlowPlayed and self._goProgressGlow.activeSelf then
		self._progressGlowPlayed = true

		AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_wulu_lucky_bag_gain)
	end
end

function TacPvpLoadingView:_onProgressFinish()
	self._loadingTweenId = nil

	TaskDispatcher.runDelay(self._fadeProgress, self, 0.8333333333333334)
end

function TacPvpLoadingView:_fadeProgress()
	local fadeStartTime = self:_getCloseProgressTiming()

	if not fadeStartTime then
		self:_onMatchProgressFinish()

		return
	end

	self._loadingTweenId = ZProj.TweenHelper.DOTweenFloat(fadeStartTime, 1, CloseFadeDuration, self._onProgressUpdate, self._onMatchProgressFinish, self, nil, EaseType.Linear)
end

function TacPvpLoadingView:_onMatchProgressFinish()
	self._loadingTweenId = nil

	gohelper.setActive(self._goProgress, false)

	local callback, callbackObj = self._entryCallback, self._entryCallbackObj

	self._entryCallback = nil
	self._entryCallbackObj = nil

	if callback then
		callback(callbackObj)
	end
end

return TacPvpLoadingView
