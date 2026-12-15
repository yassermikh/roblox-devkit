-- Roblox DevKit v0.3.0
-- Studio-only, project diagnostics and session snapshots.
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
     if readable then
      if source:find("loadstring%s*%(") then warnObject(obj,"Script: dynamic code execution; review trust boundary") end
      if source:find("getfenv%s*%(") or source:find("setfenv%s*%(") then warnObject(obj,"Script: legacy environment API; review compatibility") end
      if source:find("wait%s*%(") and not source:find("task%.wait%s*%(") then warnObject(obj,"Script: possible legacy wait call; inspect source") end
     end
     if readable and source:find("while%s+true%s+do") then
      warnObject(obj,"Unbounded loop pattern; review yielding and exit conditions")
     end
    end
    if obj:IsA("Folder") and #obj:GetChildren() == 0 then
     emptyFolders += 1
     warnObject(obj,"Cleanup: empty folder; verify before removal")
    end
    if (obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight")) and obj.Enabled and obj.Shadows and obj.Range > 40 then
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
-- Session-only snapshots: clone selected objects without overwriting originals.
local assetWidget = plugin:CreateDockWidgetPluginGui("DevKitAssets", DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right,false,false,420,500,280,250))
assetWidget.Title = "DevKit / Asset browser"
local assetRoot = Instance.new("ScrollingFrame")
assetRoot.Size = UDim2.fromScale(1,1)
assetRoot.BackgroundColor3 = Color3.fromRGB(24,26,32)
assetRoot.AutomaticCanvasSize = Enum.AutomaticSize.Y
assetRoot.CanvasSize = UDim2.fromOffset(0,0)
assetRoot.Parent = assetWidget
local assetLayout = Instance.new("UIListLayout")
assetLayout.Parent = assetRoot
local refresh = Instance.new("TextButton")
refresh.Size = UDim2.new(1,-12,0,40)
refresh.Text = "Refresh asset references"
refresh.LayoutOrder = -1
refresh.Parent = assetRoot
local assetBusy = false
refresh.Activated:Connect(function()
 if assetBusy then return end
 assetBusy = true
 for _, child in assetRoot:GetChildren() do
  if child ~= refresh and child ~= assetLayout then child:Destroy() end
 end
 local groups = {}
 local ok, err = pcall(function()
  for i,obj in game:GetDescendants() do
   local id
   if obj:IsA("Sound") then id = obj.SoundId
   elseif obj:IsA("Decal") or obj:IsA("Texture") then id = obj.Texture
   elseif obj:IsA("MeshPart") then id = obj.MeshId
   elseif obj:IsA("Animation") then id = obj.AnimationId
   elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then id = obj.Image end
   if id and id ~= "" then
    groups[id] = groups[id] or {}
    table.insert(groups[id],obj)
   end
   if i % 500 == 0 then task.wait() end
  end
 end)
 local ids = {}
 for id in groups do table.insert(ids,id) end
 table.sort(ids)
 local summary = label(assetRoot,ok and ("Unique references: "..#ids.." | Showing up to 300") or ("Incomplete: "..tostring(err)),14)
 summary.Size = UDim2.new(1,-12,0,48)
 for i,id in ids do
  if i > 300 then break end
  local objects = groups[id]
  local b = Instance.new("TextButton")
  b.Size = UDim2.new(1,-12,0,52)
  b.TextWrapped = true
  b.Text = id.." | "..#objects.." references"
  b.Parent = assetRoot
  b.Activated:Connect(function()
   local live = {}
   for _,obj in objects do if obj:IsDescendantOf(game) then table.insert(live,obj) end end
   Selection:Set(live)
  end)
 end
 assetBusy = false
end)
local assetToggle = toolbar:CreateButton("Assets","Browse asset references","")
assetToggle.Click:Connect(function() assetWidget.Enabled = not assetWidget.Enabled end)
local snapshots = {}
local backupWidget = plugin:CreateDockWidgetPluginGui("DevKitSnapshots", DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right,false,false,360,220,280,180))
backupWidget.Title = "DevKit / Session snapshots"
local backupRoot = Instance.new("Frame")
backupRoot.Size = UDim2.fromScale(1,1)
backupRoot.BackgroundColor3 = Color3.fromRGB(24,26,32)
backupRoot.Parent = backupWidget
local status = label(backupRoot,"Session only. Closing Studio loses snapshots.",14)
status.Size = UDim2.new(1,-16,0,80)
status.Position = UDim2.fromOffset(8,0)
local function action(text,y,callback)
 local b = Instance.new("TextButton")
 b.Size = UDim2.new(1,-16,0,34)
 b.Position = UDim2.fromOffset(8,y)
 b.Text = text
 b.BackgroundColor3 = Color3.fromRGB(65,65,130)
 b.TextColor3 = Color3.new(1,1,1)
 b.Parent = backupRoot
 b.Activated:Connect(callback)
end
action("Capture selected Workspace objects",82,function()
 local nextSnapshots = {}
 local skipped = 0
 local selected = Selection:Get()
 for _, obj in selected do
  if #nextSnapshots >= 20 then skipped += 1; continue end
  if not obj:IsDescendantOf(workspace) then skipped += 1; continue end
  local nested = false
  for _, other in selected do
   if obj ~= other and obj:IsDescendantOf(other) then nested = true; break end
  end
  if nested then continue end
  local safe = obj.Archivable
  for _, child in obj:GetDescendants() do
   if not child.Archivable or child:IsA("LuaSourceContainer") then safe = false; break end
  end
  if obj:IsA("LuaSourceContainer") then safe = false end
  if not safe then skipped += 1; continue end
  local ok, copy = pcall(function() return obj:Clone() end)
  if ok and copy then table.insert(nextSnapshots,copy) else skipped += 1 end
 end
 if #nextSnapshots > 0 then
  for _, old in snapshots do old:Destroy() end
  snapshots = nextSnapshots
 end
 status.Text = string.format("Captured %d; skipped %d. Stored: %d. Scripts excluded.",#nextSnapshots,skipped,#snapshots)
end)
action("Restore copies into Workspace",122,function()
 if #snapshots == 0 then status.Text = "No snapshots available."; return end
 local history = game:GetService("ChangeHistoryService")
 local recording = history:TryBeginRecording("DevKitRestore","Restore DevKit snapshot copies")
 if not recording then status.Text = "Cannot start undo recording."; return end
 local restored = {}
 local ok, err = pcall(function()
  for _, saved in snapshots do
   local copy = saved:Clone()
   copy.Name = saved.Name .. "_Restored"
   copy.Parent = workspace
   table.insert(restored,copy)
  end
 end)
 if not ok then
  for _, copy in restored do copy:Destroy() end
  history:FinishRecording(recording,Enum.FinishRecordingOperation.Cancel)
  status.Text = "Restore failed: "..tostring(err)
  return
 end
 history:FinishRecording(recording,Enum.FinishRecordingOperation.Commit)
 Selection:Set(restored)
 status.Text = "Restored "..#restored.." copies. Originals unchanged."
end)
local backupToggle = toolbar:CreateButton("Snapshots","Open session snapshots","")
backupToggle.Click:Connect(function() backupWidget.Enabled = not backupWidget.Enabled end)
plugin.Unloading:Connect(function()
 for _, saved in snapshots do saved:Destroy() end
end)
scan.Activated:Connect(run)
toggle.Click:Connect(function() widget.Enabled = not widget.Enabled end)
widget:GetPropertyChangedSignal("Enabled"):Connect(function() toggle:SetActive(widget.Enabled) end)
