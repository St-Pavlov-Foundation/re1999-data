-- chunkname: @modules/logic/versionactivity4_2/enter/view/subview/VersionActivity4_2DungeonEnterView.lua

module("modules.logic.versionactivity4_2.enter.view.subview.VersionActivity4_2DungeonEnterView", package.seeall)

local VersionActivity4_2DungeonEnterView = class("VersionActivity4_2DungeonEnterView", VersionActivityMainFixedDungeonEnterView)

function VersionActivity4_2DungeonEnterView:addEvents()
	VersionActivity4_2DungeonEnterView.super.addEvents(self)
	CollegeController.instance:registerCallback(CollegeEvent.UpdateMilestoneInfo, self.refreshPaperCount, self)
	CollegeController.instance:registerCallback(CollegeEvent.FirstSaveClientData, self.refreshPaperCount, self)
end

function VersionActivity4_2DungeonEnterView:removeEvents()
	VersionActivity4_2DungeonEnterView.super.removeEvents(self)
	CollegeController.instance:unregisterCallback(CollegeEvent.UpdateMilestoneInfo, self.refreshPaperCount, self)
	CollegeController.instance:unregisterCallback(CollegeEvent.FirstSaveClientData, self.refreshPaperCount, self)
end

function VersionActivity4_2DungeonEnterView:_editableInitView()
	VersionActivity4_2DungeonEnterView.super._editableInitView(self)
	RedDotController.instance:addRedDot(self._goboardreddot, RedDotEnum.DotNode.CollegeMain)
end

function VersionActivity4_2DungeonEnterView:_updateBg()
	return
end

function VersionActivity4_2DungeonEnterView:_btnboardOnClick()
	CollegeController.instance:enterCollegeCity()
end

function VersionActivity4_2DungeonEnterView:refreshPaperCount()
	local sceneMo = CollegeModel.instance:getSceneMo()

	if not sceneMo or not sceneMo.milestoneBox then
		logError("版本页开的时候，指挥部没数据？？？")

		return
	end

	local list = lua_college_reward.configList
	local score = sceneMo.milestoneBox.score

	if not sceneMo.prop.clientDataMo:isEntered() then
		score = 0
	end

	self._txtpapernum.text = string.format("%d/%d", score, list[#list].score)
end

return VersionActivity4_2DungeonEnterView
