# いいね回り1回分を data.json に追記して GitHub に送る
# 例: & C:\Users\ryoma\claude\doteppan-x-tracker\update.ps1 -Date 2026-12-27 -Time 09:00 -Rec 40 -Fol 20 -Follow 5 -Received 3 -Followers 41 -Following 27 -Status 完了 -Note ""
param(
  [Parameter(Mandatory)][string]$Date, [Parameter(Mandatory)][string]$Time,
  [int]$Rec = 0, [int]$Fol = 0, [int]$Follow = 0, [int]$Received = 0,
  [int]$Followers = -1, [int]$Following = -1,
  [string]$Status = "完了", [string]$Note = ""
)
$ErrorActionPreference = "Stop"
$env:GH_CONFIG_DIR = "C:\Users\ryoma\.config\gh"
$git = "C:\Program Files\Git\cmd\git.exe"
$dir = $PSScriptRoot
$file = Join-Path $dir "data.json"
Set-Location $dir
& $git pull -q --rebase

$data = Get-Content -Raw -Encoding UTF8 $file | ConvertFrom-Json
$id = "{0}T{1}" -f $Date, $Time.Replace(':', '-')
if (@($data.runs | Where-Object { $_.id -eq $id }).Count) { $id = "$id-2" }
$run = [pscustomobject]@{ id = $id; date = $Date; time = $Time; rec = $Rec; fol = $Fol; follow = $Follow; received = $Received; status = $Status; note = $Note }
$data.runs = @($data.runs) + $run

$day = @($data.daily | Where-Object { $_.date -eq $Date })[0]
if (-not $day) { $day = [pscustomobject]@{ date = $Date; followers = $null; following = $null; received = 0 }; $data.daily = @($data.daily) + $day }
if ($Followers -ge 0) { $day.followers = $Followers }
if ($Following -ge 0) { $day.following = $Following }
$day.received = [int]$day.received + $Received

$data.updatedAt = (Get-Date).ToString("yyyy-MM-ddTHH:mm:sszzz")
$json = $data | ConvertTo-Json -Depth 5
[IO.File]::WriteAllText($file, $json, (New-Object System.Text.UTF8Encoding $false))

& $git add data.json
& $git commit -q -m "記録 $Date $Time"
& $git push -q
"pushed $id"
