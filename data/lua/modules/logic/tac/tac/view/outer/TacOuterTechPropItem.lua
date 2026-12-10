-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterTechPropItem.lua

module("modules.logic.tac.tac.view.outer.TacOuterTechPropItem", package.seeall)

local TacOuterTechPropItem = class("TacOuterTechPropItem", ListScrollCellExtend)

function TacOuterTechPropItem:onInitView()
	self._gotech = gohelper.findChild(self.viewGO, "go_tech")
	self._goTechItem = gohelper.findChild(self.viewGO, "go_tech/tactechitem")
	self._goencounter = gohelper.findChild(self.viewGO, "go_encounte")
	self._goEncounterItem = gohelper.findChild(self.viewGO, "go_encounte/tacencounteritem")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function TacOuterTechPropItem:addEvents()
	return
end

function TacOuterTechPropItem:removeEvents()
	return
end

function TacOuterTechPropItem:_editableInitView()
	return
end

function TacOuterTechPropItem:onUpdateMO(mo)
	if mo == nil then
		return
	end

	self.mo = mo

	self:_initComps()
	gohelper.setActive(self.viewGO, true)
	gohelper.setActive(self._gotech, self.mo.type == TacEnum.TechPropShowType.Tech)
	gohelper.setActive(self._goencounter, self.mo.type == TacEnum.TechPropShowType.Encounter)

	if self.mo.type == TacEnum.TechPropShowType.Tech then
		local temParam = {}

		temParam.techId = self.mo.config.id
		temParam.resLoader = self._view.viewContainer._abLoader
		temParam.parentScrollGO = self._view._csListScroll.gameObject

		self.techComp:showItem(temParam)
	elseif self.mo.type == TacEnum.TechPropShowType.Encounter then
		local encounterId = self.mo.config.id
		local temParam = {}

		temParam.encounterId = encounterId
		temParam.parentScrollGO = self._view._csListScroll.gameObject

		self.encounterComp:showItem(temParam)
	end
end

function TacOuterTechPropItem:_initComps()
	if self.techComp then
		return
	end

	local ctorParam = {
		viewContainer = self._view.viewContainer
	}

	self.techComp = MonoHelper.addNoUpdateLuaComOnceToGo(self._goTechItem, TacTechItem, ctorParam)
	self.encounterComp = MonoHelper.addNoUpdateLuaComOnceToGo(self._goEncounterItem, TacEncounterItem, ctorParam)
end

function TacOuterTechPropItem:getAnimator()
	if self.mo.type == TacEnum.TechPropShowType.Tech then
		return self.techComp:getAnimator()
	elseif self.mo.type == TacEnum.TechPropShowType.Encounter then
		return self.encounterComp:getAnimator()
	end

	return nil
end

function TacOuterTechPropItem:onDestroyView()
	return
end

return TacOuterTechPropItem
