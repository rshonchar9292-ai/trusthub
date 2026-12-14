--// ╔══════════════════════════════════════════════════════════════╗
--// ║  TrustHub - Loader v6.0                                      ║
--// ║  Author: rshonchar9292-ai                                    ║
--// ╚══════════════════════════════════════════════════════════════╝

local BASE_URL = "https://raw.githubusercontent.com/rshonchar9292-ai/trusthub/main/"

--// ============================================================
--//  LOG HELPERS
--// ============================================================
local function log(msg)
    print("[TrustHub] " .. tostring(msg))
end

local function notify(title, text, duration)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = title,
            Text = text,
            Duration = duration or 5,
        })
    end)
end

--// ============================================================
--//  MODULE LOADER (крапки → слеші)
--// ============================================================
local function loadModule(path)
    local urlPath = path:gsub("%.", "/")
    local url = BASE_URL .. urlPath .. ".lua"

    log("Завантажую: " .. urlPath)

    local ok, code = pcall(function()
        return game:HttpGet(url)
    end)

    if not ok then
        log("❌ HTTP FAIL: " .. urlPath)
        return nil
    end

    if not code or #code < 10 then
        log("❌ ПУСТИЙ КОД: " .. urlPath)
        return nil
    end

    if code:find("404: Not Found") then
        log("❌ 404: " .. urlPath)
        return nil
    end

    local fn, err = loadstring(code)
    if not fn then
        log("❌ COMPILE FAIL: " .. urlPath .. " → " .. tostring(err))
        return nil
    end

    local ok2, result = pcall(fn)
    if not ok2 then
        log("❌ RUN FAIL: " .. urlPath .. " → " .. tostring(result))
        return nil
    end

    log("✅ OK: " .. urlPath .. " → " .. type(result))
    return result
end

--// ============================================================
--//  LOAD UI
--// ============================================================
log("=== СТАРТ ===")

local UI = loadModule("ui")
if not UI then
    log("❌ UI НЕ ЗАВАНТАЖЕНО — стоп")
    notify("TrustHub", "UI не завантажено. Перевір консоль.", 10)
    return
end
log("✅ UI OK")

--// ============================================================
-- Only local utilities are loaded. Blocked entries never fetch source.
local catalog = {
    { "SilentAim", "Aimbot", "Silent Aim", "Target assistance", false },
    { "Murderer", "Murderer", "Murderer", "Player attacks", false },
    { "Fling", "Fling", "Fling", "Player displacement", false },
    { "ESP", "Visuals", "ESP", "Player highlights and labels" },
    { "FOV", "Visuals", "Field of view", "Camera angle", {"Degrees",20,120,100,"setValue"} },
    { "Fly", "Movement", "Fly", "Free movement in the air", {"Flight speed",10,200,60,"setSpeed"} },
    { "InfJump", "Movement", "Infinite jump", "Jump again while airborne" },
    { "AntiFling", "Movement", "Anti-fling", "Limit sudden velocity changes", {"Velocity limit",50,800,220,"setLimit"} },
    { "Noclip", "Movement", "Noclip", "Toggle character collisions" },
    { "AutoGun", "Movement", "Auto Gun", "Collect dropped items" },
    { "AutoFarm", "Movement", "Auto Farm", "Collect nearby coins", {"Coin timeout (s)",1,10,3,"setKillDelay"} },
    { "Speed", "Movement", "Speed", "Adjust walking speed", {"Walk speed",16,200,32,"setValue"} },
    { "Animation", "Animation", "Animation packs", "Character movement styles" },
}

local cache = _G.TrustHubUtilityCache or {}
_G.TrustHubUtilityCache = cache
local features = {}
for _, item in ipairs(catalog) do
    local key = item[1]
    if item[5] ~= false then
        local feature = cache[key] or loadModule("features." .. key:lower())
        if type(feature) == "table" then
            cache[key] = feature
            features[key] = feature
        end
    end
end

local previous = _G.TrustHubWindow
if previous and previous.destroy then previous:destroy() end
_G.TrustHubFeatures = features
_G.TrustHubWindow = UI
local ok, err = pcall(UI.init, UI, features, catalog)
if not ok then
    if UI.destroy then UI:destroy() end
    warn(err)
    notify("TrustHub", "UI error: " .. tostring(err), 12)
else
    notify("TrustHub", "F4  •  Toggle menu", 4)
end
