-- chunkname: @modules/logic/versionactivity4_2/vertinskin/view/V4a2_VertinSkinFullView.lua

module("modules.logic.versionactivity4_2.vertinskin.view.V4a2_VertinSkinFullView", package.seeall)

local V4a2_VertinSkinFullView = class("V4a2_VertinSkinFullView", V4a2_VertinSkinBaseView)

function V4a2_VertinSkinFullView:onInitView()
	V4a2_VertinSkinFullView.super.onInitView(self)

	self._goReadyToClaim = gohelper.findChild(self.viewGO, "prop/#go_uieff_readytoclaim")
	self._goDescr = gohelper.findChild(self.viewGO, "txt_Descr")
	self._descrDefaultActive = self._goDescr and self._goDescr.activeSelf or false
end

function V4a2_VertinSkinFullView:_refreshReadyToClaim(isClaimable)
	gohelper.setActive(self._goReadyToClaim, isClaimable)
end

function V4a2_VertinSkinFullView:_refreshDescrVisible()
	if not self._goDescr then
		return
	end

	gohelper.setActive(self._goDescr, self._descrDefaultActive and not self:_isFirstPropTaskExpired())
end

function V4a2_VertinSkinFullView:checkParam()
	V4a2_VertinSkinFullView.super.checkParam(self)

	if self.viewParam and self.viewParam.parent then
		gohelper.setParent(self.viewGO, self.viewParam.parent)
	end
end

function V4a2_VertinSkinFullView:onOpen()
	V4a2_VertinSkinFullView.super.onOpen(self)
	AudioMgr.instance:trigger(AudioEnum4_2.VertinSkin.ui_xianjing4_2_vvskingift_show)
end

return V4a2_VertinSkinFullView
