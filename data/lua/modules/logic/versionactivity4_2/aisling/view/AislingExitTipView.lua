-- chunkname: @modules/logic/versionactivity4_2/aisling/view/AislingExitTipView.lua

module("modules.logic.versionactivity4_2.aisling.view.AislingExitTipView", package.seeall)

local AislingExitTipView = class("AislingExitTipView", BaseView)

function AislingExitTipView:onInitView()
	self._goquitshowview = gohelper.findChild(self.viewGO, "#go_quitshowview")
	self._btnquitgame = gohelper.findChildButtonWithAudio(self.viewGO, "#go_quitshowview/center/btn/#btn_quitgame")
	self._btnrestart = gohelper.findChildButtonWithAudio(self.viewGO, "#go_quitshowview/center/btn/#btn_restart")
	self._btncancel = gohelper.findChildButtonWithAudio(self.viewGO, "#go_quitshowview/center/btn/#btn_cancel")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function AislingExitTipView:addEvents()
	self._btnquitgame:AddClickListener(self._btnquitgameOnClick, self)
	self._btnrestart:AddClickListener(self._btnrestartOnClick, self)
	self._btncancel:AddClickListener(self._btncancelOnClick, self)
end

function AislingExitTipView:removeEvents()
	self._btnquitgame:RemoveClickListener()
	self._btnrestart:RemoveClickListener()
	self._btncancel:RemoveClickListener()
end

function AislingExitTipView:_btnquitgameOnClick()
	AislingController.instance:tryExitGame()
end

function AislingExitTipView:_btnrestartOnClick()
	AislingController.instance:tryRestartGame()
end

function AislingExitTipView:_btncancelOnClick()
	self:closeThis()
end

function AislingExitTipView:_editableInitView()
	return
end

function AislingExitTipView:onUpdateParam()
	return
end

function AislingExitTipView:onOpen()
	AudioMgr.instance:trigger(AudioEnum.UI.Play_UI_Tipsopen)
	AislingController.instance:setGamePaused(true)
	NavigateMgr.instance:addEscape(self.viewName, self._btncancelOnClick, self)
end

function AislingExitTipView:onClose()
	NavigateMgr.instance:removeEscape(self.viewName)
	AislingController.instance:setGamePaused(false)
end

function AislingExitTipView:onDestroyView()
	return
end

return AislingExitTipView
