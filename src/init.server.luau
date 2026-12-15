-- Roblox DevKit v0.1.0
-- Studio-only, read-only project diagnostics.
local Selection = game:GetService("Selection")
local toolbar = plugin:CreateToolbar("DevKit")
local toggle = toolbar:CreateButton("DevKit", "Open project diagnostics", "")
local info = DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right, false, false, 420, 550, 280, 300)
local widget = plugin:CreateDockWidgetPluginGui("RobloxDevKit", info)
widget.Title = "Roblox DevKit"
local root = Instance.new("Frame")
root.Size = UDim2.fromScale(1,1)
root.BackgroundColor3 = Color3.fromRGB(24,26,32)
root.Parent = widget
local function label(parent, value, size)
 local l = Instance.new("TextLabel")
 l.BackgroundTransparency = 1
 l.TextColor3 = Color3.fromRGB(235,237,245)
 l.TextSize = size
 l.Font = Enum.Font.Gotham
 l.TextXAlignment = Enum.TextXAlignment.Left
 l.TextWrapped = true
 l.Text = value
 l.Parent = parent
 return l
end
local title = label(root,"  DevKit / Project diagnostics",18)
title.Size = UDim2.new(1,0,0,48)
local scan = Instance.new("TextButton")
scan.Size = UDim2.new(1,-24,0,38)
scan.Position = UDim2.fromOffset(12,52)
scan.BackgroundColor3 = Color3.fromRGB(85,85,185)
scan.TextColor3 = Color3.new(1,1,1)
scan.Font = Enum.Font.GothamBold
scan.Text = "Scan project"
scan.Parent = root
local results = Instance.new("ScrollingFrame")
results.Position = UDim2.fromOffset(12,104)
results.Size = UDim2.new(1,-24,1,-116)
results.BackgroundTransparency = 1
results.AutomaticCanvasSize = Enum.AutomaticSize.Y
results.CanvasSize = UDim2.fromOffset(0,0)
results.ScrollBarThickness = 6
results.Parent = root
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0,6)
layout.Parent = results
local filter = Instance.new("TextBox")
filter.Size = UDim2.new(1,-24,0,30)
filter.Position = UDim2.fromOffset(12,96)
filter.PlaceholderText = "Filter findings by name or category"
filter.Text = ""
filter.ClearTextOnFocus = false
filter.BackgroundColor3 = Color3.fromRGB(42,45,55)
filter.TextColor3 = Color3.new(1,1,1)
filter.Parent = root
results.Position = UDim2.fromOffset(12,138)
results.Size = UDim2.new(1,-24,1,-150)
local function applyFilter()
 local query = string.lower(filter.Text)
 for _, child in results:GetChildren() do
  if child:IsA("TextButton") then
   child.Visible = string.find(string.lower(child.Text),query,1,true) ~= nil
  end
 end
end
filter:GetPropertyChangedSignal("Text"):Connect(applyFilter)
local busy = false
local function run()
 if busy then return end
 busy = true
 scan.Text = "Scanning..."
 for _, child in results:GetChildren() do
  if child ~= layout then child:Destroy() end
 end
 local count, scripts, parts, emitters = 0,0,0,0
 local findings = {}
 local totalFindings = 0
 local unreadable = 0
 local assets = {}
 local emptyFolders = 0
 local function warnObject(obj, reason)
  totalFindings += 1
  if #findings < 200 then table.insert(findings,{obj,reason}) end
 end
 local ok, err = pcall(function()
  for _, serviceName in {"Workspace","ReplicatedStorage","ServerStorage","ServerScriptService","StarterGui","StarterPack","StarterPlayer","Lighting","SoundService","ReplicatedFirst"} do
   for _, obj in game:GetService(serviceName):GetDescendants() do
    count += 1
    if obj:IsA("BasePart") then
     parts += 1
     if obj:IsA("MeshPart") and obj.CollisionFidelity == Enum.CollisionFidelity.PreciseConvexDecomposition then warnObject(obj,"Performance: complex mesh collision; review simpler fidelity") end
     if obj.Transparency == 1 and obj.CastShadow then warnObject(obj,"Performance: invisible shadow caster; review intent") end
    elseif obj:IsA("ParticleEmitter") then
     emitters += 1
     if obj.Enabled and obj.Rate > 100 then warnObject(obj,"High particle rate; profile actual impact") end
    elseif obj:IsA("LuaSourceContainer") then
     scripts += 1
     local readable, source = pcall(function() return obj.Source end)
     if not readable then unreadable += 1 end
     if readable and source:find("while%s+true%s+do") then
      warnObject(obj,"Unbounded loop pattern; review yielding and exit conditions")
     end
    end
    if obj:IsA("Folder") and #obj:GetChildren() == 0 then
     emptyFolders += 1
     warnObject(obj,"Cleanup: empty folder; verify before removal")
    end
    if obj:IsA("Light") and obj.Enabled and obj.Shadows and obj.Range > 40 then
     warnObject(obj,"Performance: long-range shadow light; profile actual cost")
    end
    local assetId
    if obj:IsA("Sound") then assetId = obj.SoundId
    elseif obj:IsA("Decal") or obj:IsA("Texture") then assetId = obj.Texture
    elseif obj:IsA("MeshPart") then assetId = obj.MeshId
    elseif obj:IsA("Animation") then assetId = obj.AnimationId end
    if assetId and assetId ~= "" then
     local key = obj.ClassName .. ":" .. assetId
     assets[key] = (assets[key] or 0) + 1
    end
    if count % 500 == 0 then task.wait() end
   end
  end
 end)
 local uniqueAssets, reusedAssets = 0,0
 for _, uses in assets do
  uniqueAssets += 1
  if uses > 1 then reusedAssets += 1 end
 end
 local summary = label(results,string.format("Instances: %d | Parts: %d\nScripts: %d | Emitters: %d\nFindings shown: %d / %d\nAsset references: %d unique, %d reused\nEmpty folders: %d | Unreadable scripts: %d",count,parts,scripts,emitters,#findings,totalFindings,uniqueAssets,reusedAssets,emptyFolders,unreadable),14)
 summary.Size = UDim2.new(1,-8,0,112)
 if not ok then
  local errorLabel = label(results,"Scan incomplete: "..tostring(err),14)
  errorLabel.Size = UDim2.new(1,-8,0,80)
 end
 for _, finding in findings do
  local obj, reason = finding[1], finding[2]
  local button = Instance.new("TextButton")
  button.Size = UDim2.new(1,-8,0,64)
  button.BackgroundColor3 = Color3.fromRGB(42,45,55)
  button.TextColor3 = Color3.fromRGB(240,210,150)
  button.TextWrapped = true
  button.TextSize = 13
  button.Text = reason.."\n"..obj:GetFullName()
  button.Parent = results
  button.Activated:Connect(function()
   if obj:IsDescendantOf(game) then Selection:Set({obj}) end
  end)
 end
 applyFilter()
 scan.Text = "Scan project"
 busy = false
end
scan.Activated:Connect(run)
toggle.Click:Connect(function() widget.Enabled = not widget.Enabled end)
widget:GetPropertyChangedSignal("Enabled"):Connect(function() toggle:SetActive(widget.Enabled) end)
