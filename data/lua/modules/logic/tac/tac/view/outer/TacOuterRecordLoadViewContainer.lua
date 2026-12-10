-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterRecordLoadViewContainer.lua

module("modules.logic.tac.tac.view.outer.TacOuterRecordLoadViewContainer", package.seeall)

local TacOuterRecordLoadViewContainer = class("TacOuterRecordLoadViewContainer", BaseViewContainer)

function TacOuterRecordLoadViewContainer:buildViews()
	local views = {
		TacOuterRecordLoadView.New(),
		TabViewGroup.New(1, "#go_topleft")
	}

	return views
end

function TacOuterRecordLoadViewContainer:buildTabViews(tabContainerId)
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

function TacOuterRecordLoadViewContainer:setSetting(viewName, viewSetting)
	TacOuterRecordLoadViewContainer.super.setSetting(self, viewName, viewSetting)

	local actorCoList = TacBattleConfig.instance:getUnitConfigList()

	if viewSetting and #actorCoList > 0 then
		for index, actorConfig in ipairs(actorCoList) do
			local actorAnimatorPath = string.format(TacEnum.ActorAnimatorPath, actorConfig.res)

			viewSetting.otherRes[actorConfig.res] = actorAnimatorPath
		end
	end
end

return TacOuterRecordLoadViewContainer
