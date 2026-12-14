# EmDav Sega Y Board v0.1.1. Run with PowerShell 7 on Windows after Build.ps1.
[CmdletBinding()]param([string]$OutputDirectory=(Join-Path $PSScriptRoot 'dist'))
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$version='0.1.1'
$sd=Join-Path $PSScriptRoot 'SD'
$original="$sd\Cores\EmDav.SegaYMulti"
$hash=(Get-FileHash "$original\bitstream.rbf_r").Hash
$games=Get-Content "$PSScriptRoot\games.json" -Raw | ConvertFrom-Json -AsHashtable
$out=Join-Path $OutputDirectory "EmDav-SegaYBoard-v$version-Pocket"
if(Test-Path $out){throw "Use a fresh output directory. $out already exists."}
New-Item "$out\Platforms\_images" -Type Directory -Force | Out-Null
foreach($folder in 'Assets','Presets'){Copy-Item "$sd\$folder" $out -Recurse}
foreach($file in 'games.json','LICENSE','Verification.txt'){Copy-Item "$PSScriptRoot\$file" $out}
# Original EmDav mark in Pocket pixel order, 150 columns by 165 rows
$compressed=[IO.MemoryStream]::new([Convert]::FromBase64String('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'))
$stream=[IO.Compression.GZipStream]::new($compressed,[IO.Compression.CompressionMode]::Decompress)
$mark=[IO.MemoryStream]::new()
$stream.CopyTo($mark)
$stream.Dispose()
if($mark.Length -ne 49500){throw 'Invalid logo size'}
$guide=Get-Content "$PSScriptRoot\README.md" -Raw
$guide=$guide -replace '\(([\w-]+\.(?:svg|png))\)',('(https://raw.githubusercontent.com/emdavfpga-code/openFPGA-SegaYBoard/v'+$version+'/$1)')
$guide.Replace('(SHA256SUMS.txt)',"(https://github.com/emdavfpga-code/openFPGA-SegaYBoard/blob/v$version/SHA256SUMS.txt)")|Set-Content "$out\README.md" -Encoding utf8NoBOM
function Write-PlatformCard($id,$name,$subtitle){
    $canvas=[Drawing.Bitmap]::new(521,165)
    $g=[Drawing.Graphics]::FromImage($canvas)
    $g.Clear([Drawing.Color]::White)
    $g.TextRenderingHint=[Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $ink=[Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(103,103,103))
    $size=29
    do{
        $size--
        $font=[Drawing.Font]::new('Arial',$size,[Drawing.FontStyle]::Bold,[Drawing.GraphicsUnit]::Pixel)
        if($g.MeasureString($name,$font).Width -le 334){break}
        $font.Dispose()
    }while($size -gt 15)
    $sub=[Drawing.Font]::new('Arial',17,[Drawing.FontStyle]::Bold,[Drawing.GraphicsUnit]::Pixel)
    $g.DrawString($name.ToUpperInvariant(),$font,[Drawing.Brushes]::Black,166,48)
    $g.FillRectangle($ink,170,112,331,3)
    $g.DrawString($subtitle,$sub,$ink,168,122)
    $g.Dispose()
    $ink.Dispose()
    $font.Dispose()
    $sub.Dispose()
    $pixels=[byte[]]::new(171930)
    $mark.ToArray().CopyTo($pixels,122430)
    for($x=150;$x -lt 521;$x++){
        for($y=0;$y -lt 165;$y++){
            $pixels[2*((520-$x)*165+$y)]=255-$canvas.GetPixel($x,$y).R
        }
    }
    $canvas.Dispose()
    [IO.File]::WriteAllBytes("$out\Platforms\_images\$id.bin",$pixels)
}
function Write-CoreJson($obj,$path){$obj|ConvertTo-Json -Depth 30 -Compress|Set-Content $path -Encoding utf8NoBOM}
foreach($key in (@('multi')+@($games.Keys))){
    $multi=$key -eq 'multi'
    $meta=Get-Content "$original\core.json" -Raw|ConvertFrom-Json
    $platform=Get-Content "$sd\Platforms\segaymulti.json" -Raw|ConvertFrom-Json
    if($multi){
        $name='Sega Y Board'
        $id='segaymulti'
        $short='SegaYMulti'
        $caption='FIVE-GAME COLLECTION'
    }else{
        $name=$games[$key][0]
        $id="sy$key"
        $short='SegaY'+$key
        $caption='SEGA Y BOARD'
        $platform.platform.category='Arcade'
        $platform.platform.year=@{gforce2=1988;gloc=1990;pdrift=1988;rchase=1991;strkfgtr=1991}[$key]
        New-Item "$out\Assets\$id\common" -ItemType Directory -Force |Out-Null
    }
    $platform.platform.name=$name
    Write-CoreJson $platform "$out\Platforms\$id.json"
    Write-PlatformCard $id $name $caption
    $folder="$out\Cores\EmDav.$short"
    New-Item $folder -ItemType Directory -Force|Out-Null
    foreach($file in 'audio.json','video.json','input.json','variants.json','bitstream.rbf_r','info.txt','interact.json','data.json'){
        Copy-Item "$original\$file" $folder
    }
    $m=$meta.core.metadata
    $m.shortname=$short
    $m.platform_ids=@($id)
    $m.version=$version
    $m.date_release='2026-12-14'
    $m.url='https://github.com/emdavfpga-code/openFPGA-SegaYBoard'
    $m.description="$name | Early Release | Port by EmDav"
    if($m.description.Length -gt 63){throw $name}
    Write-CoreJson $meta "$folder\core.json"
    if(!$multi){
        Copy-Item "$sd\Presets\EmDav.SegaYMulti\Interact\segaymulti\$name.json" "$folder\interact.json" -Force
        $data=Get-Content "$original\data.json" -Raw|ConvertFrom-Json
        $rom=$data.data.data_slots[1]
        $rom.id=0
        $rom.parameters='0x8'
        $rom|Add-Member -NotePropertyName filename -NotePropertyValue "$key.rom"
        $save=$data.data.data_slots[2]
        $save.parameters='0x22'
        $save.filename="$key.ybs"
        $data.data.data_slots=@($rom)
        if($key -ne 'strkfgtr'){$data.data.data_slots+=@($save)}
        Write-CoreJson $data "$folder\data.json"
        $info=Get-Content "$original\info.txt"
        $info[0]="$name | EmDav | Sega Y Board v$version"
        $info|Set-Content "$folder\info.txt" -Encoding utf8NoBOM
    }else{
        (Get-Content "$folder\info.txt" -Raw).Replace('v0.1.0',"v$version")|Set-Content "$folder\info.txt" -Encoding utf8NoBOM
    }
    if((Get-FileHash "$folder\bitstream.rbf_r").Hash -ne $hash){throw 'Bitstream mismatch'}
}
New-Item "$out\Assets\segaymulti\common" -ItemType Directory -Force|Out-Null
[IO.Compression.ZipFile]::CreateFromDirectory($out,"$out.zip")
Get-FileHash "$out.zip"


