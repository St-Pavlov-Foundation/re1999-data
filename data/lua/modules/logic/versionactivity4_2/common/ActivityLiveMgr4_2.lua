-- chunkname: @modules/logic/versionactivity4_2/common/ActivityLiveMgr4_2.lua

module("modules.logic.versionactivity4_2.common.ActivityLiveMgr4_2", package.seeall)

local ActivityLiveMgr4_2 = class("ActivityLiveMgr4_2")

function ActivityLiveMgr4_2:init()
	return
end

function ActivityLiveMgr4_2:getActId2ViewList()
	return {
		[VersionActivity4_2Enum.ActivityId.EnterView] = {
			ViewName.VersionActivity4_2EnterView
		},
		[VersionActivity4_2Enum.ActivityId.DungeonStore] = {
			ViewName.VersionActivity4_2StoreView
		},
		[VersionActivity4_2Enum.ActivityId.Dungeon] = {
			ViewName.VersionActivity4_2TaskView,
			ViewName.VersionActivity4_2DungeonMapView
		},
		[VersionActivity4_2Enum.ActivityId.Aisling] = {
			ViewName.AislingLevelView,
			ViewName.AislingTaskView
		},
		[VersionActivity4_2Enum.ActivityId.NuoGeQingZhi] = {
			ViewName.NgqzLevelView,
			ViewName.NgqzTaskView
		},
		[ActivityEnum.Activity.Tower] = {
			ViewName.TowerMainEntryView
		}
	}
end

ActivityLiveMgr4_2.instance = ActivityLiveMgr4_2.New()

return ActivityLiveMgr4_2
