-- chunkname: @modules/logic/versionactivity4_2/ngqz/view/NgqzGameEnterViewContainer.lua

module("modules.logic.versionactivity4_2.ngqz.view.NgqzGameEnterViewContainer", package.seeall)

local NgqzGameEnterViewContainer = class("NgqzGameEnterViewContainer", BaseViewContainer)

function NgqzGameEnterViewContainer:buildViews()
	return {
		NgqzGameEnterView.New()
	}
end

return NgqzGameEnterViewContainer
