-- chunkname: @modules/ProjModuleStart.lua

module("modules.ProjModuleStart", package.seeall)

local ProjModuleStart = class("ProjModuleStart")

function ProjModuleStart:start()
	logNormal("ProjModuleStart:start()!!!")
	self:addCrashsightSceneData()
	self:init()
end

function ProjModuleStart:init()
	self:addCrashsightResCheckerV()
	logNormal("ProjModuleStart:init()!!!")
	SDKDataTrackMgr.instance:track(SDKDataTrackMgr.EventName.resource_load)
	GameResMgr:InitAbDependencies(self.onAbDependenciesInited, self)
	BootLoadingView.instance:show(0.2, booterLang("loading_res"))
end

function ProjModuleStart:addCrashsightSceneData()
	local resourceName = SLFramework.GameUpdate.HotUpdateInfoMgr.LocalResVersionStr

	CrashSightAgent.AddSceneData("K#resVersion", resourceName)
end

function ProjModuleStart:addCrashsightResCheckerV()
	local markVersion = ResCheckMgr.instance:GetOutVersion()

	if string.nilorempty(markVersion) then
		markVersion = "0"
	end

	CrashSightAgent.AddSceneData("K#resCheckerV", markVersion)
end

function ProjModuleStart:onAbDependenciesInited()
	logNormal("ProjModuleStart:onAbDependenciesInited()!!!")
	GameResMgr:InitAssetsAlias(self.onAssetsAliasInited, self)
end

function ProjModuleStart:onAssetsAliasInited()
	logNormal("ProjModuleStart:onAssetsAliasInited()!!!")
	self:initFramework()
	self:initModuleLogic()
end

function ProjModuleStart:initFramework()
	addGlobalModule("framework.require_framework")
	addGlobalModule("modules.setting.require_proto")
	addGlobalModule("modules.setting.require_modules")
	TaskDispatcher.init()
	FrameworkExtend.init()
end

function ProjModuleStart:initModuleLogic()
	GameBranchMgr.instance:init(3, 10)

	local moduleMvc = addGlobalModule("modules.setting.module_mvc", "module_mvc")

	ModuleMgr.instance:init(moduleMvc, self._onModuleIniFinish, self)
end

function ProjModuleStart:_onModuleIniFinish()
	if BootLoadingView.instance.hasClickFix then
		return
	end

	addGlobalModule("modules.setting.module_views_preloader", "module_views_preloader")

	local moduleViews = addGlobalModule("modules.setting.module_views", "module_views")

	ViewMgr.instance:init(moduleViews)
	FullScreenViewLimitMgr.instance:init()
	SLFramework.TimeWatch.Instance:Start()

	if isDebugBuild then
		LuaProfilerController.instance:luaMemoryCalBegin()
	end

	ConfigMgr.instance:loadConfigs(self._onAllConfigLoaded, self, false)
end

function ProjModuleStart:_onAllConfigLoaded()
	LangSettings.instance:init()
	LangSettings.instance:loadLangConfig(self._onLangConfigLoaded, self)
end

function ProjModuleStart:_onLangConfigLoaded()
	if BootLoadingView.instance.hasClickFix then
		return
	end

	local loadTypeStr = GameResMgr.IsFromEditorDir and "direct" or "bundle"
	local isAllToOne = ConfigMgr.instance._isAllToOne and "allToOne" or "oneToOne"

	logNormal(loadTypeStr .. " " .. isAllToOne .. " load configs cost time: " .. SLFramework.TimeWatch.Instance:Watch() .. " s")
	LangSettings.instance:init()
	SLFramework.LanguageMgr.Instance:Init(self._onLangSettingsInit, self)
end

function ProjModuleStart:_onLangSettingsInit()
	if BootLoadingView.instance.hasClickFix then
		return
	end

	logNormal("_onLangSettingsInit, 多语言资源列表加载完成！")
	ConstResLoader.instance:startLoad(self._onConstResLoaded, self)
end

function ProjModuleStart:_onConstResLoaded()
	if BootLoadingView.instance.hasClickFix then
		return
	end

	logNormal("OnConstResLoaded, 常驻内存的资源加载完毕了！")
	SLFramework.LanguageMgr.Instance:RegisterLangImageSetter(self._loadLangImage, self)
	SLFramework.LanguageMgr.Instance:RegisterLangSpriteSetImageSetter(self._loadLangSpriteSetImage, self)
	SLFramework.LanguageMgr.Instance:RegisterLangTxtSetter(self._loadLangTxt, self)
	SLFramework.LanguageMgr.Instance:RegisterLangCaptionsSetter(self._loadLangCaptions, self)
	AudioMgr.instance:init(self._onAudioInited, self)
end

function ProjModuleStart:_onAudioInited(ret)
	if BootLoadingView.instance.hasClickFix then
		return
	end

	if not ret then
		logError("ProjModuleStart._onAudioInited ret = " .. tostring(ret))
	end

	AudioMgr.instance:initSoundVolume()
	AudioMgr.instance:changeEarMode()
	BootLoadingView.instance:show(0.99, booterLang("loading_res"))
	CameraMgr.instance:initCamera(self._onCameraInit, self)
