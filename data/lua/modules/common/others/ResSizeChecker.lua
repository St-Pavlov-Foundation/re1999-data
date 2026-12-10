-- chunkname: @modules/common/others/ResSizeChecker.lua

module("modules.common.others.ResSizeChecker", package.seeall)

local ResSizeChecker = class("ResSizeChecker")

ResSizeChecker.DEFAULT_WARN_MB = 200
ResSizeChecker._checkedDirs = {}

function ResSizeChecker.checkDirSize(resPath, tag, warnMB)
	if not SLFramework.FrameworkSettings.IsEditor then
		return
	end

	if not resPath then
		return
	end

	warnMB = math.floor(warnMB or ResSizeChecker.DEFAULT_WARN_MB)

	local dirName = string.match(resPath, "^(.-)/[^/]+$")

	if not dirName then
		return
	end

	local folderPath = SLFramework.FrameworkSettings.AssetRootDir .. "/" .. dirName .. "/"

	if ResSizeChecker._checkedDirs[folderPath] then
		return
	end

	if not SLFramework.FileHelper.IsDirExists(folderPath) then
		return
	end

	local allFiles = SLFramework.FileHelper.GetDirFilePaths(folderPath, true)

	if not allFiles then
		return
	end

	local totalBytes = 0
	local fileCount = 0

	for i = 0, allFiles.Length - 1 do
		local filePath = allFiles[i]

		if filePath:sub(-5) ~= ".meta" then
			local f = io.open(filePath, "rb")

			if f then
				totalBytes = totalBytes + f:seek("end")

				f:close()

				fileCount = fileCount + 1
			end
		end
	end

	local sizeMB = totalBytes / 1048576

	if warnMB <= sizeMB then
		logError(string.format("[%sResSizeWarn] resPath:%s 目录大小:%.1fMB 超过阈值:%dMB", tag, resPath, sizeMB, warnMB))

		return
	end

	ResSizeChecker._checkedDirs[folderPath] = true
end

return ResSizeChecker
