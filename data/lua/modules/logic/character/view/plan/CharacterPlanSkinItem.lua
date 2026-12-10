-- chunkname: @modules/logic/character/view/plan/CharacterPlanSkinItem.lua

module("modules.logic.character.view.plan.CharacterPlanSkinItem", package.seeall)

local CharacterPlanSkinItem = class("CharacterPlanSkinItem", ListScrollCellExtend)

function CharacterPlanSkinItem:onInitView()
	self._singleImg = gohelper.findChildSingleImage(self.viewGO, "heroskin")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function CharacterPlanSkinItem:addEvents()
	return
end

function CharacterPlanSkinItem:removeEvents()
	return
end

function CharacterPlanSkinItem:_editableInitView()
	self._singleImg = gohelper.findChildSingleImage(self.viewGO, "heroskin")
end

function CharacterPlanSkinItem:_editableAddEvents()
	return
end

function CharacterPlanSkinItem:_editableRemoveEvents()
	return
end

function CharacterPlanSkinItem:onUpdateMO(mo)
	self._mo = mo

	self._singleImg:LoadImage(ResUrl.getHeadIconMiddle(mo.skin))
end

function CharacterPlanSkinItem:onSelect(isSelect)
	return
end

function CharacterPlanSkinItem:onDestroyView()
	self._singleImg:UnLoadImage()
end

return CharacterPlanSkinItem
