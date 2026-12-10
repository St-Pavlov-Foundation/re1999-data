-- chunkname: @modules/logic/vertinuiswitch/view/VertinUISkinMaterialTipViewBanner.lua

module("modules.logic.vertinuiswitch.view.VertinUISkinMaterialTipViewBanner", package.seeall)

local VertinUISkinMaterialTipViewBanner = class("VertinUISkinMaterialTipViewBanner", MainSceneSkinMaterialTipViewBanner)

function VertinUISkinMaterialTipViewBanner:onInitView()
	VertinUISkinMaterialTipViewBanner.super.onInitView(self)

	self._simageSceneLogo = gohelper.findChildSingleImage(self.viewGO, "left/banner/#go_bannerContent/#go_roominfoItem/image_frame/#go_SceneLogo")
	self._imageSceneLogo = gohelper.findChildImage(self.viewGO, "left/banner/#go_bannerContent/#go_roominfoItem/image_frame/#go_SceneLogo")
	self._txtSceneLogo = gohelper.findChildText(self.viewGO, "left/banner/#go_bannerContent/#go_roominfoItem/image_frame/#go_SceneLogo/titlebg/#txt_SceneLogo")
end

function VertinUISkinMaterialTipViewBanner:_createInfoItemUserDataTb_(goItem)
	local tb = self:getUserDataTb_()

	tb._go = goItem
	tb._gotag = gohelper.findChild(goItem, "#go_tag")
	tb._gotag2 = gohelper.findChild(goItem, "#go_tag2")
	tb._gotag3 = gohelper.findChild(goItem, "#go_tag3")
	tb._gotag4 = gohelper.findChild(goItem, "#go_tag4")
	tb._txtdesc = gohelper.findChildText(goItem, "txt_desc")
	tb._txtname = gohelper.findChildText(goItem, "txt_desc/txt_name")
	tb._simageinfobg = gohelper.findChildSingleImage(goItem, "#simage_pic")
	tb._btn = gohelper.findChildButtonWithAudio(goItem, "txt_desc/txt_name/#btn_Info")
	self._infoItemTbList = self._infoItemTbList or {}

	table.insert(self._infoItemTbList, tb)

	return tb
end

function VertinUISkinMaterialTipViewBanner:_updateInfoItemUI(itemUserDataTb, itemId, itemType)
	local tb = itemUserDataTb
	local config = ItemModel.instance:getItemConfig(itemType, itemId)

	tb._txtdesc.text = config.desc
	tb._txtname.text = config.name

	gohelper.setActive(tb._gotag, false)
	gohelper.setActive(tb._gotag2, false)
	gohelper.setActive(tb._gotag3, false)
	gohelper.setActive(tb._gotag4, true)
	self:_addClickSceneUI(tb._btn, itemId)

	local styleMo = VertinUISwitchModel.instance:getStyleMoByItemId(itemId)

	if styleMo then
		tb._uiSkinId = styleMo.id

		local skinCo = styleMo:getConfig()

		if skinCo and not string.nilorempty(skinCo.skinImage) then
			tb._simageinfobg:LoadImage(ResUrl.getMainSceneSwitchIcon(skinCo.skinImage))
		end
	end
end

function VertinUISkinMaterialTipViewBanner:onOpen()
	self._infoItemDataList = {}
	self._itemSubType = ItemModel.instance:getItemConfig(self.viewParam.type, self.viewParam.id).subType

	tabletool.addValues(self._infoItemDataList, self:_getItemDataList())
	self:_refreshUI()
	self:_startAutoSwitch()
end

function VertinUISkinMaterialTipViewBanner:_refreshUI()
	VertinUISkinMaterialTipViewBanner.super._refreshUI(self)

	self._txtSceneLogo.text = luaLang("vertin_classify_1")
end

function VertinUISkinMaterialTipViewBanner:_addClickSceneUI(btn, itemId)
	btn:RemoveClickListener()
	btn:AddClickListener(function()
		local styleMo = VertinUISwitchModel.instance:getStyleMoByItemId(itemId)

		if not styleMo then
			return
		end

		ViewMgr.instance:openView(ViewName.VertinUISwitchInfoView, {
			noInfoEffect = true,
			fromMaterialTip = true,
			styleId = styleMo.id
		})
	end, self)
end

return VertinUISkinMaterialTipViewBanner
