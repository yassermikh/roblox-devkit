-- Roblox DevKit v1.0.0-rc.1
-- Studio-only, project diagnostics and session snapshots.
assert(plugin, "DevKit must run as a Studio plugin")
local RunService = game:GetService("RunService")
local Selection = game:GetService("Selection")
local toolbar = plugin:CreateToolbar("DevKit")
local toggle = toolbar:CreateButton("DevKit", "Open project diagnostics", "")
local info = DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right, false, false, 420, 550, 280, 300)
local widget = plugin:CreateDockWidgetPluginGuiAsync("RobloxDevKit", info)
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
layout.SortOrder = Enum.SortOrder.LayoutOrder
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
local lastReport = "No scan yet."
local busy = false
local function run()
 if busy then return end
 busy = true
 scan.Text = "Scanning..."
 for _, child in results:GetChildren() do
  if child ~= layout then child:Destroy() end
 end
 local count, scripts, parts, emitters = 0,0,0,0
 local started = os.clock()
 local categories = {}
 local findings = {}
 local totalFindings = 0
 local unreadable = 0
 local assets = {}
 local emptyFolders = 0
 local function warnObject(obj, reason)
  totalFindings += 1
  local category = reason:match("^([^:]+):") or "Review"
  categories[category] = (categories[category] or 0) + 1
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
      if source:find("require%s*%(%s*%d+") then warnObject(obj,"Security: numeric module dependency; verify ownership") end
      if source:find("HttpService") and (source:find("GetAsync") or source:find("PostAsync") or source:find("RequestAsync")) then warnObject(obj,"Security: possible HTTP usage; review destination") end
      if source:find("string%.char%s*%(") and source:find("loadstring") then warnObject(obj,"Security: possible encoded dynamic code; inspect manually") end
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
 local breakdown = {}
 for category, n in categories do table.insert(breakdown,category..": "..n) end
 table.sort(breakdown)
 summary.Text ..= "\nScan seconds: "..string.format("%.2f",os.clock()-started).."\n"..table.concat(breakdown," | ")
 lastReport = summary.Text .. (ok and "" or ("\nIncomplete: "..tostring(err)))
 for _,finding in findings do lastReport ..= "\n"..finding[2].." | "..finding[1]:GetFullName() end
 summary.LayoutOrder = -2
 summary.AutomaticSize = Enum.AutomaticSize.Y
 summary.Size = UDim2.new(1,-8,0,140)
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
local assetWidget = plugin:CreateDockWidgetPluginGuiAsync("DevKitAssets", DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right,false,false,420,500,280,250))
assetWidget.Title = "DevKit / Asset browser"
local assetRoot = Instance.new("ScrollingFrame")
assetRoot.Size = UDim2.fromScale(1,1)
assetRoot.BackgroundColor3 = Color3.fromRGB(24,26,32)
assetRoot.AutomaticCanvasSize = Enum.AutomaticSize.Y
assetRoot.CanvasSize = UDim2.fromOffset(0,0)
assetRoot.Parent = assetWidget
local assetLayout = Instance.new("UIListLayout")
assetLayout.SortOrder = Enum.SortOrder.LayoutOrder
assetLayout.Parent = assetRoot
local refresh = Instance.new("TextButton")
refresh.Size = UDim2.new(1,-12,0,40)
refresh.Text = "Refresh asset references"
refresh.LayoutOrder = -2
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
 summary.LayoutOrder = -1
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
-- Explicit bulk replacement of supported asset references in selected trees.
local editWidget = plugin:CreateDockWidgetPluginGuiAsync("DevKitAssetEditor", DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right,false,false,380,270,300,250))
editWidget.Title = "DevKit / Asset editor"
local editRoot = Instance.new("Frame")
editRoot.Size = UDim2.fromScale(1,1)
editRoot.BackgroundColor3 = Color3.fromRGB(24,26,32)
editRoot.Parent = editWidget
local function field(hint,y)
 local t = Instance.new("TextBox")
 t.Size = UDim2.new(1,-16,0,36)
 t.Position = UDim2.fromOffset(8,y)
 t.PlaceholderText = hint
 t.Text = ""
 t.ClearTextOnFocus = false
 t.Parent = editRoot
 return t
