-- chunkname: @modules/logic/tac/battle/view/TacBattleViewContainer.lua

module("modules.logic.tac.battle.view.TacBattleViewContainer", package.seeall)

local TacBattleViewContainer = class("TacBattleViewContainer", BaseViewContainer)

function TacBattleViewContainer:setSetting(viewName, viewSetting)
	local pveWorld = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)
	local pvpWorld = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPvp)

	if not pveWorld and not pvpWorld then
		viewSetting.viewType = ViewType.Full
	else
		viewSetting.viewType = ViewType.Normal
	end

	TacBattleViewContainer.super.setSetting(self, viewName, viewSetting)
end

function TacBattleViewContainer:buildViews()
	self.battleView = TacBattleView.New()

	return {
		self.battleView
	}
end

function TacBattleViewContainer:playOpenTransition()
	self:onPlayOpenTransitionFinish()
end

return TacBattleViewContainer
