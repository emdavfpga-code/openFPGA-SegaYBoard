# EmDav Sega Y Board for Analogue Pocket
param([string]$Quartus='C:\intelFPGA_lite\23.1std\quartus\bin64\quartus_sh.exe')
$ErrorActionPreference='Stop'
Push-Location (Join-Path $PSScriptRoot 'fpga')
try {
    & $Quartus --flow compile ap_core
    if($LASTEXITCODE -ne 0){throw "Quartus failed with exit code $LASTEXITCODE"}
    $image=[IO.File]::ReadAllBytes((Resolve-Path 'output_files\ap_core.rbf').Path)
    if($image.Length -lt 1000000){throw 'Incomplete FPGA image'}
    $reverse=New-Object byte[] 256
    for($i=0;$i -lt 256;$i++){
        $n=0
        for($j=0;$j -lt 8;$j++){$n=2*$n+(($i -shr $j) -band 1)}
        $reverse[$i]=$n
    }
    for($i=0;$i -lt $image.Length;$i++){$image[$i]=$reverse[$image[$i]]}
    $target=Join-Path $PSScriptRoot 'SD\Cores\EmDav.SegaYMulti\bitstream.rbf_r'
    [IO.File]::WriteAllBytes($target,$image)
    Get-FileHash -LiteralPath $target
    Get-Content output_files\ap_core.fit.summary
    Get-Content output_files\ap_core.sta.summary
    if(Select-String -Path output_files\ap_core.sta.summary -Pattern 'Slack\s*:\s*-' -Quiet){Write-Warning 'Negative timing slack. Review before hardware testing.'}
}finally{Pop-Location}
