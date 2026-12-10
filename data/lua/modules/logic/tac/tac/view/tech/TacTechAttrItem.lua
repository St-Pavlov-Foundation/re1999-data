-- chunkname: @modules/logic/tac/tac/view/tech/TacTechAttrItem.lua

module("modules.logic.tac.tac.view.tech.TacTechAttrItem", package.seeall)

local TacTechAttrItem = class("TacTechAttrItem", SimpleListItem)

function TacTechAttrItem:onInit(viewGO)
	self._imageIcon = gohelper.findChildImage(viewGO, "#txt_name/#image_icon")
	self._txtName = gohelper.findChildTextMesh(viewGO, "#txt_name")
	self._txtRatio = gohelper.findChildTextMesh(viewGO, "#txt_ratio")
end

function TacTechAttrItem:onItemShow(data)
	local config = TacBattleConfig.instance:getAttributeConfig(data.attribute)

	self._txtName.text = config.name

	local hasIcon = not string.nilorempty(config.icon)

	gohelper.setActive(self._imageIcon.gameObject, hasIcon)

	if hasIcon then
		UISpriteSetMgr.instance:setTacIconSprite(self._imageIcon, config.icon)
	end

	local isPercent = config.isFixed or data.modifierType == TacGasAssetEnum.AttributeModifierType.Percent or data.modifierType == TacGasAssetEnum.AttributeModifierType.BasePercent
	local value = data.value * (isPercent and 100 or 1)
	local text = (value >= 0 and "+" or "") .. string.format("%g", value)

	self._txtRatio.text = isPercent and text .. "%" or text
end

return TacTechAttrItem
