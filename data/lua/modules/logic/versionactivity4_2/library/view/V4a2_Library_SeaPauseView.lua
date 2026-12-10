-- chunkname: @modules/logic/versionactivity4_2/library/view/V4a2_Library_SeaPauseView.lua

module("modules.logic.versionactivity4_2.library.view.V4a2_Library_SeaPauseView", package.seeall)

local V4a2_Library_SeaPauseView = class("V4a2_Library_SeaPauseView", BaseView)

function V4a2_Library_SeaPauseView:onInitView()
	self._goquitshowview = gohelper.findChild(self.viewGO, "#go_quitshowview")
	self._btnquitgame = gohelper.findChildButtonWithAudio(self.viewGO, "#go_quitshowview/center/btn/#btn_quitgame")
	self._btncancel = gohelper.findChildButtonWithAudio(self.viewGO, "#go_quitshowview/center/btn/#btn_continue")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function V4a2_Library_SeaPauseView:addEvents()
	self._btnquitgame:AddClickListener(self._btnquitgameOnClick, self)
	self._btncancel:AddClickListener(self._btncancelOnClick, self)
end

function V4a2_Library_SeaPauseView:removeEvents()
	self._btnquitgame:RemoveClickListener()
	self._btncancel:RemoveClickListener()
end

function V4a2_Library_SeaPauseView:_btnquitgameOnClick()
	V4a2_LibraryController.instance:dispatchEvent(V4a2_LibraryEvent.OnQuitGame)
	self:closeThis()
end

function V4a2_Library_SeaPauseView:_btnrestartOnClick()
	return
end

function V4a2_Library_SeaPauseView:_btnhomeOnClick()
	return
end

function V4a2_Library_SeaPauseView:_btncancelOnClick()
	V4a2_LibraryController.instance:dispatchEvent(V4a2_LibraryEvent.OnContinue)
	self:closeThis()
end

function V4a2_Library_SeaPauseView:_editableInitView()
	return
end

function V4a2_Library_SeaPauseView:onUpdateParam()
	return
end

function V4a2_Library_SeaPauseView:onOpen()
	return
end

function V4a2_Library_SeaPauseView:onClose()
	return
end

function V4a2_Library_SeaPauseView:onDestroyView()
	return
end

return V4a2_Library_SeaPauseView
