-- chunkname: @modules/logic/versionactivity4_2/enter/view/VersionActivity4_2EnterViewContainer.lua

module("modules.logic.versionactivity4_2.enter.view.VersionActivity4_2EnterViewContainer", package.seeall)

local VersionActivity4_2EnterViewContainer = class("VersionActivity4_2EnterViewContainer", VersionActivityFixedEnterViewContainer)

function VersionActivity4_2EnterViewContainer:getViews()
	return {
		VersionActivity4_2EnterView.New(),
		VersionActivity4_2EnterBgmView.New()
	}
end

function VersionActivity4_2EnterViewContainer:getMultiViews()
	return {
		VersionActivity4_2DungeonEnterView.New(),
		VersionActivity4_2CollegeTaskEnterView.New(),
		VersionActivity4_2TacEnterView.New(),
		V3a1_Act191EnterView.New(),
		VersionActivity4_2NgqzEnterView.New(),
		VersionActivity4_2AislingEnterView.New(),
		RoleStoryEnterView.New(),
		V4a1_BossRush_EnterView.New()
	}
end

return VersionActivity4_2EnterViewContainer
