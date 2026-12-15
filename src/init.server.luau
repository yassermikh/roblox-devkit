-- Roblox DevKit v1.3.0
-- Studio-only, project diagnostics and session snapshots.
assert(plugin, "DevKit must run as a Studio plugin")
local RunService = game:GetService("RunService")
local Selection = game:GetService("Selection")
local toolbar = plugin:CreateToolbar("DevKit")
local toggle = toolbar:CreateButton("DevKit", "Open Roblox DevKit", "rbxassetid://14978048121", "DevKit")
toggle.ClickableWhenViewportHidden = true
local info = DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right, false, true, 850, 620, 580, 440)
local widget = plugin:CreateDockWidgetPluginGuiAsync("RobloxDevKit", info)
widget.Title = "Roblox DevKit  |  Workspace"
local palette = {
 bg = Color3.fromRGB(17,20,28), sidebar = Color3.fromRGB(23,28,39),
 panel = Color3.fromRGB(30,36,49), border = Color3.fromRGB(48,57,73),
 text = Color3.fromRGB(231,238,250), muted = Color3.fromRGB(151,166,187),
 accent = Color3.fromRGB(74,119,244), hover = Color3.fromRGB(48,61,84)
}
local function round(obj, n)
 local c = Instance.new("UICorner")
 c.CornerRadius = UDim.new(0,n)
 c.Parent = obj
end
local function frame(parent, name, color)
 local x = Instance.new("Frame")
 x.Name = name
 x.BorderSizePixel = 0
 x.BackgroundColor3 = color
 x.Parent = parent
 return x
end
local function styledText(parent, value, size, color, bold)
 local t = Instance.new("TextLabel")
 t.BackgroundTransparency = 1
 t.Text = value
 t.TextSize = size
 t.TextColor3 = color
 t.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
 t.TextXAlignment = Enum.TextXAlignment.Left
 t.TextWrapped = true
 t.Parent = parent
 return t
end
local shell = frame(widget,"DevKitShell",palette.bg)
shell.Size = UDim2.fromScale(1,1)
local side = frame(shell,"Sidebar",palette.sidebar)
side.Size = UDim2.new(0,172,1,0)
local mark = styledText(side,"DK",17,palette.text,true)
mark.BackgroundTransparency = 0
mark.BackgroundColor3 = palette.accent
mark.TextXAlignment = Enum.TextXAlignment.Center
mark.Size = UDim2.fromOffset(38,38)
mark.Position = UDim2.fromOffset(12,12)
round(mark,10)
local brand = styledText(side,"DEVKIT",15,palette.text,true)
brand.Position = UDim2.fromOffset(60,10)
brand.Size = UDim2.fromOffset(108,24)
local ver = styledText(side,"VERSION 1.3",10,palette.muted,false)
ver.Position = UDim2.fromOffset(60,34)
ver.Size = UDim2.fromOffset(108,18)
local nav = Instance.new("ScrollingFrame")
nav.BackgroundTransparency = 1
nav.BorderSizePixel = 0
nav.Position = UDim2.fromOffset(10,72)
nav.Size = UDim2.new(1,-20,1,-114)
nav.CanvasSize = UDim2.new()
nav.AutomaticCanvasSize = Enum.AutomaticSize.Y
nav.ScrollBarThickness = 3
nav.Parent = side
local navLayout = Instance.new("UIListLayout")
navLayout.SortOrder = Enum.SortOrder.LayoutOrder
navLayout.Padding = UDim.new(0,5)
navLayout.Parent = nav
local foot = styledText(side,"LOCAL  /  STUDIO",10,palette.muted,true)
foot.Position = UDim2.new(0,12,1,-34)
foot.Size = UDim2.new(1,-24,0,20)
local header = frame(shell,"Header",palette.bg)
header.Position = UDim2.fromOffset(188,10)
header.Size = UDim2.new(1,-200,0,66)
local heading = styledText(header,"Dashboard",24,palette.text,true)
heading.Size = UDim2.new(1,0,0,34)
local subheading = styledText(header,"Your project workspace",12,palette.muted,false)
subheading.Position = UDim2.fromOffset(0,36)
subheading.Size = UDim2.new(1,0,0,28)
local content = frame(shell,"Content",palette.bg)
content.Position = UDim2.fromOffset(182,82)
content.Size = UDim2.new(1,-192,1,-94)
local function page(name)
 local p = frame(content,name,palette.bg)
 p.Size = UDim2.fromScale(1,1)
 p.Visible = false
 return p