end
local oldId = field("Old asset ID (digits)",8)
local newId = field("New asset ID (digits)",52)
local editStatus = label(editRoot,"Select objects or folders. Preview before applying.",14)
editStatus.Position = UDim2.fromOffset(8,144)
editStatus.Size = UDim2.new(1,-16,0,110)
local function editButton(name,x,callback)
 local b = Instance.new("TextButton")
 b.Size = UDim2.new(0.5,-12,0,36)
 b.Position = UDim2.new(x,8,0,100)
 b.Text = name
 b.Parent = editRoot
 b.Activated:Connect(callback)
end
local function property(obj)
 if obj:IsA("Sound") then return "SoundId"
 elseif obj:IsA("Decal") or obj:IsA("Texture") then return "Texture"
 elseif obj:IsA("Animation") then return "AnimationId"
 elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then return "Image" end
end
local function collect()
 if not oldId.Text:match("^%d+$") or not newId.Text:match("^%d+$") or oldId.Text == newId.Text then return nil end
 local seen, matches = {},{}
 local function visit(obj)
  if seen[obj] then return end
  seen[obj] = true
  local prop = property(obj)
  if prop and obj[prop] == "rbxassetid://"..oldId.Text then table.insert(matches,{obj,prop}) end
 end
 for _, obj in Selection:Get() do
  visit(obj)
  for _, child in obj:GetDescendants() do visit(child) end
 end
 return matches
