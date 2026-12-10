-- chunkname: @projbooter/ui/BootVoiceNewView.lua

module("projbooter.ui.BootVoiceNewView", package.seeall)

local BootVoiceNewView = class("BootVoiceNewView")
local StateKey = "BootVoiceViewState"
local CacheKey = "BootVoiceDownloadChoice"
local Downloading, DownloadDone = "1", "2"
local state_selectMode = 1
local state_selectRes = 2
local state_selectCheck = 3
local Mode_Full = 1
local Mode_Lite = 2
local TextComp = typeof(UnityEngine.UI.Text)
local AnimatorComp = typeof(UnityEngine.Animator)
local FindChildComponent = SLFramework.GameObjectHelper.FindChildComponent
local setActive = SLFramework.GameObjectHelper.SetActive
local all_split_chapter_list = {}

for i = 2, 99 do
	local resType = "chapter" .. i

	table.insert(all_split_chapter_list, resType)
end

function BootVoiceNewView:getDownloadChoices()
	if not self._choiceStr then
		self._choiceStr = UnityEngine.PlayerPrefs.GetString(CacheKey, "")
	end

	if not string.nilorempty(self._choiceStr) then
		return string.split(self._choiceStr, "#")
	end

	return {}
end

function BootVoiceNewView:setDownloadChoices(choicesTb)
	self._choiceStr = table.concat(choicesTb, "#")
end

function BootVoiceNewView:saveDownloadChoices()
	UnityEngine.PlayerPrefs.SetString(CacheKey, self._choiceStr)
	UnityEngine.PlayerPrefs.Save()

	local downloadChoices = self:getDownloadChoices()
	local HDIndex = tabletool.indexOf(downloadChoices, "res-HD")

	if HDIndex then
		table.remove(downloadChoices, HDIndex)
		HotUpdateOptionPackageMgr.instance:addLocalPackSetName(HotUpdateOptionPackageMgr.BigType.HD)
	end

	HotUpdateOptionPackageMgr.instance:addLocalLangPackSetNames(downloadChoices)

	if self._selectMode == Mode_Full then
		HotUpdateOptionPackageMgr.instance:addLocalPackSetNames(all_split_chapter_list)
	end
end

function BootVoiceNewView:isNeverOpen()
	return UnityEngine.PlayerPrefs.GetString(StateKey, "0") == "0"
end

function BootVoiceNewView:isDownloading()
	return UnityEngine.PlayerPrefs.GetString(StateKey, "0") == Downloading
end

function BootVoiceNewView:isFirstDownloadDone()
	return UnityEngine.PlayerPrefs.GetString(StateKey, "0") == DownloadDone
end

function BootVoiceNewView:setDownloading()
	if not self:isDownloading() then
		UnityEngine.PlayerPrefs.SetString(StateKey, Downloading)
		UnityEngine.PlayerPrefs.Save()
	end
end

function BootVoiceNewView:setFirstDownloadDone()
	if not self:isFirstDownloadDone() then
		UnityEngine.PlayerPrefs.SetString(StateKey, DownloadDone)
		UnityEngine.PlayerPrefs.Save()
	end
end

function BootVoiceNewView:show(callback, callbackObj)
	self._downloadSizeCallback = callback
	self._downloadSizeCallbackObj = callbackObj

	if self:isNeverOpen() then
		self:showChoose()

		return
	else
		self:_onFinish()
	end
end

function BootVoiceNewView:showChoose()
	self._nowState = state_selectRes
	self._go = BootResMgr.instance:getVoiceViewGo()

	self._go.transform:SetAsLastSibling()
	self._go:SetActive(true)

	self._rootTr = self._go.transform

	self:_initView()
	self:_setState()
	SDKDataTrackMgr.instance:track(SDKDataTrackMgr.EventName.voice_pack_UI_manager)
end

function BootVoiceNewView:showDownloadSize()
	self._nowState = state_selectCheck
	self._go = BootResMgr.instance:getVoiceViewGo()

	self._go.transform:SetAsLastSibling()
	self._go:SetActive(true)

	self._rootTr = self._go.transform

	self:_initView()

	if self._firstClickNextTime then
		UpdateBeat:Add(self._onFrame, self)
	else
		self:_setState()
		self:_initDownloadSize()
		self:_playAnim("go_seconcheck")
	end
end

function BootVoiceNewView:isShow()
	return self._go and self._go.activeInHierarchy
end

function BootVoiceNewView:hide()
	if self._go then
		self._go:SetActive(false)
	end
end

