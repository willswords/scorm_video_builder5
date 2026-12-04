<#
.SYNOPSIS
  Turns an MP4 into an HLS stream in several qualities, zipped for the SCORM Video Builder.

.DESCRIPTION
  Encodes the video at 1080p, 720p and 480p (only the sizes up to the video's own; it never
  enlarges), with AAC audio, cut into 6-second segments. The player then switches between them
  to suit each learner's connection. The result is a .zip to drop on step 1 of the builder.

  Needs ffmpeg and ffprobe (https://ffmpeg.org; on Windows: winget install Gyan.FFmpeg).

.PARAMETER InputFile
  The MP4 (or any video ffmpeg can read).

.PARAMETER Output
  The .zip to write. Default: next to the video, named <video>-hls.zip.

.PARAMETER Qualities
  The heights to make, for example 1080,720,480,360. Default: 1080,720,480. For a portrait video
  these are widths (the shorter side).

.PARAMETER Preset
  ffmpeg's speed/size trade-off: veryfast, faster, fast, medium (default), slow. Slower makes
  smaller files at the same picture quality.

.PARAMETER Force
  Replace the output zip if it already exists.

.EXAMPLE
  .\make-hls.ps1 "C:\Videos\Safety briefing.mp4"
  Writes "C:\Videos\Safety briefing-hls.zip" with 1080p, 720p and 480p.

.EXAMPLE
  .\make-hls.ps1 talk.mp4 -Qualities 720,480,360 -Preset veryfast
#>
param(
  [Parameter(Mandatory = $true, Position = 0)][string]$InputFile,
  [string]$Output,
  [int[]]$Qualities = @(1080, 720, 480),
  [ValidateSet('ultrafast', 'superfast', 'veryfast', 'faster', 'fast', 'medium', 'slow', 'slower')][string]$Preset = 'medium',
  [switch]$Force
)
$ErrorActionPreference = 'Stop'

# Video bitrates (kbit/s) for the usual heights; others are worked out from the height
$Bitrates = @{ 2160 = 14000; 1440 = 8000; 1080 = 5000; 720 = 2800; 540 = 2000; 480 = 1400; 360 = 800; 240 = 400 }
$SegmentSeconds = 6
$KeyframeSeconds = 2
$AudioKbps = 128

function Find-Tool($name) {
  $cmd = Get-Command $name -ErrorAction SilentlyContinue
  if (-not $cmd) { throw "$name isn't installed (or isn't on the PATH). Install ffmpeg, for example with: winget install Gyan.FFmpeg. Then open a new PowerShell window and try again." }
  $cmd.Source
}
$ffmpeg = Find-Tool 'ffmpeg'
$ffprobe = Find-Tool 'ffprobe'

if (-not (Test-Path -LiteralPath $InputFile -PathType Leaf)) { throw "Can't find the video $InputFile." }
$src = (Resolve-Path -LiteralPath $InputFile).Path
if (-not $Output) { $Output = Join-Path (Split-Path $src) ([IO.Path]::GetFileNameWithoutExtension($src) + '-hls.zip') }
$Output = [IO.Path]::GetFullPath($Output)
if ((Test-Path -LiteralPath $Output) -and -not $Force) { throw "$Output already exists. Add -Force to replace it." }

# -- What's in the video
$info = & $ffprobe -v error -print_format json -show_streams -show_format -- $src | Out-String | ConvertFrom-Json
if ($LASTEXITCODE -ne 0 -or -not $info) { throw "ffprobe couldn't read $src." }
$video = @($info.streams | Where-Object { $_.codec_type -eq 'video' -and -not ($_.disposition -and $_.disposition.attached_pic -eq 1) })[0]
if (-not $video) { throw "$src has no video." }
$hasAudio = [bool](@($info.streams | Where-Object { $_.codec_type -eq 'audio' }).Count)
$w = [int]$video.width; $h = [int]$video.height
# A phone video stored sideways with a rotation flag is shown (and encoded by ffmpeg) turned upright
$rotation = 0
if ($video.side_data_list) { foreach ($sd in $video.side_data_list) { if ($sd.rotation) { $rotation = [int]$sd.rotation } } }
if (-not $rotation -and $video.tags -and $video.tags.rotate) { $rotation = [int]$video.tags.rotate }
if ([math]::Abs($rotation) % 180 -eq 90) { $t = $w; $w = $h; $h = $t }
$portrait = $h -gt $w
$short = [math]::Min($w, $h)
$duration = [double]$info.format.duration

# The sizes to make: the ones asked for, up to the video's own size
$sizes = @($Qualities | Sort-Object -Descending -Unique | Where-Object { $_ -le $short })
if (-not $sizes.Count) { $sizes = @([int]([math]::Floor($short / 2) * 2)) }

function Format-Duration([double]$seconds) {
  $t = [TimeSpan]::FromSeconds([math]::Round($seconds))
  if ($t.TotalHours -ge 1) { return $t.ToString('h\:mm\:ss') }
  $t.ToString('m\:ss')
}

function Get-Kbps([int]$height) {
  if ($Bitrates.ContainsKey($height)) { return $Bitrates[$height] }
  [int](2800 * [math]::Pow($height / 720.0, 1.5))
}

$names = @($sizes | ForEach-Object { "$($_)p" })
Write-Host ("{0}: {1}x{2}, {3}{4}" -f (Split-Path $src -Leaf), $w, $h, (Format-Duration $duration), $(if ($hasAudio) { ', with sound' } else { ', no sound' }))
Write-Host ("Making {0} ({1})..." -f ($names -join ', '), $(if ($sizes.Count -gt 1) { "$($sizes.Count) qualities" } else { 'one quality' }))

# -- Encode
$work = Join-Path ([IO.Path]::GetTempPath()) ('make-hls-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $work | Out-Null
try {
  $n = $sizes.Count
  # Forward slashes: ffmpeg writes these paths into the main playlist
  $workFs = $work.Replace('\', '/')
  $scale = if ($portrait) { 'scale={0}:-2' } else { 'scale=-2:{0}' }
  $outs = for ($i = 0; $i -lt $n; $i++) { "[v$i]" }
  $filter = "[0:v]split=$n" + ($outs -join '') + ';' + ((0..($n - 1) | ForEach-Object { "[v$_]" + ($scale -f $sizes[$_]) + "[o$_]" }) -join ';')
  $ffArgs = @('-hide_banner', '-loglevel', 'error', '-stats', '-y', '-i', $src, '-filter_complex', $filter)
  for ($i = 0; $i -lt $n; $i++) {
    $k = Get-Kbps $sizes[$i]
    $ffArgs += @('-map', "[o$i]", "-b:v:$i", "${k}k", "-maxrate:v:$i", ("{0}k" -f [int]($k * 1.07)), "-bufsize:v:$i", ("{0}k" -f [int]($k * 1.5)))
  }
  if ($hasAudio) { for ($i = 0; $i -lt $n; $i++) { $ffArgs += @('-map', '0:a:0') } }
  $ffArgs += @('-c:v', 'libx264', '-preset', $Preset, '-profile:v', 'high', '-pix_fmt', 'yuv420p',
    # A keyframe every 2 seconds, so every quality can switch at the same points
    '-force_key_frames', "expr:gte(t,n_forced*$KeyframeSeconds)", '-sc_threshold', '0')
  if ($hasAudio) { $ffArgs += @('-c:a', 'aac', '-b:a', "${AudioKbps}k", '-ac', '2') }
  $map = (0..($n - 1) | ForEach-Object { if ($hasAudio) { "v:$_,a:$_,name:$($names[$_])" } else { "v:$_,name:$($names[$_])" } }) -join ' '
  $ffArgs += @('-f', 'hls', '-hls_time', $SegmentSeconds, '-hls_playlist_type', 'vod', '-hls_flags', 'independent_segments',
    '-hls_segment_filename', ($workFs + '/%v/segment_%03d.ts'), '-master_pl_name', 'master.m3u8',
    '-var_stream_map', $map, ($workFs + '/%v/index.m3u8'))
  $started = Get-Date
  & $ffmpeg @ffArgs
  if ($LASTEXITCODE -ne 0) { throw "ffmpeg stopped with an error (exit code $LASTEXITCODE)." }
  if (-not (Test-Path (Join-Path $work 'master.m3u8'))) { throw "ffmpeg didn't write the playlist." }

  # -- Zip (stored: segments don't compress)
  Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
  if (Test-Path -LiteralPath $Output) { Remove-Item -LiteralPath $Output -Force }
  # Entry names with "/" (the zip standard), which Windows PowerShell's own zipping doesn't use
  $zip = [IO.Compression.ZipFile]::Open($Output, [IO.Compression.ZipArchiveMode]::Create)
  try {
    foreach ($file in Get-ChildItem -LiteralPath $work -Recurse -File) {
      $name = $file.FullName.Substring($work.Length + 1).Replace('\', '/')
      [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file.FullName, $name, [IO.Compression.CompressionLevel]::NoCompression)
    }
  } finally { $zip.Dispose() }
} finally {
  Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
}

$size = (Get-Item -LiteralPath $Output).Length
Write-Host ("Done in {0}: {1} ({2:N1} MB)" -f (Format-Duration ((Get-Date) - $started).TotalSeconds), $Output, ($size / 1MB))
if ($size -gt 4GB) { Write-Warning 'The zip is over 4 GB, which the builder (and a SCORM package) can''t hold. Try fewer qualities (-Qualities 720,480) or a shorter video.' }
Write-Host 'Next: drop the zip on step 1 of the SCORM Video Builder.'
