-- chunkname: @modules/logic/tac/pve/view/topbar/TacPveTopComp.lua

module("modules.logic.tac.pve.view.topbar.TacPveTopComp", package.seeall)

local TacPveTopComp = class("TacPveTopComp", LuaCompBase)

function TacPveTopComp:ctor(param)
	self._viewContainer = param.viewContainer
end

function TacPveTopComp:init(viewGO)
	self._txtRound = gohelper.findChildTextMesh(viewGO, "#go_Round/#txt_Round")
	self._txtChess = gohelper.findChildText(self._viewContainer.viewGO, "#go_Chess/#txt_Chess")
	self._goRoundIcon = gohelper.findChild(self._txtChess.gameObject, "#image_round")
	self._goChessIcon = gohelper.findChild(self._txtChess.gameObject, "icon")
	self._goRoundMove = gohelper.findChild(self._viewContainer.viewGO, "icon_1")
	self._chessAnimator = gohelper.findChildAnim(self._viewContainer.viewGO, "#go_Chess")
	self._currencyComp = GameFacade.createLuaCompByGo(gohelper.findChild(viewGO, "tacpvecurrency"), TacPveCurrencyComp, self._viewContainer.viewGO, self._viewContainer)
end

function TacPveTopComp:onOpen()
	self._world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)

	self:addEventCb(self._world, TacPveEvent.OnShowRoute_TacPve, self._showRoute, self)
	self:addEventCb(self._world, TacPveEvent.OnShowMain_TacPve, self._refresh, self)
	self:addEventCb(self._world, TacPveEvent.OnChessLimitChange_TacPve, self._onChessLimitChange, self)
	self:addEventCb(self._world, TacPveEvent.OnBonusCapacityChange_TacPve, self._refreshChess, self)
	self:addEventCb(self._world, TacPveEvent.OnFormationChange_TacPve, self._refreshChess, self)
	self:_showRoute()
	self._currencyComp:onOpen()
end

function TacPveTopComp:onClose()
	self:hideRoundAnimation()
	self._currencyComp:onClose()
end

function TacPveTopComp:beginRoundAnimation()
	self._isRoute = false

	gohelper.setActive(self._goRoundIcon, false)
	gohelper.setActive(self._goChessIcon, false)
	gohelper.setActive(self._goRoundMove, true)
	self:_refresh()
	TaskDispatcher.runDelay(self.showFormation, self, 0.26666666666666666)
	TaskDispatcher.runDelay(self.hideRoundAnimation, self, 0.6333333333333333)
end

function TacPveTopComp:hideRoundAnimation()
	TaskDispatcher.cancelTask(self.showFormation, self)
	TaskDispatcher.cancelTask(self.hideRoundAnimation, self)
	gohelper.setActive(self._goRoundMove, false)
end

function TacPveTopComp:_showRoute()
	self._isRoute = true

	gohelper.setActive(self._goRoundIcon, true)
	gohelper.setActive(self._goChessIcon, false)
	self:_refresh()
end

function TacPveTopComp:showFormation()
	self._isRoute = false

	gohelper.setActive(self._goRoundIcon, false)
	gohelper.setActive(self._goChessIcon, true)
	self:_refresh()
end

function TacPveTopComp:_refresh()
	self._txtRound.text = string.format("%d/%d", self._world.pveProcess.currentRound, self._world.pveProcess.totalRound)

	self:_refreshChess()
end

function TacPveTopComp:_refreshChess()
	if self._isRoute then
		self._txtChess.text = string.format("%d/%d", self._world.pveProcess.currentRound, self._world.pveProcess.totalRound)
	else
		self._txtChess.text = string.format("%d/%d", #self._world.formation.deployedChess, self._world.chessCapacity:getCapacity())
	end
end

function TacPveTopComp:_onChessLimitChange()
	self:_refreshChess()
	AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_yuzhou_level_lift)
	self:playChessAnimation("leveup")
end

function TacPveTopComp:playChessAnimation(animName)
	self._chessAnimator:Play(animName, 0, 0)
end

return TacPveTopComp
