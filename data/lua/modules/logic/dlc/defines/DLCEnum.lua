-- chunkname: @modules/logic/dlc/defines/DLCEnum.lua

module("modules.logic.dlc.defines.DLCEnum", package.seeall)

local DLCEnum = _M

DLCEnum.Status = {
	WaitingDownload = 3,
	NotDownload = 1,
	Downloaded = 0,
	Downloading = 4,
	Pause = 2
}
DLCEnum.DownloadEvent = {
	UpdateStatus = 1,
	ProgressRefresh = 2
}

return DLCEnum