function BootVoiceNewView:_onFrame()
	local now = Time.time

	if now - self._firstClickNextTime < 0.5 then
		return
	end

	if not self._playDownloadSizeTime then
		self._playDownloadSizeTime = Time.time

		self:_playAnim("go_getinformation")
	elseif now - self._playDownloadSizeTime > 0.1667 then
		self._nowState = state_selectRes

		self:_setState()
		self:_initDownloadSize()
		UpdateBeat:Remove(self._onFrame, self)
	end
end

function BootVoiceNewView:_initView()
	self._nowState = state_selectMode
	self._selectMode = Mode_Full

	setActive(self._go, true)

	local btnBack = self._rootTr:Find("view/btn/#btn_back").gameObject
	local btnNext = self._rootTr:Find("view/btn/#btn_next").gameObject
	local btnDownload = self._rootTr:Find("view/btn/#btn_downloadall").gameObject
	local btnLock = self._rootTr:Find("view/btn/#btn_lock").gameObject

	self._btnBack = SLFramework.UGUI.ButtonWrap.Get(btnBack)
	self._btnNext = SLFramework.UGUI.ButtonWrap.Get(btnNext)
	self._btnDownload = SLFramework.UGUI.ButtonWrap.Get(btnDownload)
	self._btnLock = SLFramework.UGUI.ButtonWrap.Get(btnLock)

	self._btnBack:AddClickListener(self._onClickBack, self)
	self._btnNext:AddClickListener(self._onClickNext, self)
	self._btnDownload:AddClickListener(self._onClickDownload, self)

	self._firstSelectModeGO = self._rootTr:Find("view/#go_selectmode").gameObject
	self._firstChooseGO = self._rootTr:Find("view/#go_firstchoose").gameObject
	self._secondCheckGO = self._rootTr:Find("view/#go_secondcheck").gameObject
	self._selectModeSelectGO = self._rootTr:Find("view/bg/#go_Title/select_mode/icon1").gameObject
	self._selectModeUnselectGO = self._rootTr:Find("view/bg/#go_Title/select_mode/icon2").gameObject
	self._firstSelectGO = self._rootTr:Find("view/bg/#go_Title/first/light").gameObject
	self._firstSelectGO_select = self._rootTr:Find("view/bg/#go_Title/first/light/icon").gameObject
	self._firstSelectGO_down = self._rootTr:Find("view/bg/#go_Title/first/light/icon_down").gameObject
	self._firstUnselectGO = self._rootTr:Find("view/bg/#go_Title/first/dark").gameObject
	self._secondSelectGO = self._rootTr:Find("view/bg/#go_Title/second/light").gameObject
	self._secondUnselectGO = self._rootTr:Find("view/bg/#go_Title/second/dark").gameObject
	self._animator = self._go:GetComponent(AnimatorComp)

	local txtSelectMode = FindChildComponent(self._go, "view/bg/#go_Title/select_mode", TextComp)
	local txtFirstLight = FindChildComponent(self._go, "view/bg/#go_Title/first/light", TextComp)
	local txtFirstDark = FindChildComponent(self._go, "view/bg/#go_Title/first/dark", TextComp)
	local txtSecondLight = FindChildComponent(self._go, "view/bg/#go_Title/second/light", TextComp)
	local txtSecondDark = FindChildComponent(self._go, "view/bg/#go_Title/second/dark", TextComp)
	local txtDefaultDownloadLangTips = FindChildComponent(self._go, "view/#go_firstchoose/#txt_desc", TextComp)

	txtSelectMode.text = booterLang("select_model")
	txtFirstLight.text = booterLang("select_lang")
	txtFirstLight.text = booterLang("select_lang")
	txtFirstDark.text = booterLang("select_lang")
	txtSecondLight.text = booterLang("check_update")
	txtSecondDark.text = booterLang("check_update")

	local defaultLang = GameConfig:GetDefaultLangShortcut()

	txtDefaultDownloadLangTips.text = booterLang("default_download_lang_tips_" .. defaultLang)

	local txtNext = FindChildComponent(self._go, "view/btn/#btn_next/Text", TextComp)
	local txtBack = FindChildComponent(self._go, "view/btn/#btn_back/Text", TextComp)
	local txtDownload1 = FindChildComponent(self._go, "view/btn/#btn_downloadall/Text", TextComp)
	local txtDownload2 = FindChildComponent(self._go, "view/btn/#btn_lock/Text", TextComp)

	txtNext.text = booterLang("next_step")
	txtBack.text = booterLang("back_step")
	txtDownload1.text = booterLang("download")
	txtDownload2.text = booterLang("download")

	self:_initSelectMode()
