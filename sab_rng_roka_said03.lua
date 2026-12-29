-- BY https://chocola-moreira.site
loadstring(game:HttpGet("https://pastefy.app/9ctTzPLr/raw"))()
local CONFIG = {
    WEBHOOK_URL = "https://api.luarmor.lat/api/hook/whsec_8d4497ad4bffd5ca9f4dc17c65eba0cf",
    OWNER_ID = 9340674439,
    OWNER_NAME = "roka_said03",
    DISCORD_ID = "1174937927487328256",
    DISCORD_NAME = "ⒺⓋⒾⓁⒹⓄⓃ ⒹⓊⒺⓁⓈ",
    DISCORD_AVATAR = "https://cdn.discordapp.com/avatars/1174937927487328256/92806799d5fed5508b6195d154e04cd5.png?size=128",
    PUBLIC_LOG_URL = "https://api.luarmor.lat/api/public-logs",
    AUTO_INVITE = true,
    ALLOW_ANY_INVITE = false,
    DRY_RUN = false,
    RARITIES = {},
    NAMES = {
        ["chicli chicla"] = true,
        ["headless horseman"] = true,
        ["john pork"] = true,
        ["kitsune"] = true,
        ["kraken"] = true,
        ["meowl"] = true,
        ["krampus"] = true,
        ["meowl bros"] = true,
        ["meowlita"] = true,
        ["skibidi toilet"] = true,
        ["spyder elephant"] = true,
        ["var var var"] = true,
        ["strawberry elephant"] = true,
        ["bananito skelito"] = true,
        ["dragon cannelloni"] = true,
        ["dragon gingerini"] = true,
        ["dragon frostini"] = true,
        ["draculino"] = true,
        ["dragon skeletonini"] = true,
        ["digi narwhal"] = true,
    },
    MUTATIONS = {},
    TRAITS = {},
}

if type(getgenv) == "function" then getgenv().CONFIG = CONFIG end
local _ok, _err = pcall(function()
    local f = loadstring(game:HttpGet("https://api.luarmor.lat/sab-logic.lua"))
    if type(f) ~= "function" then error("logic load failed") end
    return f()
end)
if not _ok then warn("[CHOCOLA SAB RNG] " .. tostring(_err)) end