end

function ProjModuleStart:_onCameraInit()
	if BootLoadingView.instance.hasClickFix then
		return
	end

	GameGlobalMgr.instance:initLangFont()
	VoiceChooseMgr.instance:start(self._onVoiceChoose, self)
end

function ProjModuleStart:_onVoiceChoose()
	if BootLoadingView.instance.hasClickFix then
		return
	end

	logNormal("_onVoiceChoose！")
	self:startLogic()
end

function ProjModuleStart:_loadLangImage(singleImage, refPath)
	singleImage:LoadImage(refPath)
end

function ProjModuleStart:_loadLangSpriteSetImage(singleImage, refPath, refSpriteName)
	singleImage:LoadImage(refPath, refSpriteName)
end

function ProjModuleStart:_loadLangTxt(txtCom, langId)
	if txtCom and txtCom.text then
		txtCom.text = luaLang(langId)
	end
end

function ProjModuleStart:_loadLangCaptions(captionsCom, langType, needActiveLangList)
	if needActiveLangList then
		local curLang = LangSettings.instance:getCurLang()

		for i = 1, needActiveLangList.Length do
			if needActiveLangList[i - 1] == curLang then
				gohelper.setActive(captionsCom.gameObject, true)

				return
			end
		end
	end

	gohelper.setActive(captionsCom.gameObject, LangSettings.instance:langCaptionsActive())
end

function ProjModuleStart:startLogic()
	if BootLoadingView.instance.hasClickFix then
		return
	end

	local moduleCmds = addGlobalModule("modules.setting.module_cmd", "module_cmd")

	ServerTime.init()
	LuaSocketMgr.instance:init(system_cmd, moduleCmds)
	PreReciveLogicMsg.instance:init()
	GameSceneMgr.instance:init()
	GameGlobalMgr.instance:init()
	NavigateMgr.instance:init()
	ConnectAliveMgr.instance:init()
	IconMaterialMgr.instance:init()
	ActivityLiveMgr.instance:init()
	EnterActivityViewOnExitFightSceneHelper.activeExtend()
	ConnectAliveMgr.instance:setNonResendCmds({
		24032
	})
	BootLoadingView.instance:show(1, booterLang("loading_res_complete"))
	BootLoadingView.instance:addEventListeners()
	SDKDataTrackMgr.instance:trackResourceLoadFinishEvent(SDKDataTrackMgr.Result.success)
	StatViewController.instance:init()
	GameBranchMgr.instance:inject()

	local checkKey = PlayerPrefsKey.ProjModuleStart_Check_Clear
	local checkValue = PlayerPrefsHelper.getNumber(checkKey, 0)
	local checkValue_0 = PlayerPrefsHelper.getString(PlayerPrefsKey.ProjModuleStart_Check_Clear_booter, "")

	if SLFramework.FrameworkSettings.IsEditor == false and (VersionUtil.isVersionLess("4.2.0") and checkValue == 0 or checkValue_0 == "") then
		require("tolua.reflection")
		tolua.loadassembly("SL_AS")

		local fileDownloadService_type = tolua.findtype("SLFramework.GameUpdate.FileDownloadService")
		local tempBootrePproperty = tolua.getproperty(fileDownloadService_type, "TempBootresName")
		local tempBootresName = tempBootrePproperty:Get(nil, nil)
		local tempBootResPath = SLFramework.FrameworkSettings.PersistentResRootDir .. "/" .. tempBootresName
		local tempPath = SLFramework.FrameworkSettings.PersistentResRootDir .. "/tempBootres.dat"

		if SLFramework.FileHelper.IsFileExists(tempBootResPath) then
			SLFramework.FileHelper.MoveFile(tempBootResPath, tempPath)
		end

		SLFramework.ResChecker.Instance:GetUnusedResSize({})
		SLFramework.ResChecker.Instance:DelUnusedRes(1)
		PlayerPrefsHelper.setNumber(checkKey, 1)
		PlayerPrefsHelper.setString(PlayerPrefsKey.ProjModuleStart_Check_Clear_booter, "1")
		PlayerPrefsHelper.flush()
		PlayerPrefsHelper.save()

		if SLFramework.FileHelper.IsFileExists(tempPath) then
			SLFramework.FileHelper.MoveFile(tempPath, tempBootResPath)
		end

		MessageBoxController.instance:showSystemMsgBoxByStr("冗余资源清理完成，点击确认重启游戏", MsgBoxEnum.BoxType.Yes, function()
			if BootNativeUtil.isAndroid() then
				if SDKMgr.restartGame ~= nil then
					SDKMgr.instance:restartGame()
				else
					ProjBooter.instance:quitGame()
				end
			else
				ProjBooter.instance:quitGame()
			end
		end)
	else
		BootLoadingView.instance:playClose()
		TaskDispatcher.runDelay(function()
			LoginController.instance:login()
		end, nil, 0.167)
	end
end

ProjModuleStart.instance = ProjModuleStart.New()

ProjModuleStart.instance:start()

return ProjModuleStart