end

function BootVoiceNewView:_initSelectMode()
	self._selectModeGOList = {}
	self._selectModeClickList = {}

	local contentTr = self._rootTr:Find("view/#go_selectmode/#scroll_content/viewport/content")
	local itemTr = contentTr:Find("item")
	local list = {
		"FullPackage",
		"LitePackage"
	}
	local defaultLang = GameConfig:GetDefaultVoiceShortcut()
	local baseSize = tonumber(tostring(ResCheckMgr.instance:GetUnmatchResSize({
		SLFramework.ResChecker.KEY_BASE_RES
	})))

	for i = 1, #list do
		local packType = list[i]
		local item = i == 1 and itemTr or SLFramework.GameObjectHelper.FindChild(contentTr.gameObject, "item" .. i)

		item = item or SLFramework.GameObjectHelper.CloneInPlace(itemTr.gameObject, "item" .. i)

		local itemGO = item.gameObject
		local selectGO = SLFramework.GameObjectHelper.FindChild(itemGO, "#go_select")

		table.insert(self._selectModeGOList, selectGO)
		setActive(selectGO, i == self._selectMode)

		local click = SLFramework.UGUI.UIClickListener.Get(itemGO)

		click:AddClickListener(self._onClickModelItem, self, i)
		table.insert(self._selectModeClickList, click)

		local txtTitle = FindChildComponent(itemGO, "#txt_title", TextComp)
		local txtDesc = FindChildComponent(itemGO, "#txt_dec", TextComp)
		local resTypeList = {}

		if packType == "FullPackage" then
			local tempList = {}

			for i, resType in ipairs(all_split_chapter_list) do
				table.insert(resTypeList, HotUpdateOptionPackageMgr.instance:formatLangPackName("res", resType))
				table.insert(resTypeList, HotUpdateOptionPackageMgr.instance:formatLangPackName("media", resType))
			end
		end

		local size = tonumber(tostring(ResCheckMgr.instance:GetUnmatchResSize(resTypeList)))

		size = size + baseSize
		txtTitle.text = string.format(booterLang(packType), self:_fixSizeStr(size))
		txtDesc.text = booterLang(packType .. "_desc")
	end
end

function BootVoiceNewView:_initChoose()
	self._selectGOList = {}
	self._selectClickList = {}

	local contentTr = self._rootTr:Find("view/#go_firstchoose/#scroll_content/viewport/content")
	local itemTr = contentTr:Find("item")

	self._supportLangList = HotUpdateVoiceMgr.instance:getSupportVoiceLangs()

	table.insert(self._supportLangList, "res-HD")

	local defaultLang = GameConfig:GetDefaultVoiceShortcut()

	for i = 1, #self._supportLangList do
		local lang = self._supportLangList[i]
		local item = i == 1 and itemTr or SLFramework.GameObjectHelper.FindChild(contentTr.gameObject, "item" .. i)

		item = item or SLFramework.GameObjectHelper.CloneInPlace(itemTr.gameObject, "item" .. i)

		local itemGO = item.gameObject
		local selectGO = SLFramework.GameObjectHelper.FindChild(itemGO, "#go_select")
		local selectIconGO = SLFramework.GameObjectHelper.FindChild(selectGO, "icon")

		table.insert(self._selectGOList, selectGO)

		local tipsGO = SLFramework.GameObjectHelper.FindChild(itemGO, "#go_tips")

		if HotUpdateVoiceMgr.ForceSelect[lang] or lang == defaultLang then
			setActive(selectGO, true)
			setActive(tipsGO, true)
			setActive(selectIconGO, false)

			FindChildComponent(tipsGO, "dec", TextComp).text = booterLang("default_download")
		else
			local choices = self:getDownloadChoices()
			local hasChoose = tabletool.indexOf(choices, lang) ~= nil

			setActive(selectGO, hasChoose)
			setActive(tipsGO, false)
			setActive(selectIconGO, true)

			local click = SLFramework.UGUI.UIClickListener.Get(itemGO)

			click:AddClickListener(self._onClickItem, self, i)
			table.insert(self._selectClickList, click)
		end

		local txtTitle = FindChildComponent(itemGO, "#txt_title", TextComp)
		local txtDesc = FindChildComponent(itemGO, "#txt_dec", TextComp)
		local size = self:_getLangSize(lang)

		if HotUpdateVoiceMgr.IsGuoFu and size == 0 and lang == HotUpdateVoiceMgr.LangEn then
			size = self:_getLangSize(HotUpdateVoiceMgr.LangZh)
		end

		if self._selectMode == Mode_Full then
			for i, resType in ipairs(all_split_chapter_list) do
				local resTypeName = HotUpdateOptionPackageMgr.instance:formatLangPackName(lang, resType)

				size = size + tonumber(tostring(ResCheckMgr.instance:GetUnmatchResSize({
					resTypeName
				})))
			end
		end

		if size > 0 then
			txtTitle.text = booterLang(lang .. "_voice") .. string.format(" (%s)", self:_fixSizeStr(size))
		else
			txtTitle.text = booterLang(lang .. "_voice")
		end

		txtDesc.text = booterLang(lang .. "_voice_desc")
	end
