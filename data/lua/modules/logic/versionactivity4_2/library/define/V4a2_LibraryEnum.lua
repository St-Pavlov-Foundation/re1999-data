-- chunkname: @modules/logic/versionactivity4_2/library/define/V4a2_LibraryEnum.lua

module("modules.logic.versionactivity4_2.library.define.V4a2_LibraryEnum", package.seeall)

local V4a2_LibraryEnum = _M

V4a2_LibraryEnum.ActivityConst = 41003
V4a2_LibraryEnum.Const = {
	RedAngle = 14,
	GreenRange = 7,
	YellowRange = 6,
	YellowAngle = 13,
	EventTime = 10,
	RedRange = 5,
	GreenAngle = 12,
	ReadyTime = 2,
	InputRiseTime = 9,
	DangerLimit = 3,
	LastGameTime = 15,
	LastGameSpeedMul = 16,
	InputSpeed = 8,
	GameTime = 1,
	InitialPosition = 4,
	DirSwitchTime = 11
}
V4a2_LibraryEnum.LevelStatus = {
	Finish = 3,
	Lock = 1,
	Normal = 2
}
V4a2_LibraryEnum.EventType = {
	Special = 2,
	Normal = 1
}
V4a2_LibraryEnum.RangeType = {
	Yellow = 2,
	Green = 3,
	Red = 1
}
V4a2_LibraryEnum.RangeParam = {
	[V4a2_LibraryEnum.RangeType.Red] = {
		ImageWidth = 1110,
		RangeConst = V4a2_LibraryEnum.Const.RedRange,
		AngleConst = V4a2_LibraryEnum.Const.RedAngle
	},
	[V4a2_LibraryEnum.RangeType.Yellow] = {
		ImageWidth = 725,
		RangeConst = V4a2_LibraryEnum.Const.YellowRange,
		AngleConst = V4a2_LibraryEnum.Const.YellowAngle
	},
	[V4a2_LibraryEnum.RangeType.Green] = {
		ImageWidth = 364,
		RangeConst = V4a2_LibraryEnum.Const.GreenRange,
		AngleConst = V4a2_LibraryEnum.Const.GreenAngle
	}
}
V4a2_LibraryEnum.Audio = {
	play_ui_xianjing_deepsea_alarm = 422021,
	play_ui_diqiu_count_down = 340017,
	play_ui_xianjing_deepsea_water = 422018,
	stop_ui_xianjing_deepsea_water = 422019,
	stop_ui_xianjing_deepsea_alarm = 422022,
	play_ui_xianjing_deepsea_impact = 422020
}

return V4a2_LibraryEnum
