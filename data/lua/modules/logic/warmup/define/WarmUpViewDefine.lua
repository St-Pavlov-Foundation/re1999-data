-- chunkname: @modules/logic/warmup/define/WarmUpViewDefine.lua

module("modules.logic.warmup.define.WarmUpViewDefine", package.seeall)

local WarmUpViewDefine = {}

function WarmUpViewDefine.init(module_views)
	module_views.WarmUp = {
		destroy = 0,
		container = "WarmUpContainer",
		bgBlur = 0,
		mainRes = "ui/viewres/warmup/warmup.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal,
		anim = ViewAnim.Default
	}
	module_views.V3a8_WarmUp = {
		destroy = 0,
		container = "V3a8_WarmUpContainer",
		bgBlur = 0,
		mainRes = "ui/viewres/warmup/v3a8_warmup.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal,
		anim = ViewAnim.Default
	}
	module_views.V3a9_WarmUp = {
		destroy = 0,
		container = "V3a9_WarmUpContainer",
		bgBlur = 0,
		mainRes = "ui/viewres/warmup/warmup1.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal,
		anim = ViewAnim.Default
	}
	module_views.WarmUp1 = module_views.V3a9_WarmUp
	module_views.V4a2_WarmUp = {
		destroy = 0,
		container = "V4a2_WarmUpContainer",
		bgBlur = 0,
		mainRes = "ui/viewres/warmup/v4a2_warmup.prefab",
		layer = "POPUP_TOP",
		viewType = ViewType.Normal,
		anim = ViewAnim.Default
	}
	module_views.WarmUp2 = module_views.V4a2_WarmUp
end

return WarmUpViewDefine
