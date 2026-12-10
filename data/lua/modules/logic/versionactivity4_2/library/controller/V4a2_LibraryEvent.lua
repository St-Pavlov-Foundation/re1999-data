-- chunkname: @modules/logic/versionactivity4_2/library/controller/V4a2_LibraryEvent.lua

module("modules.logic.versionactivity4_2.library.controller.V4a2_LibraryEvent", package.seeall)

local V4a2_LibraryEvent = _M
local _get = GameUtil.getUniqueTb()

V4a2_LibraryEvent.OnSelectSeaLevel = _get()
V4a2_LibraryEvent.OnRefreshSeaLevel = _get()
V4a2_LibraryEvent.onEnterGame = _get()
V4a2_LibraryEvent.onStartGame = _get()
V4a2_LibraryEvent.OnQuitGame = _get()
V4a2_LibraryEvent.OnQuitGameFinish = _get()
V4a2_LibraryEvent.OnResetGame = _get()
V4a2_LibraryEvent.OnContinue = _get()
V4a2_LibraryEvent.OnContinueGame = _get()
V4a2_LibraryEvent.OnGameOver = _get()
V4a2_LibraryEvent.OnRefreshGameTime = _get()

return V4a2_LibraryEvent
