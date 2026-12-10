-- chunkname: @modules/logic/tac/battle/view/TacBattleResultViewContainer.lua

module("modules.logic.tac.battle.view.TacBattleResultViewContainer", package.seeall)

local TacBattleResultViewContainer = class("TacBattleResultViewContainer", BaseViewContainer)

function TacBattleResultViewContainer:buildViews()
	local views = {
		TacBattleResultView.New()
	}

	return views
end

function TacBattleResultViewContainer:setSetting(viewName, viewSetting)
	TacBattleResultViewContainer.super.setSetting(self, viewName, viewSetting)

	viewSetting.otherRes = {}

	for _, actorConfig in ipairs(TacBattleConfig.instance:getUnitConfigList()) do
		viewSetting.otherRes[actorConfig.res] = string.format(TacEnum.ActorAnimatorPath, actorConfig.res)
	end
end

return TacBattleResultViewContainer