end

function BootVoiceNewView:_getLangSize(lang)
	return tonumber(tostring(ResCheckMgr.instance:GetUnmatchResSize({
		lang
	})))
end

function BootVoiceNewView:_initDownloadSize(selectLangs)
	local totalSize = self:_getNeedDownloadSize(selectLangs)
	local txtTips = FindChildComponent(self._go, "view/#go_secondcheck/#txt_tips", TextComp)
	local txtWifi = FindChildComponent(self._go, "view/#go_secondcheck/#txt_desc", TextComp)
	local txtDownload = FindChildComponent(self._go, "view/btn/#btn_downloadall/Text", TextComp)

	if totalSize > 0 then
		local sizeStr = string.format("<color=#bb541d>%s</color>", self:_fixSizeStr(totalSize))

		txtTips.text = string.format(booterLang("hotupdate_info"), sizeStr)
		txtWifi.text = booterLang("recommend_wifi")
		txtDownload.text = booterLang("download")

		setActive(txtWifi.gameObject, true)
	else
		txtTips.text = booterLang("zero_hotupdate_size")
		txtDownload.text = booterLang("sure")

		setActive(txtWifi.gameObject, false)
	end
end

function BootVoiceNewView:_getNeedDownloadSize(resTypeList)
	if resTypeList == nil then
		resTypeList = {}

		local allLocalLang = ResCheckMgr.instance:getAllLocalLang()
		local useDLC, allDLCLocalLang = ResCheckMgr.instance:getDLCInfo(allLocalLang)

		for i, v in ipairs(allLocalLang) do
			table.insert(resTypeList, v)
		end

		for i, v in ipairs(allDLCLocalLang) do
			table.insert(resTypeList, v)
		end
	elseif self._selectMode == Mode_Full then
		local tempList = {}

		for i, resType in ipairs(all_split_chapter_list) do
			table.insert(tempList, HotUpdateOptionPackageMgr.instance:formatLangPackName("res", resType))
			table.insert(tempList, HotUpdateOptionPackageMgr.instance:formatLangPackName("media", resType))

			for i, v in ipairs(resTypeList) do
				if v ~= "res-HD" then
					table.insert(tempList, HotUpdateOptionPackageMgr.instance:formatLangPackName(v, resType))
				end
			end
		end

		for _, v in ipairs(tempList) do
			table.insert(resTypeList, v)
		end
	end

	table.insert(resTypeList, SLFramework.ResChecker.KEY_BASE_RES)

	return tonumber(tostring(ResCheckMgr.instance:GetUnmatchResSize(resTypeList)))
end

function BootVoiceNewView:_initGetInfoTips()
	self:updateTips()

	local txtWifi = FindChildComponent(self._go, "view/#go_secondcheck/#txt_desc", TextComp)

	setActive(txtWifi.gameObject, false)
end

function BootVoiceNewView:updateTips()
	if self._go then
		local txtTips = FindChildComponent(self._go, "view/#go_secondcheck/#txt_tips", TextComp)

		if HotUpdateMgr.instance:getFailAlertCount() > 0 then
			local failCountStr = string.format("(%d)", HotUpdateMgr.instance:getFailAlertCount())

			txtTips.text = booterLang("hotupdate_getinfo") .. failCountStr
		else
			txtTips.text = booterLang("hotupdate_getinfo")
		end
	end
end

function BootVoiceNewView:_setState()
	setActive(self._firstSelectModeGO, self._nowState == state_selectMode)
	setActive(self._selectModeSelectGO, self._nowState == state_selectMode)
	setActive(self._selectModeUnselectGO, self._nowState > state_selectMode)
	setActive(self._firstChooseGO, self._nowState == state_selectRes)
	setActive(self._firstSelectGO, self._nowState >= state_selectRes)
	setActive(self._firstSelectGO_select, self._nowState <= state_selectRes)
	setActive(self._firstSelectGO_down, self._nowState > state_selectRes)
	setActive(self._firstUnselectGO, self._nowState < state_selectRes)
	setActive(self._secondCheckGO, self._nowState == state_selectCheck)
	setActive(self._secondSelectGO, self._nowState == state_selectCheck)
	setActive(self._secondUnselectGO, self._nowState ~= state_selectCheck)

	local isDownloading = self:isDownloading()

	setActive(self._btnBack.gameObject, self._nowState > state_selectMode)
	setActive(self._btnNext.gameObject, self._nowState < state_selectCheck)
	setActive(self._btnDownload.gameObject, self._nowState == state_selectCheck)
	setActive(self._btnLock.gameObject, false)
