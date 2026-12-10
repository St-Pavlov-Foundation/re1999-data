-- chunkname: @modules/logic/tac/pvp/view/main/TacPvpView.lua

module("modules.logic.tac.pvp.view.main.TacPvpView", package.seeall)

local TacPvpView = class("TacPvpView", BaseView)

function TacPvpView:onInitView()
	self._animator = gohelper.findComponentAnim(self.viewGO)
	self._animator.enabled = false
	self._goButtons = gohelper.findChild(self.viewGO, "Btn")
	self._goNavigate = gohelper.findChild(self.viewGO, "#go_topleft")
	self._btnFight = gohelper.findChildButtonWithAudio(self.viewGO, "Btn/#btn_fight")
	self._goFormation = gohelper.findChild(self.viewGO, "formation")
	self._dragComp = GameFacade.createLuaCompByGo(gohelper.findChild(self.viewGO, "drag"), TacFormationDragComp, nil, self.viewContainer)
	self._formationComp = GameFacade.createLuaCompByGo(self._goFormation, TacFormationComp, {
		dragComp = self._dragComp
	}, self.viewContainer)
end

function TacPvpView:addEvents()
	self:addClickCb(self._btnFight, self._onClickFight, self)
end

function TacPvpView:onOpen()
	self._world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPvp)

	self._dragComp:onOpen(self._world, self._world.formation)
	self._formationComp:onOpen(self._world, self._world.formation)
	self:addEventCb(self._world.battleWorld, TacBattleEvent.OnBattlePrepare_TacBattle, self._refreshBattleState, self)

	self._contentVisible = false

	self:_refreshBattleState()
end

function TacPvpView:onOpenFinish()
	self:_refreshBattleState()
end

function TacPvpView:onClose()
	SLFramework.AnimatorPlayer.Get(self.viewGO):Stop()
	self:removeEventCb(self._world.battleWorld, TacBattleEvent.OnBattlePrepare_TacBattle, self._refreshBattleState, self)
	self._formationComp:onClose()
	self._dragComp:onClose()

	self._world = nil
end

function TacPvpView:_refreshBattleState()
	local process = self._world.pvpProcess
	local isPreparing = process.isPreparing

	self._formationComp:setDragEnabled(process:canStartBattle())
	gohelper.setActive(self._goNavigate, self._contentVisible)
	gohelper.setActive(self._goFormation, self._contentVisible and isPreparing)
	gohelper.setActive(self._goButtons, self._contentVisible and isPreparing)
	gohelper.setActive(self._btnFight.gameObject, self._contentVisible and isPreparing)
end

function TacPvpView:showDuel()
	self._contentVisible = true

	self:_refreshBattleState()
end

function TacPvpView:createFormationOpenFlow()
	local sequence = QBPNode_Sequence.New()

	sequence:addNode(QBPNode_Action.New(self, self.showDuel))
	sequence:addNode(QBPNode_Animator.New(self.viewGO, "tacpvpview_open"))

	return sequence
end

function TacPvpView:_onClickFight()
	local process = self._world.pvpProcess

	if process:canStartBattle() then
		process:startBattle()
		self:_refreshBattleState()
		TacController.instance:playBgm(3)
	end
end

function TacPvpView:onClickClose()
	TacController.instance:exitGame()
	TacStatHelper.instance:sendPvpSettlement(TacEnum.FightSettleState.Quit)
end

return TacPvpView
