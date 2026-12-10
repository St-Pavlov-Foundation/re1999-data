-- chunkname: @modules/logic/necrologiststory/game/v4a2/V4A2_RoleStoryEggView.lua

module("modules.logic.necrologiststory.game.v4a2.V4A2_RoleStoryEggView", package.seeall)

local V4A2_RoleStoryEggView = class("V4A2_RoleStoryEggView", BaseView)

function V4A2_RoleStoryEggView:onInitView()
	self.btnMask = gohelper.findChildButtonWithAudio(self.viewGO, "root/mask")
	self.btnClose = gohelper.findChildButtonWithAudio(self.viewGO, "root/go_eggTips/#btn_close")
	self.btnOk = gohelper.findChildButtonWithAudio(self.viewGO, "root/go_eggTips/#btn_ok")
	self.txtTitle = gohelper.findChildTextMesh(self.viewGO, "root/go_eggTips/#txt_title")
	self.txtDesc = gohelper.findChildTextMesh(self.viewGO, "root/go_eggTips/ScrollView/Viewport/Content/#txt_desc")
	self.simagePic = gohelper.findChildSingleImage(self.viewGO, "root/go_eggTips/#simage_pic")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function V4A2_RoleStoryEggView:addEvents()
	self:addClickCb(self.btnClose, self.onClickClose, self)
	self:addClickCb(self.btnMask, self.onClickClose, self)
	self:addClickCb(self.btnOk, self.onClickClose, self)
end

function V4A2_RoleStoryEggView:removeEvents()
	self:removeClickCb(self.btnClose, self.onClickClose, self)
	self:removeClickCb(self.btnMask, self.onClickClose, self)
	self:removeClickCb(self.btnOk, self.onClickClose, self)
end

function V4A2_RoleStoryEggView:_editableInitView()
	return
end

function V4A2_RoleStoryEggView:onClickClose()
	self:closeThis()
end

function V4A2_RoleStoryEggView:onOpen()
	AudioMgr.instance:trigger(AudioEnum.NecrologistStory.play_ui_checkpoint_resources_rebound)
	self:refreshParam()
	self:refreshView()
end

function V4A2_RoleStoryEggView:onUpdateParam()
	self:refreshParam()
	self:refreshView()
end

function V4A2_RoleStoryEggView:refreshParam()
	local viewParam = self.viewParam or {}

	self.config = viewParam.config
end

function V4A2_RoleStoryEggView:refreshView()
	if not self.config then
		return
	end

	self.txtTitle.text = string.format("%s.jpg", self.config.picName)
	self.txtDesc.text = self.config.picDesc

	self.simagePic:LoadImage(ResUrl.getNecrologistStoryPicBg(self.config.picRes))
end

function V4A2_RoleStoryEggView:onClose()
	return
end

function V4A2_RoleStoryEggView:onDestroyView()
	self.simagePic:UnLoadImage()
end

return V4A2_RoleStoryEggView
