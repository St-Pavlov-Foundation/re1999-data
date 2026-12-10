-- chunkname: @modules/logic/settings/defines/SettingsEnum.lua

module("modules.logic.settings.defines.SettingsEnum", package.seeall)

local SettingsEnum = _M

SettingsEnum.ShowType = {
	Push = 4,
	LimitedRoleEffect = 2,
	Udimo = 5,
	RecordVideo = 1,
	KeyMap = 3
}
SettingsEnum.CategoryId = {
	Game = 7,
	Language = 6,
	DLC = 9,
	Sound = 4,
	Graphic = 3,
	KeyMap = 1,
	Fight = 8,
	Push = 5,
	Account = 2
}
SettingsEnum.CategoryList = {
	{
		name = "key_binding",
		subname = "KEYMAP",
		id = SettingsEnum.CategoryId.KeyMap,
		openIds = {},
		showIds = {
			SettingsEnum.ShowType.KeyMap
		}
	},
	{
		name = "account",
		subname = "ACCOUNT",
		id = SettingsEnum.CategoryId.Account,
		openIds = {}
	},
	{
		name = "graphic",
		subname = "GRAPHIC",
		hideOnGamepadModle = true,
		id = SettingsEnum.CategoryId.Graphic,
		openIds = {}
	},
	{
		name = "sound",
		subname = "SOUND",
		id = SettingsEnum.CategoryId.Sound,
		openIds = {}
	},
	{
		name = "settings_push",
		subname = "PUSH",
		id = SettingsEnum.CategoryId.Push,
		openIds = {},
		showIds = {
			SettingsEnum.ShowType.Push
		}
	},
	{
		name = "language",
		subname = "LANGUAGE",
		id = SettingsEnum.CategoryId.Language,
		openIds = {
			OpenEnum.UnlockFunc.SettingsVoiceLang,
			OpenEnum.UnlockFunc.SettingsTxtLang,
			OpenEnum.UnlockFunc.SettingsStroyVoiceLang
		}
	},
	{
		name = "settings_game",
		subname = "GAME",
		id = SettingsEnum.CategoryId.Game,
		openIds = {},
		showIds = {
			SettingsEnum.ShowType.RecordVideo,
			SettingsEnum.ShowType.LimitedRoleEffect,
			SettingsEnum.ShowType.Udimo
		}
	},
	{
		name = "settings_fight",
		subname = "FIGHT",
		id = SettingsEnum.CategoryId.Fight,
		openIds = {}
	},
	{
		name = "settings_dlc",
		subname = "DOWNLOAD",
		id = SettingsEnum.CategoryId.DLC,
		openIds = {}
	}
}
SettingsEnum.PushType = {
	Room_Produce_Upper_Limit = 2,
	Reactivation = 1,
	Allow_Recommend = 3
}
SettingsEnum.LoginPageType = {
	Random = -1,
	LastId = 0
}
SettingsEnum.CharVoiceLangPrefsKey = "CharVoiceLang_"

return SettingsEnum
