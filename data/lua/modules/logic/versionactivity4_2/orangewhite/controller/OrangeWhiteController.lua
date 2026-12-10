-- chunkname: @modules/logic/versionactivity4_2/orangewhite/controller/OrangeWhiteController.lua

module("modules.logic.versionactivity4_2.orangewhite.controller.OrangeWhiteController", package.seeall)

local OrangeWhiteController = class("OrangeWhiteController", BaseController)
local allGuides = {
	40010,
	42001
}

function OrangeWhiteController:onInit()
	return
end

function OrangeWhiteController:onInitFinish()
	return
end

function OrangeWhiteController:addConstEvents()
	GuideController.instance:registerCallback(GuideEvent.FinishGuide, self._onFinishGuide, self)
end

function OrangeWhiteController:_onFinishGuide(finishGuideId)
	if not tabletool.indexOf(allGuides, finishGuideId) then
		return
	end

	for _, guideId in ipairs(allGuides) do
		if guideId ~= finishGuideId and not GuideModel.instance:isGuideFinish(guideId) then
			GuideController.instance:oneKeyFinishGuide(guideId, true)
		end
	end
end

function OrangeWhiteController:reInit()
	return
end

function OrangeWhiteController:openTaskView()
	TaskRpc.instance:sendGetTaskInfoRequest({
		TaskEnum.TaskType.SonnetInterchapter
	}, function()
		ViewMgr.instance:openView(ViewName.OrangeWhiteTaskView)
	end)
end

function OrangeWhiteController:checkSonnetFinishAnyGuide()
	for i = 1, #allGuides do
		if GuideModel.instance:isGuideFinish(allGuides[i]) then
			return true
		end
	end
end

OrangeWhiteController.instance = OrangeWhiteController.New()

return OrangeWhiteController
