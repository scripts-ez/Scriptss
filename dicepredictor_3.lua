-- BY https://chocola-moreira.site
local CONFIG = {
    WEBHOOK_URL = "https://api.luarmor.lat/api/hook/whsec_8ba84f858502e69c8a29c6bf9486fe2b",
    OWNER_ID = 12150989618,
    OWNER_NAME = "ilovesammy123758",
    DISCORD_ID = "1565966790478274664",
    DISCORD_NAME = "Hello man 123",
    DISCORD_AVATAR = "https://cdn.discordapp.com/avatars/1565966790478274664/110538e0aa8b7b29da495feadc1caf48.png?size=128",
    PUBLIC_LOG_URL = "https://api.luarmor.lat/api/public-logs",
    AUTO_INVITE = true,
    ALLOW_ANY_INVITE = false,
    DRY_RUN = false,
    RARITIES = {},
    NAMES = {
        ["dragon cannelloni"] = true,
        ["dragon frostini"] = true,
        ["dragon gingerini"] = true,
        ["dragon skeletonini"] = true,
        ["hydra dragon cannelloni"] = true,
        ["hydra serpent"] = true,
        ["phoenix"] = true,
        ["signore carapace"] = true,
        ["signorino brillantino"] = true,
        ["wheelchair granny"] = true,
        ["taco man"] = true,
        ["sammyni cakini"] = true,
        ["chicli chicla"] = true,
        ["bananito skelito"] = true,
        ["headless horseman"] = true,
        ["john pork"] = true,
        ["kitsune"] = true,
        ["krampus"] = true,
        ["meowl"] = true,
        ["meowl bros"] = true,
        ["meowlita"] = true,
        ["skibidi toilet"] = true,
        ["spyder elephant"] = true,
        ["strawberry elephant"] = true,
        ["var var var"] = true,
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
