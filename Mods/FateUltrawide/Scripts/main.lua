-- Fate/EXTRA Record ultrawide camera helper for UE4SS.
-- Tries to disable camera-level aspect-ratio bars and force Maintain Y FOV.

local TAG = "[FateUltrawide] "
local ENUM_MAINTAIN_Y_FOV = 0
local configured = {}
local seenCameraState = {}
local resetReported = {}
local watched = {
    ["local-player"] = {},
    camera = {},
    ["camera-manager"] = {},
}

local function log(message)
    print(TAG .. message .. "\n")
end

local function valid(object)
    if object == nil then
        return false
    end
    local ok, result = pcall(function()
        return object:IsValid()
    end)
    return ok and result
end

local function trySet(object, property, value)
    local ok, current = pcall(function()
        return object[property]
    end)
    if not ok or current == nil then
        return false
    end
    if current == value then
        return false
    end

    local setOk = pcall(function()
        object[property] = value
    end)
    if setOk then
        return true
    end
    return false
end

local function configure(object, kind)
    if not valid(object) then
        return
    end

    local addressOk, address = pcall(function()
        return object:GetAddress()
    end)
    local key = addressOk and tostring(address) or tostring(object)
    watched[kind][key] = object
    local changed = false

    if kind == "local-player" then
        changed = trySet(object, "AspectRatioAxisConstraint", ENUM_MAINTAIN_Y_FOV)
    elseif kind == "camera" then
        local readOk, wasConstrained = pcall(function()
            return object.bConstrainAspectRatio
        end)
        if readOk and wasConstrained == true and seenCameraState[key] and not resetReported[key] then
            resetReported[key] = true
            local nameOk, fullName = pcall(function()
                return object:GetFullName()
            end)
            log("camera constraint was restored by the game: " .. (nameOk and fullName or key))
        end
        if readOk then
            seenCameraState[key] = true
        end
        changed = trySet(object, "bConstrainAspectRatio", false)
        trySet(object, "AspectRatioAxisConstraint", ENUM_MAINTAIN_Y_FOV)
    elseif kind == "camera-manager" then
        local readOk, wasConstrained = pcall(function()
            return object.bDefaultConstrainAspectRatio
        end)
        if readOk and wasConstrained == true and seenCameraState[key] and not resetReported[key] then
            resetReported[key] = true
            local nameOk, fullName = pcall(function()
                return object:GetFullName()
            end)
            log("camera-manager constraint was restored by the game: " .. (nameOk and fullName or key))
        end
        if readOk then
            seenCameraState[key] = true
        end
        changed = trySet(object, "bDefaultConstrainAspectRatio", false)
    end

    if changed and not configured[key] then
        configured[key] = true
        local nameOk, fullName = pcall(function()
            return object:GetFullName()
        end)
        log("updated " .. kind .. ": " .. (nameOk and fullName or key))
    end
end

local function applyActorClassDefaults()
    local cameraActorOk, cameraActor = pcall(function()
        return StaticFindObject("/Script/Engine.Default__CameraActor")
    end)
    if cameraActorOk and valid(cameraActor) then
        local componentOk, component = pcall(function()
            return cameraActor.CameraComponent
        end)
        if componentOk then
            configure(component, "camera")
        end
    end
end

local function applyToExisting()
    applyActorClassDefaults()

    local classMap = {
        { "LocalPlayer", "local-player" },
        { "CameraComponent", "camera" },
        { "PlayerCameraManager", "camera-manager" },
    }

    for _, entry in ipairs(classMap) do
        local ok, objects = pcall(function()
            return FindAllOf(entry[1])
        end)
        if ok and objects then
            for _, object in pairs(objects) do
                configure(object, entry[2])
            end
        end
    end
end

local function reapplyToWatched()
    for kind, objects in pairs(watched) do
        for key, object in pairs(objects) do
            if valid(object) then
                configure(object, kind)
            else
                objects[key] = nil
            end
        end
    end
end

NotifyOnNewObject("/Script/Engine.LocalPlayer", function(object)
    configure(object, "local-player")
end)
NotifyOnNewObject("/Script/Engine.CameraComponent", function(object)
    configure(object, "camera")
end)
NotifyOnNewObject("/Script/Engine.PlayerCameraManager", function(object)
    configure(object, "camera-manager")
end)

local function configureViewTarget(targetParam)
    local targetOk, target = pcall(function()
        return targetParam:get()
    end)
    if not targetOk or not valid(target) then
        return
    end

    local cameraOk, camera = pcall(function()
        return target.CameraComponent
    end)
    if cameraOk and valid(camera) then
        configure(camera, "camera")
    end
end

-- Prepare the incoming actor before the controller begins rendering its view.
-- The tick recheck remains as a fallback for cameras changed by game scripts.
for _, functionName in ipairs({
    "/Script/Engine.PlayerController:SetViewTargetWithBlend",
    "/Script/Engine.PlayerController:SetViewTarget",
}) do
    local hookOk = pcall(function()
        RegisterHook(functionName, function(_, newViewTarget)
            configureViewTarget(newViewTarget)
        end)
    end)
    if hookOk then
        log("pre-view-target hook enabled: " .. functionName)
    else
        log("pre-view-target hook unavailable: " .. functionName)
    end
end

RegisterBeginPlayPostHook(function(actor)
    if not valid(actor) then
        return
    end
    local cameraOk, camera = pcall(function()
        return actor.CameraComponent
    end)
    if cameraOk and valid(camera) then
        configure(camera, "camera")
    end
end)

RegisterLoadMapPostHook(function()
    ExecuteInGameThread(applyToExisting)
end)

ExecuteInGameThread(applyToExisting)
-- Dialogue camera updates can restore the constraint during a frame.
-- Reapply once per engine tick when UE4SS exposes its frame hook.
if EngineTickAvailable then
    LoopInGameThreadAfterFrames(1, reapplyToWatched)
    log("per-frame camera recheck enabled")
else
    LoopInGameThreadWithDelay(16, reapplyToWatched)
    log("16 ms camera recheck enabled (engine tick unavailable)")
end
log("loaded; waiting for camera objects")