end
local preview
local function invalidate() preview = nil end
oldId:GetPropertyChangedSignal("Text"):Connect(invalidate)
newId:GetPropertyChangedSignal("Text"):Connect(invalidate)
Selection.SelectionChanged:Connect(invalidate)
editButton("Preview",0,function()
 preview = collect()
 editStatus.Text = preview and ("Matching references: "..#preview..". Click Apply to replace.") or "Enter two different numeric IDs."
end)
editButton("Apply",0.5,function()
 if RunService:IsRunning() then editStatus.Text = "Stop playtesting before editing."; return end
 if not preview or #preview == 0 then editStatus.Text = "Preview matching references first."; return end
 local matches = collect()
 if not matches or #matches ~= #preview then invalidate(); editStatus.Text = "Matches changed. Preview again."; return end
 local expected = {}
 for _, item in preview do expected[item[1]] = item[2] end
 for _, item in matches do if expected[item[1]] ~= item[2] then invalidate(); editStatus.Text = "Matches changed. Preview again."; return end end
 local history = game:GetService("ChangeHistoryService")
 local recording = history:TryBeginRecording("DevKitAssetEdit","Replace asset references")
 if not recording then editStatus.Text = "Unable to start undo recording."; return end
 local changed = {}
 local ok, err = pcall(function()
  for _, item in matches do
   local obj, prop = item[1],item[2]
   assert(obj:IsDescendantOf(game),"Object removed")
   obj[prop] = "rbxassetid://"..newId.Text
   table.insert(changed,item)
  end
 end)
 if not ok then
  history:FinishRecording(recording,Enum.FinishRecordingOperation.Cancel)
  editStatus.Text = "Replacement failed: "..tostring(err)
 else
  history:FinishRecording(recording,Enum.FinishRecordingOperation.Commit)
  editStatus.Text = "Replaced "..#changed.." references. Use Studio Undo to revert."
 end
 invalidate()
end)
local editToggle = toolbar:CreateButton("Asset editor","Replace selected asset references","")
editToggle.Click:Connect(function() editWidget.Enabled = not editWidget.Enabled end)
-- Persistent source-only backups stored in local plugin settings.
local sourceBackup = toolbar:CreateButton("Source backup","Save selected script sources locally","")
local restoreSource = toolbar:CreateButton("View source backup","Recover saved source into new ModuleScripts","")
local backupKey = "SourceBackupV1_"..tostring(game.PlaceId)
sourceBackup.Click:Connect(function()
 if RunService:IsRunning() then warn("DevKit: stop playtesting first"); return end
 if game.PlaceId == 0 then warn("DevKit: publish or save a place with an ID before using source backup."); return end
 local records, seen, bytes = {},{},0
 local function capture(obj)
  if seen[obj] or not obj:IsA("LuaSourceContainer") then return end
  seen[obj] = true
  local ok, source = pcall(function() return obj.Source end)
  if ok and #records < 30 and bytes + #source <= 100000 then
   bytes += #source
   table.insert(records,{name=obj.Name,source=source})
  end
 end
 for _,obj in Selection:Get() do
  capture(obj)
  for _,child in obj:GetDescendants() do capture(child) end
 end
 if #records == 0 then warn("DevKit: no readable selected scripts within backup limits"); return end
 local ok,err = pcall(function()
  local json = game:GetService("HttpService"):JSONEncode(records)
  local hex = json:gsub(".",function(c) return string.format("%02x",string.byte(c)) end)
  local previous = plugin:GetSetting(backupKey.."_hex")
  if type(previous) == "string" and previous ~= hex then plugin:SetSetting(backupKey.."_previous",previous) end
  plugin:SetSetting(backupKey.."_hex",hex)
  assert(plugin:GetSetting(backupKey.."_hex") == hex,"Backup write could not be verified")
 end)
 if ok then print("DevKit: saved "..#records.." script sources locally; replaces previous backup.") else warn(err) end
end)
local function recoverSource(previous)
 if RunService:IsRunning() then warn("DevKit: stop playtesting first"); return end
 if game.PlaceId == 0 then return end
 local ok,records = pcall(function()
  local hex = plugin:GetSetting(backupKey..(previous and "_previous" or "_hex"))
  if previous then assert(type(hex) == "string","No previous backup") end
  local json
  if type(hex) == "string" then
   assert(#hex % 2 == 0 and not hex:find("[^0-9a-f]"),"Invalid backup encoding")
   json = hex:gsub("..",function(pair) return string.char(tonumber(pair,16)) end)
  else json = plugin:GetSetting(backupKey) end
  return game:GetService("HttpService"):JSONDecode(json)
 end)
 if not ok or type(records) ~= "table" then warn("DevKit: no readable source backup"); return end
 local history = game:GetService("ChangeHistoryService")
 local recording = history:TryBeginRecording("DevKitSourceRecovery","Recover script sources")
 if not recording then return end
 local folder = Instance.new("Folder")
 folder.Name = "DevKitRecoveredSources"
 local success,err = pcall(function()
  for _,record in records do
   local scriptCopy = Instance.new("ModuleScript")
   scriptCopy.Name = record.name
   scriptCopy.Source = record.source
   scriptCopy.Parent = folder
  end
  folder.Parent = game:GetService("ServerStorage")
 end)
 if not success then folder:Destroy(); history:FinishRecording(recording,Enum.FinishRecordingOperation.Cancel); warn(err); return end
 history:FinishRecording(recording,Enum.FinishRecordingOperation.Commit)
 Selection:Set({folder})
end
restoreSource.Click:Connect(function() recoverSource(false) end)
local previousSource = toolbar:CreateButton("Previous backup","Recover previous source backup","")
previousSource.Click:Connect(function() recoverSource(true) end)
local snapshots = {}
local backupWidget = plugin:CreateDockWidgetPluginGuiAsync("DevKitSnapshots", DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right,false,false,360,220,280,180))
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
 if RunService:IsRunning() then status.Text = "Stop playtesting first."; return end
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

-- Productivity panel: read-only global search and live local statistics.
local toolsWidget = plugin:CreateDockWidgetPluginGuiAsync("DevKitTools",DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right,false,false,420,500,300,300))
toolsWidget.Title = "DevKit / Search and metrics"
local toolsRoot = Instance.new("Frame")
toolsRoot.Size = UDim2.fromScale(1,1)
toolsRoot.BackgroundColor3 = Color3.fromRGB(24,26,32)
toolsRoot.Parent = toolsWidget
local metrics = label(toolsRoot,"Local Studio metrics",14)
metrics.Size = UDim2.new(1,-16,0,55)
metrics.Position = UDim2.fromOffset(8,0)
local query = Instance.new("TextBox")
query.Size = UDim2.new(1,-16,0,34)
query.Position = UDim2.fromOffset(8,60)
query.PlaceholderText = "Search names, script source or tags"
query.Text = ""
query.ClearTextOnFocus = false
query.Parent = toolsRoot
local searchButton = Instance.new("TextButton")
searchButton.Size = UDim2.new(1,-16,0,34)
searchButton.Position = UDim2.fromOffset(8,100)
searchButton.Text = "Search project"
searchButton.Parent = toolsRoot
local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1,-16,1,-150)
list.Position = UDim2.fromOffset(8,142)
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.fromOffset(0,0)
list.BackgroundTransparency = 1
list.Parent = toolsRoot
local order = Instance.new("UIListLayout")
order.Parent = list
local searching = false
searchButton.Activated:Connect(function()
 if searching or #query.Text < 2 then return end
 searching = true
 local needle = string.lower(query.Text)
 for _,child in list:GetChildren() do if child ~= order then child:Destroy() end end
 local found = 0
 local ok,err = pcall(function()
  for i,obj in game:GetDescendants() do
   local match = string.find(string.lower(obj.Name),needle,1,true)
   if not match and obj:IsA("LuaSourceContainer") then
    local readable,source = pcall(function() return obj.Source end)
    if readable then match = string.find(string.lower(source),needle,1,true) end
   end
   if not match then
    for _,tag in obj:GetTags() do if string.find(string.lower(tag),needle,1,true) then match = true; break end end
   end
   if match then
    found += 1
    if found <= 200 then
     local b = Instance.new("TextButton")
     b.Size = UDim2.new(1,-8,0,40)
     b.TextWrapped = true
     b.Text = obj:GetFullName()
     b.Parent = list
     b.Activated:Connect(function() if obj:IsDescendantOf(game) then Selection:Set({obj}) end end)
    end
   end
   if i % 500 == 0 then task.wait() end
  end
 end)
 searchButton.Text = ok and ("Search again ("..found.." matches; max 200 shown)") or ("Search incomplete: "..tostring(err))
 searching = false
end)
local metricsElapsed, frames = 0,0
local connection = RunService.Heartbeat:Connect(function(dt)
 if not toolsWidget.Enabled then metricsElapsed = 0; frames = 0; return end
 metricsElapsed += dt
 frames += 1
 if metricsElapsed >= 1 then
  local ok, memory = pcall(function() return game:GetService("Stats"):GetTotalMemoryUsageMb() end)
  metrics.Text = string.format("Local heartbeat: %.1f Hz | Memory: %s",frames/metricsElapsed,ok and string.format("%.0f MB",memory) or "unavailable")
  metricsElapsed = 0
  frames = 0
 end
end)
plugin.Unloading:Connect(function() connection:Disconnect() end)
local toolsToggle = toolbar:CreateButton("Search and metrics","Search project and view local metrics","")
toolsToggle.Click:Connect(function() toolsWidget.Enabled = not toolsWidget.Enabled end)

