# Builds the standalone Windows player using dependencies already on this machine.
param([string]$Game = 'dmc', [string]$SdlDir = '', [string]$WgpuDir = '',
      [string]$Compiler = 'clang++', [ValidateRange(1, 64)][int]$Jobs = 8)
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
if ($Game -notmatch '^[a-zA-Z0-9_-]+$') { throw 'Game must be a folder name under generated.' }
$generated = Join-Path $repo "generated\$Game"
if (-not (Test-Path -LiteralPath (Join-Path $generated 'table.cpp') -PathType Leaf)) {
    throw "Generated game code is missing from $generated. Run the recompilers first (see HANDOFF.md)."
}
if (-not $SdlDir) {
    $sdl = Get-ChildItem -LiteralPath (Join-Path $repo 'third_party') -Directory -Filter 'SDL2-*' |
        Sort-Object Name -Descending | Where-Object {
            Test-Path -LiteralPath (Join-Path $_.FullName 'x86_64-w64-mingw32\lib\cmake\SDL2\sdl2-config.cmake')
        } | Select-Object -First 1
    if (-not $sdl) { throw 'SDL2 development files are missing. Set -SdlDir to the folder containing sdl2-config.cmake.' }
    $SdlDir = Join-Path $sdl.FullName 'x86_64-w64-mingw32\lib\cmake\SDL2'
}
if (-not $WgpuDir) { $WgpuDir = Join-Path $repo 'third_party\wgpu-native' }
$SdlDir = (Resolve-Path -LiteralPath $SdlDir).Path
$WgpuDir = (Resolve-Path -LiteralPath $WgpuDir).Path
$compilerPath = (Get-Command $Compiler -CommandType Application -ErrorAction Stop).Source
$out = Join-Path $repo "build\native-$Game"
& cmake -S $repo -B $out -G Ninja -DCMAKE_BUILD_TYPE=Release "-DCMAKE_CXX_COMPILER=$compilerPath" `
    "-DPS2_GENERATED=$generated" "-DSDL2_DIR=$SdlDir" "-DPS2_WGPU_DIR=$WgpuDir" `
    -DPS2_REQUIRE_NATIVE=ON -DPS2_BUILD_ACCURACY_TESTS=ON
if ($LASTEXITCODE) { exit $LASTEXITCODE }
& cmake --build $out --parallel $Jobs --target ps2_native_runtime ps2_native_host ps2_accuracy ps2_spu2_accuracy eerecomp vurecomp
if ($LASTEXITCODE) { exit $LASTEXITCODE }
& ctest --test-dir $out --output-on-failure
if ($LASTEXITCODE) { exit $LASTEXITCODE }
Write-Output "Native player ready at $out\ps2run.exe."
if ($Game -eq 'dmc') { Write-Output 'Open Play Devil May Cry.bat to play.' }
