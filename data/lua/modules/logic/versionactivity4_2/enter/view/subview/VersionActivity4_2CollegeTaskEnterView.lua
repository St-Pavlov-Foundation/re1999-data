-- chunkname: @modules/logic/versionactivity4_2/enter/view/subview/VersionActivity4_2CollegeTaskEnterView.lua

module("modules.logic.versionactivity4_2.enter.view.subview.VersionActivity4_2CollegeTaskEnterView", package.seeall)

local VersionActivity4_2CollegeTaskEnterView = class("VersionActivity4_2CollegeTaskEnterView", VersionActivityEnterBaseSubView)

function VersionActivity4_2CollegeTaskEnterView:onInitView()
	self._txtDescr = gohelper.findChildText(self.viewGO, "Left/#txt_Descr")
	self._btnEnter = gohelper.findChildButtonWithAudio(self.viewGO, "Right/#btn_Enter")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function VersionActivity4_2CollegeTaskEnterView:addEvents()
	self._btnEnter:AddClickListener(self._btnEnterOnClick, self)
end

function VersionActivity4_2CollegeTaskEnterView:removeEvents()
	self._btnEnter:RemoveClickListener()
end

function VersionActivity4_2CollegeTaskEnterView:_btnEnterOnClick()
	ViewMgr.instance:openView(ViewName.CollegeCharacterTaskView)
end

function VersionActivity4_2CollegeTaskEnterView:_editableInitView()
	local desc = ""
	local actId = VersionActivity4_2Enum.ActivityId.CollegeTask
	local actCfg = ActivityConfig.instance:getActivityCo(actId)

	if actCfg then
		desc = actCfg.actDesc
	end

	self._txtDescr.text = desc
end

function VersionActivity4_2CollegeTaskEnterView:beginPerSecondRefresh()
	return
end

return VersionActivity4_2CollegeTaskEnterView