end
local diagnosticsPage = page("Diagnostics")
local root = Instance.new("Frame")
root.Size = UDim2.fromScale(1,1)
root.BackgroundColor3 = Color3.fromRGB(24,26,32)
root.Parent = diagnosticsPage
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
local assetWidget = page("asset")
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
-- Explicit bulk replacement of supported asset references in selected trees.
local editWidget = page("edit")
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
-- Persistent source-only backups stored in local plugin settings.
local backupKey = "SourceBackupV1_"..tostring(game.PlaceId)
local function captureSource()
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
end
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
local snapshots = {}
local backupWidget = page("backup")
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
plugin.Unloading:Connect(function()
 for _, saved in snapshots do saved:Destroy() end
end)
scan.Activated:Connect(run)
toggle.Click:Connect(function() widget.Enabled = not widget.Enabled end)
widget:GetPropertyChangedSignal("Enabled"):Connect(function() toggle:SetActive(widget.Enabled) end)

-- Productivity panel: read-only global search and live local statistics.
local toolsWidget = page("tools")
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
 if not widget.Enabled or not toolsWidget.Visible then metricsElapsed = 0; frames = 0; return end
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

-- Safe productivity actions, scoped to explicit selection.
local organizeWidget = page("organize")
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

local depWidget = page("dep")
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
local function refreshDependencies()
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
end

local reportWidget = page("report")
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

-- Unified pages: every action is reachable from one docked workspace.
action("Save selected script sources",180,captureSource)
action("Recover latest source backup",220,function() recoverSource(false) end)
action("Recover previous source backup",260,function() recoverSource(true) end)
local backupHelp = label(backupRoot,"Source backups require a published place ID. Recovery creates ModuleScripts in ServerStorage. See Studio Output for backup status.",12)
backupHelp.Position = UDim2.fromOffset(8,302)
backupHelp.Size = UDim2.new(1,-16,0,72)
-- Ensure the backup controls remain reachable in smaller docks.
local backupScroll = Instance.new("ScrollingFrame")
backupScroll.Size = UDim2.fromScale(1,1)
backupScroll.BackgroundTransparency = 1
backupScroll.BorderSizePixel = 0
backupScroll.CanvasSize = UDim2.fromOffset(0,390)
backupScroll.ScrollBarThickness = 5
backupScroll.Parent = backupWidget
backupRoot.Parent = backupScroll
backupRoot.Size = UDim2.new(1,-8,0,390)
depText.Position = UDim2.fromOffset(8,50)
depText.Size = UDim2.new(1,-16,1,-58)
local depRefresh = Instance.new("TextButton")
depRefresh.Text = "Refresh selected dependencies"
depRefresh.Size = UDim2.new(1,-16,0,36)
depRefresh.Position = UDim2.fromOffset(8,6)
depRefresh.Parent = depWidget
depRefresh.Activated:Connect(refreshDependencies)
local dashboard = page("Dashboard")
local settings = page("Settings")
local pages = {}
local current
local function selectPage(name)
 local selected = pages[name]
 if not selected then return end
 for _,p in pairs(pages) do
  p.panel.Visible = p == selected
  p.button.BackgroundColor3 = p == selected and palette.accent or palette.sidebar
  p.button.TextColor3 = p == selected and palette.text or palette.muted
 end
 current = name
 heading.Text = name
 subheading.Text = selected.description
 if name == "Reports" then report.Text = lastReport end
 if name == "Dependencies" then refreshDependencies() end
end
local function navItem(name, description, panel)
 local b = Instance.new("TextButton")
 b.Name = name
 b.Size = UDim2.new(1,-4,0,34)
 b.Text = "   "..name
 b.TextXAlignment = Enum.TextXAlignment.Left
 b.TextSize = 13
 b.TextColor3 = palette.muted
 b.BackgroundColor3 = palette.sidebar
 b.BorderSizePixel = 0
 b.Font = Enum.Font.GothamMedium
 b.AutoButtonColor = false
 b.LayoutOrder = #nav:GetChildren()
 round(b,7)
 b.Parent = nav
 pages[name] = {panel=panel,button=b,description=description}
 b.Activated:Connect(function() selectPage(name) end)
 b.MouseEnter:Connect(function() if current ~= name then b.BackgroundColor3 = palette.hover end end)
 b.MouseLeave:Connect(function() if current ~= name then b.BackgroundColor3 = palette.sidebar end end)