-- Safe productivity actions, scoped to explicit selection.
local organize = toolbar:CreateButton("Organize","Open bulk rename and optimization tools","")
local organizeWidget = plugin:CreateDockWidgetPluginGuiAsync("DevKitOrganize",DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right,false,false,360,300,300,250))
organizeWidget.Title = "DevKit / Organize"
local panel = Instance.new("Frame")
panel.Size = UDim2.fromScale(1,1)
panel.BackgroundColor3 = Color3.fromRGB(24,26,32)
panel.Parent = organizeWidget
local prefix = Instance.new("TextBox")
prefix.Size = UDim2.new(1,-16,0,36)
prefix.Position = UDim2.fromOffset(8,8)
prefix.PlaceholderText = "Rename prefix"
prefix.Text = ""
prefix.Parent = panel
local note = label(panel,"Select objects. Preview before applying.",14)
note.Position = UDim2.fromOffset(8,150)
note.Size = UDim2.new(1,-16,0,130)
local plan
local function makeButton(name,y,fn)
 local b = Instance.new("TextButton")
 b.Size = UDim2.new(1,-16,0,30)
 b.Position = UDim2.fromOffset(8,y)
 b.Text = name
 b.Parent = panel
 b.Activated:Connect(fn)
end
Selection.SelectionChanged:Connect(function() plan = nil end)
prefix:GetPropertyChangedSignal("Text"):Connect(function() plan = nil end)
makeButton("Preview numbered rename",48,function()
 plan = {}
 if prefix.Text == "" then note.Text = "Enter a prefix."; return end
 for i,obj in Selection:Get() do table.insert(plan,{obj,"Name",obj.Name,prefix.Text.."_"..i}) end
 note.Text = "Rename "..#plan.." selected objects. Apply to confirm."
end)
makeButton("Preview invisible part shadow optimization",82,function()
 plan = {}
 for _,obj in Selection:Get() do
  if obj:IsA("BasePart") and obj.Transparency == 1 and obj.CastShadow then table.insert(plan,{obj,"CastShadow",true,false}) end
 end
 note.Text = "Disable shadows on "..#plan.." selected fully transparent parts. Review intent."
end)
makeButton("Apply preview (undoable)",116,function()
 if RunService:IsRunning() or not plan or #plan == 0 then note.Text = "Stop playtesting and preview a change first."; return end
 for _,p in plan do if not p[1]:IsDescendantOf(game) or p[1][p[2]] ~= p[3] then plan = nil; note.Text = "Objects changed; preview again."; return end end
 local history = game:GetService("ChangeHistoryService")
 local recording = history:TryBeginRecording("DevKitOrganize","DevKit bulk edit")
 if not recording then return end
 local ok,err = pcall(function() for _,p in plan do p[1][p[2]] = p[4] end end)
 history:FinishRecording(recording,ok and Enum.FinishRecordingOperation.Commit or Enum.FinishRecordingOperation.Cancel)
 note.Text = ok and "Applied. Use Studio Undo to revert." or tostring(err)
 plan = nil
end)
organize.Click:Connect(function() organizeWidget.Enabled = not organizeWidget.Enabled end)

