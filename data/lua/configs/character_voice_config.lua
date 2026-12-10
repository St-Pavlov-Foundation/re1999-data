-- chunkname: @configs/character_voice_config.lua

local __result = {}

__result[7966] = true
__result[7966] = nil

local __idx = 0
local __src = require("configs.character_voice_config_1")

for __i = 1, #__src do
	__idx = __idx + 1
	__result[__idx] = __src[__i]
end

LuaUtil.clearTable("configs.character_voice_config_1")

local __src = require("configs.character_voice_config_2")

for __i = 1, #__src do
	__idx = __idx + 1
	__result[__idx] = __src[__i]
end

LuaUtil.clearTable("configs.character_voice_config_2")

return __result
