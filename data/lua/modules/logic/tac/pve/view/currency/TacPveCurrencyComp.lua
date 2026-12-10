-- chunkname: @modules/logic/tac/pve/view/currency/TacPveCurrencyComp.lua

module("modules.logic.tac.pve.view.currency.TacPveCurrencyComp", package.seeall)

local TacPveCurrencyComp = class("TacPveCurrencyComp", LuaCompBase)

function TacPveCurrencyComp:ctor(viewRoot)
	self._viewRoot = viewRoot
end

function TacPveCurrencyComp:init(viewGO)
	self._txtCurrency = gohelper.findChildTextMesh(viewGO, "#txt_Currency")
	self._btnTips = gohelper.findChildButtonWithAudio(viewGO, "#btn_tips")
	self._goTips = gohelper.findChild(viewGO, "#go_tipsview")
	self._btnClose = gohelper.findChildButtonWithAudio(self._goTips, "#btn_close")

	local mask = self._btnClose.gameObject

	gohelper.addChild(self._viewRoot, mask)

	local maskTransform = mask.transform

	maskTransform.anchorMin = Vector2.zero
	maskTransform.anchorMax = Vector2.one
	maskTransform.offsetMin = Vector2.zero
	maskTransform.offsetMax = Vector2.zero

	local layout = gohelper.findChild(self._goTips, "#go_Container/layout")

	self._txtWinCoin = gohelper.findChildTextMesh(layout, "#go_descItem/txt_num")
	self._txtLoseCoin = gohelper.findChildTextMesh(layout, "#go_descItem2/txt_num")
	self._gainColor = self._txtWinCoin.color
	self._lossColor = self._txtLoseCoin.color

	self:_closeTips()
end

function TacPveCurrencyComp:onOpen()
	self._world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)

	self:addClickCb(self._btnTips, self._openTips, self)
	self:addClickCb(self._btnClose, self._closeTips, self)
	self:addEventCb(self._world, TacPveEvent.OnGoldChange_TacPve, self._refreshGold, self)
	self:_refreshGold()
end

function TacPveCurrencyComp:onClose()
	self:_closeTips()
	self:removeClickCb(self._btnTips)
	self:removeClickCb(self._btnClose)
	self:removeEventCb(self._world, TacPveEvent.OnGoldChange_TacPve, self._refreshGold, self)

	self._world = nil
end

function TacPveCurrencyComp:onDisable()
	self:_closeTips()
end

function TacPveCurrencyComp:_refreshGold()
	self._txtCurrency.text = tostring(self._world.currency.gold)
end

function TacPveCurrencyComp:_openTips()
	local nodeConfig = TacPveConfig.instance:getRouteNodeConfig(self._world.pveHandler.difficultyId, self._world.pveProcess.currentRound)

	self:_setCoinText(self._txtWinCoin, nodeConfig.earnCoin or 0)
	self:_setCoinText(self._txtLoseCoin, nodeConfig.earnCoinFail or 0)
	gohelper.setActive(self._goTips, true)
	gohelper.setActive(self._btnClose.gameObject, true)
end

function TacPveCurrencyComp:_setCoinText(txt, coin)
	txt.text = coin > 0 and "+" .. coin or tostring(coin)
	txt.color = coin < 0 and self._lossColor or self._gainColor
end

function TacPveCurrencyComp:_closeTips()
	gohelper.setActive(self._btnClose.gameObject, false)
	gohelper.setActive(self._goTips, false)
end

return TacPveCurrencyComp
