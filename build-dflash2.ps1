$ErrorActionPreference = 'Stop'

$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$SourceDir = Join-Path $RepoRoot 'llama.cpp-dflash2'
$BuildDir = Join-Path $RepoRoot 'build'

$vsDevCmd = 'C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat'
if (-not (Test-Path -LiteralPath $vsDevCmd)) {
    throw "Visual Studio Build Tools not found: $vsDevCmd"
}
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw 'Git is required.' }

if (-not (Test-Path -LiteralPath $SourceDir)) {
    git clone https://github.com/ggml-org/llama.cpp.git $SourceDir
}
Push-Location $SourceDir
try {
    git fetch origin pull/27342/head:dflash2
    git switch dflash2
} finally {
    Pop-Location
}

$cmake = 'C:\Program Files\CMake\bin\cmake.exe'
if (-not (Test-Path -LiteralPath $cmake)) { $cmake = 'cmake' }

$cmd = @"
call "$vsDevCmd" && "$cmake" -S "$SourceDir" -B "$BuildDir" -G Ninja -DGGML_CUDA=ON -DLLAMA_BUILD_SERVER=ON -DLLAMA_BUILD_TOOLS=ON -DLLAMA_BUILD_TESTS=OFF -DLLAMA_BUILD_EXAMPLES=OFF -DLLAMA_BUILD_COMMON=ON -DLLAMA_BUILD_UI=OFF -DLLAMA_CURL=OFF -DCMAKE_BUILD_TYPE=Release && "$cmake" --build "$BuildDir" --config Release --parallel 16
"@
cmd.exe /d /s /c $cmd
if ($LASTEXITCODE -ne 0) { throw "Build failed with exit code $LASTEXITCODE" }
Write-Host "Built: $BuildDir\bin\llama-server.exe"
