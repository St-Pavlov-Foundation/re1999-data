-- chunkname: @modules/logic/versionactivity4_2/vertinskin/define/V4a2_VertinSkinEnum.lua

module("modules.logic.versionactivity4_2.vertinskin.define.V4a2_VertinSkinEnum", package.seeall)

local V4a2_VertinSkinEnum = _M

V4a2_VertinSkinEnum.SkinTaskId = 870001
V4a2_VertinSkinEnum.TaskState = {
	GateBlocked = 5,
	Received = 4,
	Jump = 1,
	NoJump = 2,
	Claimable = 3
}
V4a2_VertinSkinEnum.ShowSpecial = {
	InList = 0,
	External = 1
}
V4a2_VertinSkinEnum.TaskLayout = {
	ColumnCount = 2,
	RowOffsetY = 172,
	ColumnOffsetX = 340
}
V4a2_VertinSkinEnum.DelayTime = {
	ClaimAnimDelay = 0.5,
	HasGetDelay = 0.15
}
V4a2_VertinSkinEnum.PopPauseKey = "V4a2_VertinSkinView_PopPause"
V4a2_VertinSkinEnum.UI_Block_Key = "V4a2_VertinSkinBaseView_UI_Block"
V4a2_VertinSkinEnum.DropTaskTip = {
	[870001] = "p_v4a2_vertinskinpanel_txt_Tips",
	[870004] = "p_v4a2_vertinskinpanel_txt_Tips2"
}

return V4a2_VertinSkinEnum
