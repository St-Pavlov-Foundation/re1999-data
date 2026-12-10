-- chunkname: @modules/logic/gm/view/tac/GMSubViewTacFormationItem.lua

module("modules.logic.gm.view.tac.GMSubViewTacFormationItem", package.seeall)

local GMSubViewTacFormationItem = class("GMSubViewTacFormationItem", SimpleListItem)

function GMSubViewTacFormationItem:onInit(viewGO)
	self._chessInput = gohelper.findChildInputField(viewGO, "ChessInput")
	self._levelInput = gohelper.findChildInputField(viewGO, "LevelInput")
	self._gridInput = gohelper.findChildInputField(viewGO, "GridInput")
	self._removeButton = gohelper.findChildButtonWithAudio(viewGO, "RemoveButton")
end

function GMSubViewTacFormationItem:onAddListeners()
	self._chessInput:AddOnValueChanged(self._onValueChanged, self)
	self._levelInput:AddOnValueChanged(self._onValueChanged, self)
	self._gridInput:AddOnValueChanged(self._onValueChanged, self)
	self._removeButton:AddClickListener(self._onRemove, self)
end

function GMSubViewTacFormationItem:onRemoveListeners()
	self._chessInput:RemoveOnValueChanged()
	self._levelInput:RemoveOnValueChanged()
	self._gridInput:RemoveOnValueChanged()
	self._removeButton:RemoveClickListener()
end

function GMSubViewTacFormationItem:onItemShow(data)
	self._chessInput.inputField:SetTextWithoutNotify(data.chessId)
	self._levelInput.inputField:SetTextWithoutNotify(data.level)
	self._gridInput.inputField:SetTextWithoutNotify(data.gridIds)
end

function GMSubViewTacFormationItem:_onValueChanged()
	self.data.chessId = self._chessInput:GetText()
	self.data.level = self._levelInput:GetText()
	self.data.gridIds = self._gridInput:GetText()

	self.cellParam:saveSettings()
end

function GMSubViewTacFormationItem:_onRemove()
	self.cellParam:removeFormationItem(self.simpleListComp, self.itemIndex)
end

return GMSubViewTacFormationItem
