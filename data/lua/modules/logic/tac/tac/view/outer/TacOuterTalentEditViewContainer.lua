-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterTalentEditViewContainer.lua

module("modules.logic.tac.tac.view.outer.TacOuterTalentEditViewContainer", package.seeall)

local TacOuterTalentEditViewContainer = class("TacOuterTalentEditViewContainer", BaseViewContainer)

function TacOuterTalentEditViewContainer:buildViews()
	local views = {}

	table.insert(views, TacOuterTalentEditView.New())
	table.insert(views, TabViewGroup.New(1, "#go_topleft"))
	table.insert(views, TabViewGroup.New(2, "root/#go_currency"))

	return views
end

function TacOuterTalentEditViewContainer:buildTabViews(tabContainerId)
	if tabContainerId == 1 then
		self.navigateView = NavigateButtonsView.New({
			true,
			true,
			false
		})

		return {
			self.navigateView
		}
	elseif tabContainerId == 2 then
		local talentCostStr = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.TalentCost)
		local talentCostData = string.splitToNumber(talentCostStr, "#")
		local talentCoin = talentCostData[1]
		local currencyview = CurrencyView.New({
			talentCoin
		})

		currencyview.foreHideBtn = true

		return {
			currencyview
		}
	end
end

function TacOuterTalentEditViewContainer:setSetting(viewName, viewSetting)
	TacOuterTalentEditViewContainer.super.setSetting(self, viewName, viewSetting)

	local actorCoList = TacBattleConfig.instance:getUnitConfigList()

	if viewSetting and #actorCoList > 0 then
		for index, actorConfig in ipairs(actorCoList) do
			local actorAnimatorPath = string.format(TacEnum.ActorAnimatorPath, actorConfig.res)

			viewSetting.otherRes[actorConfig.res] = actorAnimatorPath
		end
	end
end

return TacOuterTalentEditViewContainer