local dependencyToggle = toolbar:CreateButton("Dependencies","Inspect literal module dependencies","")
local depWidget = plugin:CreateDockWidgetPluginGuiAsync("DevKitDependencies",DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right,false,false,420,400,300,250))
depWidget.Title = "DevKit / Dependency report"
local depText = Instance.new("TextBox")
depText.Size = UDim2.new(1,-12,1,-12)
depText.Position = UDim2.fromOffset(6,6)
depText.MultiLine = true
depText.TextEditable = false
depText.TextWrapped = true
depText.TextYAlignment = Enum.TextYAlignment.Top
depText.TextXAlignment = Enum.TextXAlignment.Left
depText.ClearTextOnFocus = false
depText.Parent = depWidget
dependencyToggle.Click:Connect(function()
 depWidget.Enabled = not depWidget.Enabled
 if not depWidget.Enabled then return end
 local lines = {"Literal numeric require dependencies (heuristic; selected trees only)"}
 local seen = {}
 local function inspect(obj)
  if seen[obj] or #lines >= 200 or not obj:IsA("LuaSourceContainer") then return end
  seen[obj] = true
  local ok,source = pcall(function() return obj.Source end)
  if not ok then return end
  for id in source:gmatch("require%s*%(%s*(%d+)%s*%)") do
   table.insert(lines,obj:GetFullName().." -> "..id)
   if #lines >= 200 then break end
  end
 end
 for _,obj in Selection:Get() do
  inspect(obj)
  for _,child in obj:GetDescendants() do inspect(child) end
 end
 depText.Text = table.concat(lines,"\n")
end)

local reportWidget = plugin:CreateDockWidgetPluginGuiAsync("DevKitReport",DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right,false,false,480,500,300,250))
reportWidget.Title = "DevKit / Copyable audit report"
local report = Instance.new("TextBox")
report.Size = UDim2.new(1,-16,1,-16)
report.Position = UDim2.fromOffset(8,8)
report.MultiLine = true
report.TextEditable = false
report.TextWrapped = true
report.TextYAlignment = Enum.TextYAlignment.Top
report.TextXAlignment = Enum.TextXAlignment.Left
report.ClearTextOnFocus = false
report.Parent = reportWidget
local reportToggle = toolbar:CreateButton("Report","View and copy last audit report","")
reportToggle.Click:Connect(function() report.Text = lastReport; reportWidget.Enabled = not reportWidget.Enabled end)
local home = toolbar:CreateButton("Home","Open DevKit navigation","")
local homeWidget = plugin:CreateDockWidgetPluginGuiAsync("DevKitHome",DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right,false,false,320,420,240,280))
homeWidget.Title = "Roblox DevKit"
local nav = Instance.new("Frame")
nav.Size = UDim2.fromScale(1,1)
nav.BackgroundColor3 = Color3.fromRGB(24,26,32)
nav.Parent = homeWidget
local navLayout = Instance.new("UIListLayout")
navLayout.Padding = UDim.new(0,5)
navLayout.Parent = nav
for _,entry in {{"Diagnostics",widget},{"Assets",assetWidget},{"Asset editor",editWidget},{"Snapshots",backupWidget},{"Search and metrics",toolsWidget},{"Organize",organizeWidget},{"Dependencies",depWidget},{"Audit report",reportWidget}} do
 local b = Instance.new("TextButton")
 b.Size = UDim2.new(1,0,0,38)
 b.BackgroundColor3 = Color3.fromRGB(42,45,55)
 b.TextColor3 = Color3.new(1,1,1)
 b.Font = Enum.Font.Gotham
 b.Text = entry[1]
 b.Parent = nav
 b.Activated:Connect(function()
  if entry[2] == reportWidget then report.Text = lastReport end
  entry[2].Enabled = true
 end)
end
home.Click:Connect(function() homeWidget.Enabled = not homeWidget.Enabled end)
