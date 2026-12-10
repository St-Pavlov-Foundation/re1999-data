-- chunkname: @modules/logic/versionactivity4_2/enter/define/VersionActivity4_2Enum.lua

module("modules.logic.versionactivity4_2.enter.define.VersionActivity4_2Enum", package.seeall)

local VersionActivity4_2Enum = _M

VersionActivity4_2Enum.ActivityId = {
	Aisling = 14214,
	RoleStory = 14226,
	DouQuQu5 = 14216,
	NuoGeQingZhi = 14220,
	CollegeTask = 14213,
	DungeonStore = 14203,
	DouQuQu5Store = 14217,
	Dungeon = 14202,
	Tac = 14204,
	EnterView = 14201
}
VersionActivity4_2Enum.CharacterActId = {
	[VersionActivity4_2Enum.ActivityId.NuoGeQingZhi] = true,
	[VersionActivity4_2Enum.ActivityId.Aisling] = true
}
VersionActivity4_2Enum.EnterViewActSetting = {
	{
		actId = VersionActivity4_2Enum.ActivityId.Dungeon,
		actLevel = VersionActivityEnterViewEnum.ActLevel.First,
		actType = VersionActivityEnterViewEnum.ActType.Single,
		storeId = VersionActivity4_2Enum.ActivityId.DungeonStore
	},
	{
		actId = VersionActivity4_2Enum.ActivityId.CollegeTask,
		actLevel = VersionActivityEnterViewEnum.ActLevel.Second,
		actType = VersionActivityEnterViewEnum.ActType.Single
	},
	{
		actId = VersionActivity4_2Enum.ActivityId.Tac,
		actLevel = VersionActivityEnterViewEnum.ActLevel.Second,
		actType = VersionActivityEnterViewEnum.ActType.Single
	},
	{
		actId = VersionActivity4_2Enum.ActivityId.DouQuQu5,
		actLevel = VersionActivityEnterViewEnum.ActLevel.Second,
		actType = VersionActivityEnterViewEnum.ActType.Single
	},
	{
		actId = VersionActivity4_2Enum.ActivityId.NuoGeQingZhi,
		actLevel = VersionActivityEnterViewEnum.ActLevel.Second,
		actType = VersionActivityEnterViewEnum.ActType.Single
	},
	{
		actId = VersionActivity4_2Enum.ActivityId.Aisling,
		actLevel = VersionActivityEnterViewEnum.ActLevel.Second,
		actType = VersionActivityEnterViewEnum.ActType.Single
	},
	{
		actId = VersionActivity4_2Enum.ActivityId.RoleStory,
		actLevel = VersionActivityEnterViewEnum.ActLevel.Second,
		actType = VersionActivityEnterViewEnum.ActType.Single
	},
	{
		actId = BossRushConfig.instance:getActivityId(),
		actLevel = VersionActivityEnterViewEnum.ActLevel.Second,
		actType = VersionActivityEnterViewEnum.ActType.Single
	},
	{
		actId = ActivityEnum.Activity.WeekWalkDeepShow,
		actLevel = VersionActivityEnterViewEnum.ActLevel.Second,
		actType = VersionActivityEnterViewEnum.ActType.Single,
		redDotUid = ActivityEnum.Activity.WeekWalkDeepShow
	},
	{
		actId = ActivityEnum.Activity.Tower,
		actLevel = VersionActivityEnterViewEnum.ActLevel.Second,
		actType = VersionActivityEnterViewEnum.ActType.Single
	},
	{
		actId = ActivityEnum.Activity.WeekWalkHeartShow,
		actLevel = VersionActivityEnterViewEnum.ActLevel.Second,
		actType = VersionActivityEnterViewEnum.ActType.Single,
		redDotUid = ActivityEnum.Activity.WeekWalkHeartShow
	},
	{
		actId = AbyssConfig.instance:getActivityId(),
		actLevel = VersionActivityEnterViewEnum.ActLevel.Second,
		actType = VersionActivityEnterViewEnum.ActType.Single
	}
}
VersionActivity4_2Enum.EnterViewActIdListWithRedDot = {
	VersionActivity4_2Enum.ActivityId.Dungeon
}
VersionActivity4_2Enum.TabSetting = {
	select = {
		fontSize = 30,
		cnColor = "#E3DED3",
		enFontSize = 16,
		enColor = "#FFFFFF",
		enAlpha = 0.12,
		act2TabImg = {
			[VersionActivity4_2Enum.ActivityId.Dungeon] = "singlebg_lang/txt_v4a2_mainactivity_singlebg/v4a2_enterview_itemtitleselected.png"
		}
	},
	unselect = {
		fontSize = 30,
		cnColor = "#B4B4B4",
		enFontSize = 16,
		enColor = "#B4B4B4",
		enAlpha = 0.12,
		act2TabImg = {
			[VersionActivity4_2Enum.ActivityId.Dungeon] = "singlebg_lang/txt_v4a2_mainactivity_singlebg/v4a2_enterview_itemtitleselected.png"
		}
	}
}
VersionActivity4_2Enum.MaxShowTimeOffset = 3 * TimeUtil.OneDaySecond
VersionActivity4_2Enum.RedDotOffsetY = 160
VersionActivity4_2Enum.RedDotOffsetX = 10
VersionActivity4_2Enum.EnterLoopVideoName = "v4a2_kv_loop"
VersionActivity4_2Enum.EnterAnimVideoName = "v4a2_kv_open"
VersionActivity4_2Enum.EnterVideoDayKey = "v4a2_EnterVideoDayKey"
VersionActivity4_2Enum.EnterVideoFirstKey = "v4a2_EnterVideoFirstKey"
VersionActivity4_2Enum.OpenAnimDelayTime = 9.7
VersionActivity4_2Enum.VideoBgmLength = 13

return VersionActivity4_2Enum
