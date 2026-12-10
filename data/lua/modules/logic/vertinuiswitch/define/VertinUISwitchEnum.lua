-- chunkname: @modules/logic/vertinuiswitch/define/VertinUISwitchEnum.lua

module("modules.logic.vertinuiswitch.define.VertinUISwitchEnum", package.seeall)

local VertinUISwitchEnum = _M

VertinUISwitchEnum.StyleClassify = {
	Skin = 1
}
VertinUISwitchEnum.PlayerViewScale = {
	Preview = 0.7,
	GetView = 1
}
VertinUISwitchEnum.PlayerViewOffset = {
	Preview = {
		0,
		0
	},
	GetView = {
		0,
		0
	}
}
VertinUISwitchEnum.SwitchAnimRefreshDelayTime = 0.16
VertinUISwitchEnum.StyleClassifyInfo = {
	[VertinUISwitchEnum.StyleClassify.Skin] = {
		Sort = 1,
		ClassifyTitle = "vertin_classify_1"
	}
}

return VertinUISwitchEnum
