-- chunkname: @modules/logic/versionactivity4_2/ngqz/view/NgqzGameEnterView.lua

module("modules.logic.versionactivity4_2.ngqz.view.NgqzGameEnterView", package.seeall)

local NgqzGameEnterView = class("NgqzGameEnterView", BaseView)

function NgqzGameEnterView:onInitView()
	self._txtDesc = gohelper.findChildText(self.viewGO, "#txt_Desc")
	self._btnClose = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_Close")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function NgqzGameEnterView:addEvents()
	self._btnClose:AddClickListener(self._btnCloseOnClick, self)
end

function NgqzGameEnterView:removeEvents()
	self._btnClose:RemoveClickListener()
end

function NgqzGameEnterView:_btnCloseOnClick()
	local gameId = self._gameCo and self._gameCo.gameId

	NgqzController.instance:dispatchEvent(NgqzEvent.StartGuide, gameId)
	self:closeThis()
end

function NgqzGameEnterView:_editableInitView()
	self._animatorPlayer = SLFramework.AnimatorPlayer.Get(self.viewGO)

	gohelper.setActive(self._btnClose.gameObject, false)
	NavigateMgr.instance:addEscape(self.viewName, self._btnCloseOnClick, self)
end

function NgqzGameEnterView:onOpen()
	NgqzController.instance:lockMoveInput(true)

	self._gameMo = NgqzModel.instance:getGameMo()
	self._gameCo = self._gameMo and self._gameMo.gameCo
	self._txtDesc.text = self._gameCo and self._gameCo.desc
end

function NgqzGameEnterView:onOpenFinish()
	gohelper.setActive(self._btnClose.gameObject, true)
end

function NgqzGameEnterView:onClose()
	gohelper.setActive(self._btnClose.gameObject, false)
end

function NgqzGameEnterView:onCloseFinish()
	NgqzController.instance:lockMoveInput(false)
end

function NgqzGameEnterView:onDestroyView()
	return
end

return NgqzGameEnterView
