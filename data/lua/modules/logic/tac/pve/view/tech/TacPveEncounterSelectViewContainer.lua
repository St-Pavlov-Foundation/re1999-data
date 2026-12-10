-- chunkname: @modules/logic/tac/pve/view/tech/TacPveEncounterSelectViewContainer.lua

module("modules.logic.tac.pve.view.tech.TacPveEncounterSelectViewContainer", package.seeall)

local TacPveEncounterSelectViewContainer = class("TacPveEncounterSelectViewContainer", BaseViewContainer)

function TacPveEncounterSelectViewContainer:buildViews()
	return {
		TacPveEncounterSelectView.New()
	}
end

return TacPveEncounterSelectViewContainer
