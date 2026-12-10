-- chunkname: @modules/logic/versionactivity4_2/aisling/view/AislingResultView.lua

module("modules.logic.versionactivity4_2.aisling.view.AislingResultView", package.seeall)

local AislingResultView = class("AislingResultView", BaseView)

function AislingResultView:onInitView()
	self._simagebg1 = gohelper.findChildSingleImage(self.viewGO, "#simage_bg1")
	self._simagebg2 = gohelper.findChildSingleImage(self.viewGO, "#simage_bg2")
	self._btnClose = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_Close")
	self._goSuccess = gohelper.findChild(self.viewGO, "#go_Success")
	self._goFail = gohelper.findChild(self.viewGO, "#go_Fail")
	self._txtTarget = gohelper.findChildText(self.viewGO, "targets/TargetItem/#txt_Target")
	self._goFinish = gohelper.findChild(self.viewGO, "targets/TargetItem/result/#go_Finish")
	self._goUnfinish = gohelper.findChild(self.viewGO, "targets/TargetItem/result/Unfinish")
	self._btnQuit = gohelper.findChildButtonWithAudio(self.viewGO, "btn/#btn_Quit")
	self._btnRestart = gohelper.findChildButtonWithAudio(self.viewGO, "btn/#btn_Restart")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function AislingResultView:addEvents()
	self._btnClose:AddClickListener(self._btnCloseOnClick, self)
	self._btnQuit:AddClickListener(self._btnQuitOnClick, self)
	self._btnRestart:AddClickListener(self._btnRestartOnClick, self)
	NavigateMgr.instance:addEscape(self.viewName, self._btnCloseOnClick, self)
end

function AislingResultView:removeEvents()
	self._btnClose:RemoveClickListener()
	self._btnQuit:RemoveClickListener()
	self._btnRestart:RemoveClickListener()
	NavigateMgr.instance:removeEscape(self.viewName)
end

function AislingResultView:_btnCloseOnClick()
	if self._closeClicked then
		return
	end

	if not self._isWin then
		AislingController.instance:quitGame()

		return
	end

	self._closeClicked = true

	if not AislingController.instance:hasClearStory(self._episodeId) then
		self:closeThis()
	end

	AislingController.instance:finishEpisodeLevel(self._episodeId)
end

function AislingResultView:_btnQuitOnClick()
	AislingController.instance:quitGame()
end

function AislingResultView:_btnRestartOnClick()
	AislingController.instance:restartGame()
end

function AislingResultView:_editableInitView()
	self._isWin = false
	self._episodeId = nil
	self._score = 0
	self._exitScore = 0
	self._closeClicked = false
end

function AislingResultView:onUpdateParam()
	local param = self.viewParam or {}

	self._isWin = param.isWin == true
	self._episodeId = param.episodeId
	self._score = param.score or 0
	self._exitScore = param.exitScore or 0
	self._closeClicked = false
end

function AislingResultView:onOpen()
	self:onUpdateParam()
	self:refreshUI()
end

function AislingResultView:refreshUI()
	gohelper.setActive(self._goSuccess, self._isWin)
	gohelper.setActive(self._goFail, not self._isWin)
	gohelper.setActive(self._goFinish, self._isWin)
	gohelper.setActive(self._goUnfinish, not self._isWin)
	gohelper.setActive(self._btnQuit, not self._isWin)
	gohelper.setActive(self._btnRestart, not self._isWin)

	if self._txtTarget then
		local isFinished = self._score >= self._exitScore
		local color = isFinished and AislingEnum.TextColor.Finish or AislingEnum.TextColor.NoFinish

		self._txtTarget.text = GameUtil.getSubPlaceholderLuaLangMultParam(luaLang("v4a2_aisling_game_target_desc"), self._exitScore, color, self._score, self._exitScore)
	end
end

function AislingResultView:onDestroyView()
	return
end

return AislingResultView
