-- chunkname: @modules/logic/tac/tac/view/tech/TacTechView.lua

module("modules.logic.tac.tac.view.tech.TacTechView", package.seeall)

local TacTechView = class("TacTechView", BaseView)

function TacTechView:onInitView()
	self._scrolllist = gohelper.findChildScrollRect(self.viewGO, "root/#scroll_list")
	self._gocontent = gohelper.findChild(self.viewGO, "root/#scroll_list/Viewport/#go_content")
	self._goskillItem = gohelper.findChild(self.viewGO, "root/#scroll_list/Viewport/#go_content/#go_skillItem")
	self._goempty = gohelper.findChild(self.viewGO, "root/#go_empty")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function TacTechView:addEvents()
	return
end

function TacTechView:removeEvents()
	return
end

function TacTechView:_editableInitView()
	gohelper.setActive(self._goskillItem, false)
end

function TacTechView:_onClickTechnology(item)
	return
end

function TacTechView:_onClickRefresh(item)
	return
end

function TacTechView:onUpdateParam()
	return
end

function TacTechView:onOpen()
	self:refreshUI()
end

function TacTechView:refreshUI()
	local techPropDataList = TacOuterTechModel.instance:getTechPropDataList()

	gohelper.setActive(self._goempty, techPropDataList == nil or #techPropDataList == 0)
	gohelper.setActive(self._scrolllist.gameObject, techPropDataList ~= nil and #techPropDataList > 0)
end

function TacTechView:onClose()
	return
end

function TacTechView:onDestroyView()
	return
end

return TacTechView