end
navItem("Dashboard","Your project workspace",dashboard)
navItem("Diagnostics","Scan, filter and inspect project findings",diagnosticsPage)
navItem("Assets","Browse asset references across the project",assetWidget)
navItem("Asset editor","Preview and apply reversible reference changes",editWidget)
navItem("Search & metrics","Find instances, scripts and tags",toolsWidget)
navItem("Organize","Preview bulk renaming and optimization",organizeWidget)
navItem("Backups","Session snapshots and local source recovery",backupWidget)
navItem("Dependencies","Inspect literal module dependencies",depWidget)
navItem("Reports","Review and copy your last diagnostic report",reportWidget)
navItem("Settings","About this build and safety information",settings)
local function homeCard(parent, y, titleText, detail, buttonText, callback)
 local c = frame(parent,"Card",palette.panel)
 c.Size = UDim2.new(1,-12,0,112)
 c.Position = UDim2.fromOffset(6,y)
 round(c,10)
 local a = styledText(c,titleText,16,palette.text,true)
 a.Position = UDim2.fromOffset(12,8); a.Size = UDim2.new(1,-24,0,24)
 local d = styledText(c,detail,12,palette.muted,false)
 d.Position = UDim2.fromOffset(12,34); d.Size = UDim2.new(1,-24,0,34)
 local b = Instance.new("TextButton")
 b.Name = "PrimaryAction"
 b.Text = buttonText
 b.Position = UDim2.fromOffset(12,76); b.Size = UDim2.new(1,-24,0,28)
 b.Parent = c
 b.Activated:Connect(callback)
end
local dashScroll = Instance.new("ScrollingFrame")
dashScroll.BackgroundTransparency = 1
dashScroll.BorderSizePixel = 0
dashScroll.Size = UDim2.fromScale(1,1)
dashScroll.CanvasSize = UDim2.fromOffset(0,366)
dashScroll.ScrollBarThickness = 5
dashScroll.Parent = dashboard
homeCard(dashScroll,4,"Project health","Scan for performance, cleanup and advisory security findings.","Run project scan",function() selectPage("Diagnostics"); run() end)
homeCard(dashScroll,124,"Asset management","Find references and make previewable, undoable changes.","Browse assets",function() selectPage("Assets") end)
homeCard(dashScroll,244,"Recovery tools","Create session snapshots or back up selected script sources.","Open backups",function() selectPage("Backups") end)
local about = styledText(settings,"Roblox DevKit 1.3.0\nMIT License | Local Studio tools\n\nDiagnostics are heuristic, not measured performance or a security guarantee. Changes require a preview where applicable. Source backups are not full project backups.\n\nUse Studio Undo for supported edits. Test on a disposable place before editing production projects.",14,palette.text,false)
about.TextYAlignment = Enum.TextYAlignment.Top
about.Position = UDim2.fromOffset(12,12)
about.Size = UDim2.new(1,-24,1,-24)
local function polish(obj)
 if obj:IsA("TextButton") and not obj:IsDescendantOf(nav) then
  obj.BorderSizePixel = 0
  obj.BackgroundColor3 = obj.Name == "PrimaryAction" and palette.accent or palette.panel
  obj.TextColor3 = palette.text
  obj.Font = Enum.Font.GothamMedium
  obj.TextSize = 13
  obj.TextWrapped = true
  obj.AutoButtonColor = false
  round(obj,7)
  local base = obj.BackgroundColor3
  obj.MouseEnter:Connect(function() obj.BackgroundColor3 = palette.hover end)
  obj.MouseLeave:Connect(function() obj.BackgroundColor3 = base end)
 elseif obj:IsA("TextBox") then
  obj.BackgroundColor3 = palette.panel
  obj.TextColor3 = palette.text
  obj.PlaceholderColor3 = palette.muted
  obj.Font = Enum.Font.Gotham
  obj.TextSize = 13
  obj.BorderSizePixel = 0
  round(obj,7)
  local pad = Instance.new("UIPadding")
  pad.PaddingLeft = UDim.new(0,8); pad.PaddingRight = UDim.new(0,8)
  pad.Parent = obj
 elseif obj:IsA("ScrollingFrame") then
  obj.BorderSizePixel = 0
  obj.ScrollBarImageColor3 = palette.muted
 elseif obj:IsA("Frame") and obj.BackgroundColor3 == Color3.fromRGB(24,26,32) then
  obj.BackgroundColor3 = palette.bg
  obj.BorderSizePixel = 0
 end
end
for _,obj in content:GetDescendants() do polish(obj) end
content.DescendantAdded:Connect(polish)
selectPage("Dashboard")
