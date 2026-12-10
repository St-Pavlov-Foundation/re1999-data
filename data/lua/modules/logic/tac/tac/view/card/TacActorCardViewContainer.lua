-- chunkname: @modules/logic/tac/tac/view/card/TacActorCardViewContainer.lua

module("modules.logic.tac.tac.view.card.TacActorCardViewContainer", package.seeall)

local TacActorCardViewContainer = class("TacActorCardViewContainer", BaseViewContainer)

function TacActorCardViewContainer:buildViews()
	return {
		TacActorCardView.New()
	}
end

return TacActorCardViewContainer
