-- chunkname: @modules/logic/tac/tac/view/outer/TacSkillTipView.lua

module("modules.logic.tac.tac.view.outer.TacSkillTipView", package.seeall)

local TacSkillTipView = class("TacSkillTipView", BaseView)

function TacSkillTipView:onInitView()
	self._btnclose = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_close")
	self._goContent = gohelper.findChild(self.viewGO, "#go_content")
	self._txttitle = gohelper.findChildText(self.viewGO, "#go_content/#txt_title")
	self._txtdesc = gohelper.findChildText(self.viewGO, "#go_content/#txt_desc")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function TacSkillTipView:addEvents()
	self._btnclose:AddClickListener(self._btncloseOnClick, self)
end

function TacSkillTipView:removeEvents()
	self._btnclose:RemoveClickListener()
end

function TacSkillTipView:_btncloseOnClick()
	self:closeThis()
end

function TacSkillTipView:_editableInitView()
	self.contentTrans = self._goContent:GetComponent(gohelper.Type_RectTransform)
	self.fixTmpBreakLine = MonoHelper.addNoUpdateLuaComOnceToGo(self._txtdesc.gameObject, FixTmpBreakLine)
end

function TacSkillTipView:onUpdateParam()
	return
end

function TacSkillTipView:onOpen()
	self.urlId = self.viewParam.urlId
	self.clickPosition = self.viewParam.clickPosition
	self.tipPosition = self.viewParam.tipPosition
	self.pivot = self.viewParam.pivot

	self:refreshUI()
end

function TacSkillTipView:refreshUI()
	local urlCo = TacOuterConfig.instance:getUrlCo(tonumber(self.urlId))

	if not urlCo then
		return
	end

	self._txttitle.text = urlCo.urlTitle
	self._txtdesc.text = urlCo.urlDesc

	self.fixTmpBreakLine:refreshTmpContent(self._txtdesc)

	if self.tipPosition then
		if self.pivot then
			self.contentTrans.pivot = self.pivot
		end

		recthelper.setAnchor(self.contentTrans, self.tipPosition.x, self.tipPosition.y)

		return
	end

	local isRight = GameUtil.checkClickPositionInRight(self.clickPosition)

	self.contentTrans.pivot = isRight and CommonBuffTipEnum.Pivot.Right or CommonBuffTipEnum.Pivot.Left

	local anchorPosX, anchorPosY = recthelper.screenPosToAnchorPos2(self.clickPosition, self.viewGO.transform)

	anchorPosX = isRight and anchorPosX - CommonBuffTipEnum.DefaultInterval or anchorPosX + CommonBuffTipEnum.DefaultInterval

	recthelper.setAnchor(self.contentTrans, anchorPosX, anchorPosY + CommonBuffTipEnum.DefaultInterval)
end

function TacSkillTipView:onClose()
	return
end

function TacSkillTipView:onDestroyView()
	return
end

return TacSkillTipView
