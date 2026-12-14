param([string]$Library='C:\intelFPGA_lite\23.1std\quartus\eda\sim_lib\altera_mf.v')
$ErrorActionPreference='Stop'
Push-Location $PSScriptRoot
try {
 $compiler=(Get-Command iverilog.exe -ErrorAction Stop).Source
 $simulator=(Get-Command vvp.exe -ErrorAction Stop).Source
 function Invoke-RtlTest([string]$top,[string[]]$files,[string[]]$cases) {
   $out="tests/test-$top.vvp"
   & $compiler -g2012 -s $top -o $out @files
   if($LASTEXITCODE){throw "Compile status $LASTEXITCODE for $files"}
   foreach($case in $cases){
    $result=& $simulator $out "+game=$case"
    $result
    if($LASTEXITCODE -or !($result -match '^PASS')){throw "Test failed for $files $case"}
   }
 }
 Invoke-RtlTest size_test @('fpga/core/yb_score_size.sv','tests/size_test.sv') @('0')
 Invoke-RtlTest tb @('fpga/core/yb_scores.sv','tests/test_scores.sv') @('0')
 Invoke-RtlTest tb @('tests/menu_test.sv') @('0')
 $common=@('fpga/rtl/yb_pkg.sv','fpga/rtl/mem/yb_rom_loader.sv','fpga/core/yb_cart_input.sv')
 Invoke-RtlTest loadtest ($common+@('tests/loadtest.sv',$Library)) @('0','1','2','3','4')
 Invoke-RtlTest loadtest ($common+@('tests/wraptest.sv',$Library)) @('2')
} finally { Pop-Location }
