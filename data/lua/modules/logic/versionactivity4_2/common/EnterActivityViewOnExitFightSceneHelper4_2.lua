-- chunkname: @modules/logic/versionactivity4_2/common/EnterActivityViewOnExitFightSceneHelper4_2.lua

module("modules.logic.versionactivity4_2.common.EnterActivityViewOnExitFightSceneHelper4_2", package.seeall)

local EnterActivityViewOnExitFightSceneHelper = EnterActivityViewOnExitFightSceneHelper

function EnterActivityViewOnExitFightSceneHelper.activate()
	return
end

function EnterActivityViewOnExitFightSceneHelper.enterActivity14220(forceStarting, exitFightGroup)
	local actId = VersionActivity4_2Enum.ActivityId.NuoGeQingZhi
	local enterCtrlInst = VersionActivityFixedHelper.getVersionActivityEnterController().instance

	DungeonModel.instance:resetSendChapterEpisodeId()
	MainController.instance:enterMainScene(forceStarting)
	SceneHelper.instance:waitSceneDone(SceneType.Main, function()
		enterCtrlInst:openVersionActivityEnterViewIfNotOpened(nil, nil, actId, true)
	end)
end

function EnterActivityViewOnExitFightSceneHelper.enterActivity14214(forceStarting, exitFightGroup)
	local actId = VersionActivity4_2Enum.ActivityId.Aisling
	local enterCtrlInst = VersionActivityFixedHelper.getVersionActivityEnterController().instance

	DungeonModel.instance:resetSendChapterEpisodeId()
	MainController.instance:enterMainScene(forceStarting)
	SceneHelper.instance:waitSceneDone(SceneType.Main, function()
		enterCtrlInst:openVersionActivityEnterViewIfNotOpened(nil, nil, actId, true)
	end)
end

function EnterActivityViewOnExitFightSceneHelper.enterActivity14216(forceStarting, exitFightGroup)
	DungeonModel.instance:resetSendChapterEpisodeId()
	MainController.instance:enterMainScene(forceStarting)
	SceneHelper.instance:waitSceneDone(SceneType.Main, function()
		local ctrInst = VersionActivityFixedHelper.getVersionActivityEnterController().instance
		local actId = Activity191Model.instance:getActId()

		ctrInst:openVersionActivityEnterViewIfNotOpened(function()
			Activity191Controller.instance:openMainView({
				exitFromFight = true
			})
		end, nil, actId)
	end)
end

return EnterActivityViewOnExitFightSceneHelper
