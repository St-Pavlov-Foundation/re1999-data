-- chunkname: @modules/logic/necrologiststory/game/v4a2/V4A2_RoleStoryTipView.lua

module("modules.logic.necrologiststory.game.v4a2.V4A2_RoleStoryTipView", package.seeall)

local V4A2_RoleStoryTipView = class("V4A2_RoleStoryTipView", BaseView)

function V4A2_RoleStoryTipView:onInitView()
	self.btnMask = gohelper.findChildButtonWithAudio(self.viewGO, "root/mask")
	self.btnClose = gohelper.findChildButtonWithAudio(self.viewGO, "root/go_lockTips/#btn_close")
	self.btnOk = gohelper.findChildButtonWithAudio(self.viewGO, "root/go_lockTips/#btn_ok")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function V4A2_RoleStoryTipView:addEvents()
	self:addClickCb(self.btnClose, self.onClickClose, self)
	self:addClickCb(self.btnMask, self.onClickClose, self)
	self:addClickCb(self.btnOk, self.onClickClose, self)
end

function V4A2_RoleStoryTipView:removeEvents()
	self:removeClickCb(self.btnClose, self.onClickClose, self)
	self:removeClickCb(self.btnMask, self.onClickClose, self)
	self:removeClickCb(self.btnOk, self.onClickClose, self)
end

function V4A2_RoleStoryTipView:_editableInitView()
	return
end

function V4A2_RoleStoryTipView:onClickClose()
	self:closeThis()
end

function V4A2_RoleStoryTipView:onOpen()
	self:refreshParam()
	self:refreshView()
end

function V4A2_RoleStoryTipView:onUpdateParam()
	self:refreshParam()
	self:refreshView()
end

function V4A2_RoleStoryTipView:refreshParam()
	return
end

function V4A2_RoleStoryTipView:refreshView()
	return
end

function V4A2_RoleStoryTipView:onClose()
	return
end

function V4A2_RoleStoryTipView:onDestroyView()
	return
end

return V4A2_RoleStoryTipView
