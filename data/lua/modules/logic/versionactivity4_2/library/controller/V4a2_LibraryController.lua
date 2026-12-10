-- chunkname: @modules/logic/versionactivity4_2/library/controller/V4a2_LibraryController.lua

module("modules.logic.versionactivity4_2.library.controller.V4a2_LibraryController", package.seeall)

local V4a2_LibraryController = class("V4a2_LibraryController", BaseController)

function V4a2_LibraryController:onInit()
	return
end

function V4a2_LibraryController:onInitFinish()
	return
end

function V4a2_LibraryController:addConstEvents()
	return
end

function V4a2_LibraryController:reInit()
	return
end

function V4a2_LibraryController:openSeaLevelView(actId)
	local defalutActId = V4a2_LibrarySeaModel.instance:getActId()

	if actId then
		if actId ~= defalutActId then
			V4a2_LibrarySeaModel.instance:setActId(actId)
		end
	else
		actId = defalutActId
	end

	V4a2_LibraryRpc.instance:sendGetAct255InfoRequest(actId, function()
		ViewMgr.instance:openView(ViewName.V4a2_Library_SeaLevelView)
	end)
end

function V4a2_LibraryController:openSeaGameView(level)
	local param = {
		level = level
	}

	ViewMgr.instance:openView(ViewName.V4a2_Library_SeaGameView, param)
end

function V4a2_LibraryController:openSeaPauseView()
	ViewMgr.instance:openView(ViewName.V4a2_Library_SeaPauseView)
end

function V4a2_LibraryController:openSeaResultView(isWin, level)
	local param = {
		isWin = isWin,
		level = level
	}

	ViewMgr.instance:openView(ViewName.V4a2_Library_SeaResultView, param)
	V4a2_LibraryController.instance:dispatchEvent(V4a2_LibraryEvent.OnGameOver, isWin)
end

V4a2_LibraryController.instance = V4a2_LibraryController.New()

return V4a2_LibraryController
