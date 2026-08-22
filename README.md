# Qwen3.8 DFlash2 on Windows (CUDA)

Windows build and launch notes for running **Qwen3.8-27B-Uncensored** with
llama.cpp DFlash2 speculative decoding on an RTX 4090 48 GB.

This repository contains configuration and build scripts only. Model files,
CUDA runtime DLLs, and the llama.cpp source tree are intentionally excluded.

## Components and sources

- Target model: [JonathanColetti/Qwen3.8-27B-Uncensored-GGUF](https://huggingface.co/JonathanColetti/Qwen3.8-27B-Uncensored-GGUF), tested with `Qwen3.8-27B-Uncensored-Q6_K.gguf`.
- DFlash2 draft model: [incoai/Qwen3.8-27B-DFlash2-GGUF](https://huggingface.co/incoai/Qwen3.8-27B-DFlash2-GGUF), tested with `Qwen3.8-27B-DFlash2-Q8_0.gguf`.
- DFlash2 implementation: [llama.cpp PR #27342](https://github.com/ggml-org/llama.cpp/pull/27342) from [z-lab/DFlash](https://github.com/z-lab/DFlash).
- Runtime: llama.cpp built from the PR #27342 source with CUDA 13.3 and MSVC 19.44.

The target and draft models are separate: the Q6 GGUF generates the final
output, while the DFlash2 GGUF proposes blocks that the target verifies.

## Build

Install before building:

- Visual Studio 2022 Build Tools with **Desktop development with C++**
- CUDA Toolkit 13.3
- CMake, Ninja, and Git

Run PowerShell from this repository:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\build-dflash2.ps1
```

The script builds into `build\bin` and does not replace an existing llama.cpp
installation. CUDA runtime DLLs are not redistributed; install the CUDA
Toolkit on the machine running the binary.

## Run

Edit the two model paths at the top of `start-dflash2.ps1`, then run:

```powershell
.\start-dflash2.ps1
```

Equivalent tested command:

```text
llama-server.exe --model Qwen3.8-27B-Uncensored-Q6_K.gguf --model-draft Qwen3.8-27B-DFlash2-Q8_0.gguf --alias qwen3.8-uncensored-text --host 127.0.0.1 --port 8011 --device CUDA0 --n-gpu-layers all --spec-draft-device CUDA0 --spec-draft-ngl all --ctx-size 262144 --parallel 1 --threads 16 --threads-batch 16 --batch-size 2048 --ubatch-size 1024 --cache-type-k q4_0 --cache-type-v q4_0 --cache-type-k-draft q4_0 --cache-type-v-draft q4_0 --flash-attn on --jinja --spec-type draft-dflash --spec-draft-n-max 7 --temp 0.3
```

The multimodal `--mmproj` setup is not included in the DFlash2 command. DFlash2
is intended for the text path here; keep the existing multimodal server
separate.

## RTX 4090 48 GB test

Tested model pair:

- Target: `Qwen3.8-27B-Uncensored-Q6_K.gguf`
- Draft: `Qwen3.8-27B-DFlash2-Q8_0.gguf`
- Context limit: 262,144 tokens
- DFlash2: `--spec-draft-n-max 7`
- GPU: RTX 4090 48 GB, all layers on CUDA

User-reported generation speed under the same practical setup:

| Configuration | Empty context | Long context |
|---|---:|---:|
| Q6 + DFlash2 | ~70 tok/s | ~50 tok/s |
| Q6 + MTP-2 | ~60 tok/s | ~35 tok/s |

The exact speed varies with prompt length, sampling, acceptance rate, GPU
power limit, driver, and client measurement method. DFlash2 is speculative
decoding: output remains target-model verified, but acceptance length can
change by workload.

## License and attribution

The scripts and documentation in this repository are released under the MIT
license. llama.cpp remains under its upstream license; model files remain under
their respective model-card licenses. Check those licenses before commercial
redistribution.