end

function BootVoiceNewView:_playAnim(stateName)
	if self._animator then
		self._animator:Play(stateName, 0, 0)
	end
end

function BootVoiceNewView:_onClickModelItem(index)
	self._selectMode = index

	for i, v in ipairs(self._selectModeGOList) do
		setActive(v, i == self._selectMode)
	end
end

function BootVoiceNewView:_onClickItem(i)
	local selectGO = self._selectGOList[i]

	if selectGO then
		setActive(selectGO, not selectGO.activeSelf)
	end
end

function BootVoiceNewView:_onClickBack()
	self._nowState = self._nowState - 1

	UpdateBeat:Remove(self._onFrame, self)

	if self._nowState == state_selectRes then
		self:_initChoose()
		self:_playAnim("go_firstchoose")
	else
		self:_initSelectMode()
	end

	self:_setState()
end

function BootVoiceNewView:_onClickNext()
	self._nowState = self._nowState + 1

	if self._nowState == state_selectCheck then
		local selectLangs = {}

		for i = 1, #self._supportLangList do
			local selectGO = self._selectGOList[i]

			if selectGO and selectGO.activeSelf then
				table.insert(selectLangs, self._supportLangList[i])
			end
		end

		self:setDownloadChoices(selectLangs)
		self:_playAnim("go_seconcheck")

		if not self._firstClickNextTime then
			self._firstClickNextTime = Time.time
		end

		self:_initDownloadSize(selectLangs)
	else
		self:_initChoose()
	end

	self:_setState()
end

function BootVoiceNewView:_onClickDownload()
	local data = {}

	data.entrance = "first_open"
	data.update_amount = self:_fixSizeMB(HotUpdateVoiceMgr.instance:getNeedDownloadSize())
	data.download_voice_pack_list = self:getDownloadChoices()
	data.current_voice_pack_list = {
		GameConfig:GetCurVoiceShortcut()
	}

	SDKDataTrackMgr.instance:trackVoicePackDownloadConfirm(data)
	UpdateBeat:Remove(self._onFrame, self)
	self:setDownloading()
	self:saveDownloadChoices()
	self._go:SetActive(false)
	self:_onFinish()
end

function BootVoiceNewView:_onFinish()
	local cb = self._downloadSizeCallback
	local cbObj = self._downloadSizeCallbackObj

	self._downloadSizeCallback = nil
	self._downloadSizeCallbackObj = nil

	cb(cbObj)
end

function BootVoiceNewView:dispose()
	UpdateBeat:Remove(self._onFrame, self)

	if self._go then
		self._btnBack:RemoveClickListener()
		self._btnNext:RemoveClickListener()
		self._btnDownload:RemoveClickListener()
		UnityEngine.GameObject.Destroy(self._go)

		self._go = nil
	end

	if self._selectClickList then
		for i = #self._selectClickList, 1, -1 do
			local click = self._selectClickList[i]

			click:RemoveClickListener()

			self._selectClickList[i] = nil
		end

		self._selectClickList = nil
	end

	if self._selectModeClickList then
		for i = #self._selectModeClickList, 1, -1 do
			local click = self._selectModeClickList[i]

			click:RemoveClickListener()

			self._selectModeClickList[i] = nil
		end

		self._selectModeClickList = nil
	end

	for key, value in pairs(self) do
		if type(value) == "userdata" then
			rawset(self, key, nil)
		end
	end
end

function BootVoiceNewView:_fixSizeStr(size)
	local ret = size / HotUpdateMgr.MB_SIZE
	local units = "MB"

	if ret < 1 then
		ret = size / HotUpdateMgr.KB_SIZE
		units = "KB"
	end

	ret = ret - ret % 0.01

	return string.format("%.2f %s", ret, units)
end

function BootVoiceNewView:_fixSizeMB(size)
	local ret = size / HotUpdateMgr.MB_SIZE

	return ret - ret % 0.01
end

BootVoiceNewView.instance = BootVoiceNewView.New()

return BootVoiceNewView
