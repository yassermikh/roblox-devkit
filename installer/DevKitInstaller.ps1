Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = 'Stop'
$form = New-Object Windows.Forms.Form
$form.Text = 'Roblox DevKit Installer'
$form.Size = New-Object Drawing.Size(570,310)
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false
function Add-Control($type,$text,$x,$y,$w,$h) {
 $c = New-Object "Windows.Forms.$type"
 $c.Text = $text
 $c.SetBounds($x,$y,$w,$h)
 $form.Controls.Add($c)
 return $c
}
$null = Add-Control Label 'Roblox DevKit | Install, update or uninstall' 18 15 520 30
$null = Add-Control Label 'Select your Studio local Plugins folder:' 18 48 520 24
$folder = Add-Control ComboBox '' 18 75 420 30
$standard = Join-Path $env:LOCALAPPDATA 'Roblox\Plugins'
$null = $folder.Items.Add($standard)
foreach ($base in @($env:LOCALAPPDATA,$env:APPDATA)) {
 foreach ($name in @('Voidstrap','Bloxstrap','Fishstrap')) {
  foreach ($relative in @('Plugins','Roblox\Plugins')) {
   $candidate = Join-Path (Join-Path $base $name) $relative
   if (Test-Path -LiteralPath $candidate -PathType Container) { $null = $folder.Items.Add($candidate) }
  }
 }
}
$folder.Text = $standard
$browse = Add-Control Button 'Browse...' 445 75 90 30
$browse.Add_Click({
 $dialog = New-Object Windows.Forms.FolderBrowserDialog
 $dialog.Description = 'Choose the local Plugins folder used by Roblox Studio'
 if ($dialog.ShowDialog() -eq 'OK') { $folder.Text = $dialog.SelectedPath }
 $dialog.Dispose()
})
$progress = Add-Control ProgressBar '' 18 118 517 22
$status = Add-Control Label 'Close Studio before installing. Custom launchers may need Browse.' 18 150 517 55
$install = Add-Control Button 'Install / Update' 18 215 245 35
$remove = Add-Control Button 'Uninstall' 275 215 260 35
function Invoke-Change([bool]$uninstall) {
 $progress.Value = 0
 try {
  if (Get-Process RobloxStudioBeta -ErrorAction SilentlyContinue) { throw 'Close Roblox Studio first.' }
  if ([string]::IsNullOrWhiteSpace($folder.Text) -or -not [IO.Path]::IsPathRooted($folder.Text)) { throw 'Choose an absolute Plugins folder.' }
  $dir = [IO.Path]::GetFullPath($folder.Text)
  if ((Split-Path $dir -Leaf) -ne 'Plugins') { throw 'Choose a folder named Plugins.' }
  $dest = Join-Path $dir 'RobloxDevKit.rbxm'
  $source = Join-Path $PSScriptRoot 'RobloxDevKit.rbxm'
  $progress.Value = 25
  if ($uninstall) {
   if (!(Test-Path -LiteralPath $dest -PathType Leaf)) { throw 'DevKit was not found in this folder.' }
   if ([Windows.Forms.MessageBox]::Show("Remove DevKit from $dir ?",'Confirm','YesNo') -ne 'Yes') { $progress.Value = 0; return }
   Remove-Item -LiteralPath $dest
   $status.Text = 'Uninstalled. Existing backup files are retained.'
  } else {
   if (!(Test-Path -LiteralPath $source -PathType Leaf)) { throw 'Extract the entire ZIP first.' }
   if ([Windows.Forms.MessageBox]::Show("Install DevKit into $dir ?",'Confirm','YesNo') -ne 'Yes') { $progress.Value = 0; return }
   New-Item -ItemType Directory -Path $dir -Force | Out-Null
   $temp = Join-Path $dir ('DevKit-' + [guid]::NewGuid().ToString() + '.tmp')
   try {
    Copy-Item -LiteralPath $source -Destination $temp
    if ((Get-FileHash -LiteralPath $source).Hash -ne (Get-FileHash -LiteralPath $temp).Hash) { throw 'Copy verification failed.' }
    $progress.Value = 65
    if (Test-Path -LiteralPath $dest) {
     $backup = $dest + '.' + [guid]::NewGuid().ToString() + '.bak'
     [IO.File]::Replace($temp,$dest,$backup)
    } else { [IO.File]::Move($temp,$dest) }
    $status.Text = 'Installed and verified. Open Studio and check Plugins.'
   } finally { if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp } }
  }
  $progress.Value = 100
 } catch { $status.Text = $_.Exception.Message; $progress.Value = 0 }
}
$install.Add_Click({ Invoke-Change $false })
$remove.Add_Click({ Invoke-Change $true })
[void]$form.ShowDialog()
