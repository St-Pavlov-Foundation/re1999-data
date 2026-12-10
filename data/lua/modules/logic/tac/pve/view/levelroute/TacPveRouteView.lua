-- chunkname: @modules/logic/tac/pve/view/levelroute/TacPveRouteView.lua

module("modules.logic.tac.pve.view.levelroute.TacPveRouteView", package.seeall)

local TacPveRouteView = class("TacPveRouteView", BaseView)

function TacPveRouteView:onInitView()
	self._animator = gohelper.findComponentAnim(self.viewGO)
	self._animatorPlayer = SLFramework.AnimatorPlayer.Get(self.viewGO)
	self._animPrefix = nil
	self._routeComp = GameFacade.createLuaCompByGo(self.viewGO, TacRouteComp, {
		viewContainer = self.viewContainer
	}, self.viewContainer)
end

function TacPveRouteView:onOpen()
	self._animPrefix = self.viewParam == SceneType.TacPve and "ui" or "sence"
	self._isLoadingFinish = false
	self._progressFinishCallback = nil
	self._progressFinishCallbackObj = nil

	local pveHandler = GameSceneMgr.instance:getScene(SceneType.TacPve).pveHandler
	local difficultyId = pveHandler.difficultyId

	self._routeComp:setRoute(difficultyId)

	local world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)

	if world then
		self._routeComp:setRound(world.pveProcess.currentRound, world.pveProcess.totalRound, pveHandler.nodeResults)
	else
		self._routeComp:setRound(pveHandler.curLevel, #TacPveConfig.instance:getRouteNodes(difficultyId), pveHandler.nodeResults)
	end
end

function TacPveRouteView:onOpenFinish()
	if self._isLoadingFinish then
		self._routeComp:playProgress(self._progressFinishCallback, self._progressFinishCallbackObj)
	end
end

function TacPveRouteView:onClose()
	TaskDispatcher.cancelTask(self._onOpenAnimationFinish, self)
	self._animatorPlayer:Stop()
	self._routeComp:stopAnimation()

	self._progressFinishCallback = nil
	self._progressFinishCallbackObj = nil
end

function TacPveRouteView:playOpenAnimation()
	self._animator.enabled = true

	self._animator:Play(self._animPrefix .. "_open", 0, 0)
	self._animator:Update(0)

	local duration = self._animator:GetCurrentAnimatorStateInfo(0).length

	if self.viewParam == SceneType.TacPve then
		duration = math.max(duration, self._routeComp:playOpenAnimation())

		AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_xianjing_expedition_start)
	else
		self._routeComp:showDefaultState()
	end

	TaskDispatcher.runDelay(self._onOpenAnimationFinish, self, duration)
end

function TacPveRouteView:_onOpenAnimationFinish()
	self.viewContainer:onPlayOpenTransitionFinish()
end

function TacPveRouteView:finishLoading(onProgressFinish, callbackObj)
	self._isLoadingFinish = true
	self._progressFinishCallback = onProgressFinish or self._playCloseAnimation
	self._progressFinishCallbackObj = callbackObj or self

	local world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)

	self._routeComp:setRound(world.pveProcess.currentRound, world.pveProcess.totalRound, world.pveHandler.nodeResults)

	if self.viewContainer:isOpenFinish() then
		self._routeComp:playProgress(self._progressFinishCallback, self._progressFinishCallbackObj)
	end
end

function TacPveRouteView:_playCloseAnimation()
	self._animatorPlayer:Play(self._animPrefix .. "_close", self.closeThis, self)

	local world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)

	world:dispatchEvent(TacPveEvent.OnRouteCloseStart_TacPve)
end

return TacPveRouteView
