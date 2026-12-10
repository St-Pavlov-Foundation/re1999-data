-- chunkname: @modules/logic/versionactivity4_2/library/rpc/V4a2_LibraryRpc.lua

module("modules.logic.versionactivity4_2.library.rpc.V4a2_LibraryRpc", package.seeall)

local V4a2_LibraryRpc = class("V4a2_LibraryRpc", BaseRpc)

function V4a2_LibraryRpc:sendGetAct255InfoRequest(activityId, callback, callbackObj)
	local req = Activity255Module_pb.GetAct255InfoRequest()

	req.activityId = activityId

	self:sendMsg(req, callback, callbackObj)
end

function V4a2_LibraryRpc:onReceiveGetAct255InfoReply(resultCode, msg)
	if resultCode ~= 0 then
		return
	end

	V4a2_LibrarySeaModel.instance:refreshInfo(msg)
end

function V4a2_LibraryRpc:sendAct255SaveEpisodeProgressRequest(activityId, episodeId, progress, callback, callbackObj)
	local req = Activity255Module_pb.Act255SaveEpisodeProgressRequest()

	req.activityId = activityId
	req.episodeId = episodeId
	req.progress = progress

	self:sendMsg(req, callback, callbackObj)
end

function V4a2_LibraryRpc:onReceiveAct255SaveEpisodeProgressReply(resultCode, msg)
	if resultCode ~= 0 then
		return
	end
end

function V4a2_LibraryRpc:sendAct255FinishEpisodeRequest(activityId, episodeId, progress, callback, callbackObj)
	local req = Activity255Module_pb.Act255FinishEpisodeRequest()

	req.activityId = activityId
	req.episodeId = episodeId
	req.progress = progress

	self:sendMsg(req, callback, callbackObj)
end

function V4a2_LibraryRpc:onReceiveAct255FinishEpisodeReply(resultCode, msg)
	if resultCode ~= 0 then
		return
	end
end

function V4a2_LibraryRpc:onReceiveAct255EpisodePush(resultCode, msg)
	if resultCode ~= 0 then
		return
	end

	V4a2_LibrarySeaModel.instance:refreshInfo(msg)
	V4a2_LibraryController.instance:dispatchEvent(V4a2_LibraryEvent.OnRefreshSeaLevel)
end

V4a2_LibraryRpc.instance = V4a2_LibraryRpc.New()

return V4a2_LibraryRpc
