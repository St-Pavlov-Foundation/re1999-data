-- chunkname: @modules/logic/tac/tac/view/card/TacAttributeSourceItem.lua

module("modules.logic.tac.tac.view.card.TacAttributeSourceItem", package.seeall)

local TacAttributeSourceItem = class("TacAttributeSourceItem", SimpleListItem)

function TacAttributeSourceItem:onInit(viewGO)
	self._imageAttr = gohelper.findChildImage(viewGO, "#txt_desc/#image_attr")
	self._txtDesc = gohelper.findChildTextMesh(viewGO, "#txt_desc")
	self._txtNum = gohelper.findChildTextMesh(viewGO, "#txt_num")
end

function TacAttributeSourceItem:onItemShow(data)
	local attr = TacBattleConfig.instance:getAttributeConfig(data.attribute)
	local hasIcon = not string.nilorempty(attr.icon)

	gohelper.setActive(self._imageAttr.gameObject, hasIcon)

	if hasIcon then
		UISpriteSetMgr.instance:setTacIconSprite(self._imageAttr, attr.icon)
	end

	self._txtDesc.text = attr.name

	local scale = attr.isFixed and 100 or 1
	local suffix = attr.isFixed and "%" or ""
	local baseValue = TacAttributeComponent.truncDisplayValue(data.baseValue * scale)
	local bonusValue = TacAttributeComponent.truncDisplayValue((data.baseValue + data.bonusValue) * scale) - baseValue
	local text = string.format("%d", baseValue) .. suffix

	if bonusValue ~= 0 then
		text = text .. "<#db7659>" .. (bonusValue > 0 and "+" or "") .. string.format("%d", bonusValue) .. suffix .. "</color>"
	end

	self._txtNum.text = text
end

return TacAttributeSourceItem
