$ErrorActionPreference = 'Stop'

# Change these paths for your machine. Do not commit local model paths.
$Server = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) 'build\bin\llama-server.exe'
$TargetModel = 'E:\MODELS\Qwen3.8-27B-gguf\Qwen3.8-27B-Uncensored-Q6_K.gguf'
$DraftModel = 'E:\MODELS\dflash\Qwen3.8-27B-DFlash2-Q8_0.gguf'

if (-not (Test-Path -LiteralPath $Server)) { throw "Build first: $Server" }
if (-not (Test-Path -LiteralPath $TargetModel)) { throw "Target model not found: $TargetModel" }
if (-not (Test-Path -LiteralPath $DraftModel)) { throw "Draft model not found: $DraftModel" }

& $Server `
    --model $TargetModel `
    --model-draft $DraftModel `
    --alias 'qwen3.8-uncensored-text' `
    --host '127.0.0.1' `
    --port 8011 `
    --device CUDA0 `
    --n-gpu-layers all `
    --spec-draft-device CUDA0 `
    --spec-draft-ngl all `
    --ctx-size 262144 `
    --parallel 1 `
    --threads 16 `
    --threads-batch 16 `
    --batch-size 2048 `
    --ubatch-size 1024 `
    --cache-type-k q4_0 `
    --cache-type-v q4_0 `
    --cache-type-k-draft q4_0 `
    --cache-type-v-draft q4_0 `
    --flash-attn on `
    --jinja `
    --spec-type draft-dflash `
    --spec-draft-n-max 7 `
    --temp 0.3
