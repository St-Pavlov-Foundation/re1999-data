-- chunkname: @modules/logic/tac/pve/view/tech/TacPveTechSelectViewContainer.lua

module("modules.logic.tac.pve.view.tech.TacPveTechSelectViewContainer", package.seeall)

local TacPveTechSelectViewContainer = class("TacPveTechSelectViewContainer", BaseViewContainer)

function TacPveTechSelectViewContainer:buildViews()
	return {
		TacPveTechSelectView.New()
	}
end

return TacPveTechSelectViewContainer
