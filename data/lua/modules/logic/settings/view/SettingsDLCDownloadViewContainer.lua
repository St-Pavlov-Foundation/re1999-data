-- chunkname: @modules/logic/settings/view/SettingsDLCDownloadViewContainer.lua

module("modules.logic.settings.view.SettingsDLCDownloadViewContainer", package.seeall)

local SettingsDLCDownloadViewContainer = class("SettingsDLCDownloadViewContainer", BaseViewContainer)

function SettingsDLCDownloadViewContainer:buildViews()
	return {
		SettingsDLCDownloadView.New()
	}
end

return SettingsDLCDownloadViewContainer
