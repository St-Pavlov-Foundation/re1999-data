-- chunkname: @modules/logic/versionactivity4_2/vertinskin/view/V4a2_VertinSkinPanelView.lua

module("modules.logic.versionactivity4_2.vertinskin.view.V4a2_VertinSkinPanelView", package.seeall)

local V4a2_VertinSkinPanelView = class("V4a2_VertinSkinPanelView", V4a2_VertinSkinBaseView)

function V4a2_VertinSkinPanelView:onInitView()
	V4a2_VertinSkinPanelView.super.onInitView(self)

	self._btnclose = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_Close")
end

function V4a2_VertinSkinPanelView:addEvents()
	V4a2_VertinSkinPanelView.super.addEvents(self)
	self._btnclose:AddClickListener(self._btncloseOnClick, self)
end

function V4a2_VertinSkinPanelView:removeEvents()
	V4a2_VertinSkinPanelView.super.removeEvents(self)
	self._btnclose:RemoveClickListener()
end

function V4a2_VertinSkinPanelView:onOpen()
	V4a2_VertinSkinPanelView.super.onOpen(self)
	AudioMgr.instance:trigger(AudioEnum4_2.VertinSkin.ui_xianjing4_2_vvskingift_open)
end

function V4a2_VertinSkinPanelView:_btncloseOnClick()
	self:closeThis()
end

function V4a2_VertinSkinPanelView:onPropClick()
	self:_showPropDetailTip(V4a2_VertinSkinModel.instance:getSkinTaskMo(self._actId))
end

function V4a2_VertinSkinPanelView:onOpenFinish()
	V4a2_VertinSkinPanelView.super.onOpenFinish(self)
end

return V4a2_VertinSkinPanelView
