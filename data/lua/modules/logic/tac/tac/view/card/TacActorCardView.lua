-- chunkname: @modules/logic/tac/tac/view/card/TacActorCardView.lua

module("modules.logic.tac.tac.view.card.TacActorCardView", package.seeall)

local TacActorCardView = class("TacActorCardView", BaseView)

function TacActorCardView:onInitView()
	self._click = gohelper.getClick(self.viewGO)
end

function TacActorCardView:addEvents()
	self:addClickCb(self._click, self.closeThis, self)
end

function TacActorCardView:onOpen()
	local param = self.viewParam
	local resources = self.viewContainer:getSetting().otherRes
	local groupGO = self.viewContainer:getResInst(resources[2], self.viewGO, "actorGroupItem")

	gohelper.setActive(groupGO, false)

	local cardGO = self.viewContainer:getResInst(resources[1], self.viewGO, "card")

	gohelper.getClick(cardGO)

	local attrValueList, outlineColor

	if param.actor then
		attrValueList = {}

		for _, attribute in ipairs(TacEnum.ActorAttrList) do
			local config = TacBattleConfig.instance:getAttributeConfig(attribute)

			table.insert(attrValueList, param.actor.attr:getValue(attribute) * (config.isFixed and 100 or 1))
		end

		if param.actor.data.campId == TacBattleAssetEnum.CampId.Enemy then
			outlineColor = TacBattleEnum.ActorOutline.Enemy.color
		end
	end

	if param.showAttributeSources and param.actor then
		self:_initAttributeTips(cardGO)
	end

	self._card = MonoHelper.addNoUpdateLuaComOnceToGo(cardGO, TacActorCardItem, {
		displayOnly = true,
		config = TacBattleConfig.instance:getUnitConfig(param.chessType),
		level = param.level,
		flipX = param.flipX,
		outlineColor = outlineColor,
		attrValueList = attrValueList,
		actorGroupItem = groupGO,
		viewAbLoader = param.loader,
		tipPosition = TacEnum.FightSkillTipPos,
		pivot = CommonBuffTipEnum.Pivot.Right
	})

	self._card:refreshUI(true)
end

function TacActorCardView:_initAttributeTips(cardGO)
	self._tips = gohelper.findChild(cardGO, "#go_tipsview")

	gohelper.setActive(gohelper.findChild(self._tips, "#btn_close"), false)

	local layout = gohelper.findChild(self._tips, "#go_Container/#scroll_desc/viewport/content")
	local item = gohelper.findChild(layout, "#go_descItem")

	self._sourceList = GameFacade.createSimpleListComp(layout, GameFacade.createSimpleListParam(TacAttributeSourceItem, false), item, self.viewContainer)

	self:_showAttributeTips()
end

function TacActorCardView:_showAttributeTips()
	local actor = self.viewParam.actor

	if not actor.world then
		self:closeThis()

		return
	end

	local sources = TacActorCardAttributeSources.New(actor)

	gohelper.setActive(self._tips, true)
	self._sourceList:setData(sources:getAttributeRows())
	sources:printSources()
end

return TacActorCardView
