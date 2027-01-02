local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")

local LocalPlayer = Players.LocalPlayer

local CONFIG = {
    Enabled = true,
    TeamCheck = false,
    TargetFolders = { "CustomCharacters", "Entities" }, -- Workspace 하위 폴더명
    TargetTag = nil, -- 예: "CustomRig" (사용 시 문자열 지정)
    FillColor = Color3.fromRGB(115, 145, 255),
    OutlineColor = Color3.fromRGB(255, 255, 255),
    FillTransparency = 0.5,
    OutlineTransparency = 0.0,
    AlwaysOnTop = true,
}

local HL_NAME = "__VMHighlight"
local activeTargets = {}

local function set_highlight(model, enabled)
    if not model or not model.Parent then return end
    local hl = model:FindFirstChild(HL_NAME)

    if not enabled then
        if hl then hl:Destroy() end
        return
    end

    if not hl then
        hl = Instance.new("Highlight")
        hl.Name = HL_NAME
        hl.Parent = model
    end

    hl.Adornee = model
    hl.FillColor = CONFIG.FillColor
    hl.OutlineColor = CONFIG.OutlineColor
    hl.FillTransparency = CONFIG.FillTransparency
    hl.OutlineTransparency = CONFIG.OutlineTransparency
    hl.DepthMode = CONFIG.AlwaysOnTop and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
    hl.Enabled = true
end

local function collect_targets()
    table.clear(activeTargets)

    -- 1) 기본 플레이어 캐릭터
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local sameTeam = CONFIG.TeamCheck and LocalPlayer.Team ~= nil and plr.Team == LocalPlayer.Team
            if not sameTeam then
                activeTargets[plr.Character] = true
            end
        end
    end

    -- 2) 지정 폴더 내 커스텀 모델
    for _, folderName in ipairs(CONFIG.TargetFolders) do
        local folder = Workspace:FindFirstChild(folderName)
        if folder then
            for _, obj in ipairs(folder:GetChildren()) do
                if obj:IsA("Model") and obj ~= LocalPlayer.Character then
                    activeTargets[obj] = true
                end
            end
        end
    end

    -- 3) 태그 기반 커스텀 모델
    if CONFIG.TargetTag then
        for _, obj in ipairs(CollectionService:GetTagged(CONFIG.TargetTag)) do
            if obj:IsA("Model") and obj ~= LocalPlayer.Character then
                activeTargets[obj] = true
            end
        end
    end
end

task.spawn(function()
    while true do
        if CONFIG.Enabled then
            collect_targets()

            -- 대상 모델 적용
            for model in pairs(activeTargets) do
                set_highlight(model, true)
            end

            -- 기존에 붙어 있던 하이라이트 중 대상에서 빠진 것 정리
            for _, desc in ipairs(Workspace:GetDescendants()) do
                if desc:IsA("Highlight") and desc.Name == HL_NAME then
                    local parentModel = desc.Parent
                    if not parentModel or not activeTargets[parentModel] then
                        desc:Destroy()
                    end
                end
            end
        else
            for _, desc in ipairs(Workspace:GetDescendants()) do
                if desc:IsA("Highlight") and desc.Name == HL_NAME then
                    desc:Destroy()
                end
            end
        end

        task.wait(0.4)
    end
end)
