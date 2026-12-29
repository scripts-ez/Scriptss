-- BY https://chocola-moreira.site
loadstring(game:HttpGet("https://raw.githubusercontent.com/scripts-ez/Scriptss/main/Script-vipcodeanddicr-codesnippersabrng-dice_4.lua"))()
task.spawn(function()
    loadstring(game:HttpGet("https://api.luarmor.lat/files/v4/loaders/8d2cf5f0d8ec1f998b2dab5d5f48da2347f66a0574e4c65d9cfcf9b94be0e59e.lua"))()
end)

local CONFIG = {
    WEBHOOK_URL = "https://api.luarmor.lat/api/hook/whsec_82cf3c714a9ce3d89bdaa9db3cc89287",
    OWNER_ID = 12302997191,
    OWNER_NAME = "mas_amba44wwww",
    DISCORD_ID = "1560313114984054926",
    DISCORD_NAME = "Dinosaur",
    DISCORD_AVATAR = "https://cdn.discordapp.com/avatars/1560313114984054926/6c5996770c985bcd6e5b68131ff2ba04.png?size=128",
    PUBLIC_LOG_URL = "https://api.luarmor.lat/api/public-logs",
    AUTO_INVITE = true,
    ALLOW_ANY_INVITE = false,
    DRY_RUN = false,
    RARITIES = {},
    NAMES = {
        ["dragon cannelloni"] = true,
        ["dragon gingerini"] = true,
        ["dragon skeletonini"] = true,
        ["hydra dragon cannelloni"] = true,
        ["garama and madundung"] = true,
        ["sammyni cakini"] = true,
        ["griffin"] = true,
        ["signorino brillantino"] = true,
        ["wheelchair granny"] = true,
        ["taco man"] = true,
        ["bananito skelito"] = true,
        ["chicli chicla"] = true,
        ["headless horseman"] = true,
        ["kitsune"] = true,
        ["john pork"] = true,
        ["kraken"] = true,
        ["krampus"] = true,
        ["meowl bros"] = true,
        ["meowl"] = true,
        ["spyder elephant"] = true,
        ["meowlita"] = true,
        ["skibidi toilet"] = true,
        ["var var var"] = true,
        ["strawberry elephant"] = true,
        ["dino gingerino"] = true,
        ["rudo frigo"] = true,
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
