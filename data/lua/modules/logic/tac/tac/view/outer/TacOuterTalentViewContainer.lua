-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterTalentViewContainer.lua

module("modules.logic.tac.tac.view.outer.TacOuterTalentViewContainer", package.seeall)

local TacOuterTalentViewContainer = class("TacOuterTalentViewContainer", BaseViewContainer)

function TacOuterTalentViewContainer:buildViews()
	local views = {}

	table.insert(views, TacOuterTalentView.New())
	table.insert(views, TabViewGroup.New(1, "root/#go_topleft"))

	return views
end

function TacOuterTalentViewContainer:buildTabViews(tabContainerId)
	if tabContainerId == 1 then
		self.navigateView = NavigateButtonsView.New({
			true,
			true,
			false
		})

		return {
			self.navigateView
		}
	end
end

function TacOuterTalentViewContainer:setSetting(viewName, viewSetting)
	TacOuterTalentViewContainer.super.setSetting(self, viewName, viewSetting)

	local actorCoList = TacBattleConfig.instance:getUnitConfigList()

	if viewSetting and #actorCoList > 0 then
		for index, actorConfig in ipairs(actorCoList) do
			local actorAnimatorPath = string.format(TacEnum.ActorAnimatorPath, actorConfig.res)

			viewSetting.otherRes[actorConfig.res] = actorAnimatorPath
		end
	end
end

return TacOuterTalentViewContainer
