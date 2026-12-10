-- chunkname: @modules/logic/tac/tac/view/tech/TacEncounterItem.lua

module("modules.logic.tac.tac.view.tech.TacEncounterItem", package.seeall)

local TacEncounterItem = class("TacEncounterItem", SimpleListItem)

function TacEncounterItem:onInit(viewGO)
	self._simageBg = gohelper.findChildSingleImage(viewGO, "bg")
	self._txtName = gohelper.findChildTextMesh(viewGO, "#txt_Name")
	self._txtDesc = gohelper.findChildTextMesh(viewGO, "scroll_desc/viewport/#txt_desc")
	self._imageIcon = gohelper.findChildImage(viewGO, "#image_icon")
	self._goSelect = gohelper.findChild(viewGO, "#go_select")
	self._scrollDescClick = SLFramework.UGUI.UIClickListener.Get(gohelper.findChild(viewGO, "scroll_desc/viewport"))
	self._scrollDesc = gohelper.findChild(viewGO, "scroll_desc"):GetComponent(typeof(ZProj.LimitedScrollRect))
	self._anim = viewGO:GetComponent(typeof(UnityEngine.Animator))
	self.fixTmpBreakLine = MonoHelper.addNoUpdateLuaComOnceToGo(self._txtDesc.gameObject, FixTmpBreakLine)
end

function TacEncounterItem:onAddListeners()
	self:addClickCb(self._scrollDescClick, self._onClickItem, self)
end

function TacEncounterItem:onRemoveListeners()
	self:removeClickCb(self._scrollDescClick)
end

function TacEncounterItem:onItemShow(data)
	local encounterId = data.encounterId
	local config = TacOuterConfig.instance.encounterEffectConfig.configDict[encounterId]

	self._txtName.text = config.name
	self._txtDesc.text = config.desc

	self.fixTmpBreakLine:refreshTmpContent(self._txtDesc)
	UISpriteSetMgr.instance:setTacIconSprite(self._imageIcon, config.icon, true)

	if data.parentScrollGO then
		self._scrollDesc.parentGameObject = data.parentScrollGO
	end

	self._simageBg:LoadImage(ResUrl.getTacSingleBg("tac_cutscene_cardbg_" .. config.quality))
end

function TacEncounterItem:onSelectChange(isSelect)
	gohelper.setActive(self._goSelect, isSelect)
end

function TacEncounterItem:getAnimator()
	return self._anim
end

function TacEncounterItem:onDestroy()
	self._simageBg:UnLoadImage()
end

return TacEncounterItem
