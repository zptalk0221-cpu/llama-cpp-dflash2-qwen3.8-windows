# Qwen3.8 DFlash2 on Windows (CUDA)

在 RTX 4090 48 GB 上使用 llama.cpp 的 DFlash2 投机解码运行 **Qwen3.8-27B-Uncensored** 的 Windows 构建与启动说明。

**Release 里有成品**：[v0.1.0-dflash2](https://github.com/zptalk0221-cpu/llama-cpp-dflash2-qwen3.8-windows/releases/tag/v0.1.0-dflash2) 提供预编译的 llama.cpp（PR #27342，DFlash2 投机解码）Windows x64 / CUDA 13.3 压缩包。zip 已包含 CUDA 运行时 DLL（cudart64_13、cublas64_13、cublasLt64_13），解压即用，无需安装 CUDA Toolkit，也无需 Visual Studio 编译环境。模型文件不包含在内，请按自己的显卡和显存自行下载（release 说明里有下载列表和显存参考）。

本仓库本身只包含配置和构建脚本，供自行编译使用。模型文件、CUDA 运行时 DLL 以及 llama.cpp 源码树均有意排除在外。

## 组件与来源

- 目标模型：[JonathanColetti/Qwen3.8-27B-Uncensored-GGUF](https://huggingface.co/JonathanColetti/Qwen3.8-27B-Uncensored-GGUF)，实测使用 `Qwen3.8-27B-Uncensored-Q6_K.gguf`。
- DFlash2 草稿模型：[incoai/Qwen3.8-27B-DFlash2-GGUF](https://huggingface.co/incoai/Qwen3.8-27B-DFlash2-GGUF)，实测使用 `Qwen3.8-27B-DFlash2-Q8_0.gguf`。
- DFlash2 实现：来自 [z-lab/DFlash](https://github.com/z-lab/DFlash) 的 [llama.cpp PR #27342](https://github.com/ggml-org/llama.cpp/pull/27342)。
- 运行时：使用 CUDA 13.3 和 MSVC 19.44 从 PR #27342 源码编译的 llama.cpp。

目标模型与草稿模型是分开的：Q6 GGUF 负责生成最终输出，DFlash2 GGUF 负责提出 token 块（draft），再由目标模型校验。

## 构建

构建前请先安装：

- Visual Studio 2022 Build Tools（含“使用 C++ 的桌面开发”工作负载）
- CUDA Toolkit 13.3
- CMake、Ninja 和 Git

在本仓库目录下运行 PowerShell：

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\build-dflash2.ps1
```

脚本会构建到 `build\bin` 目录，不会覆盖已有的 llama.cpp 安装。CUDA 运行时 DLL 不随仓库分发；运行二进制的机器上需自行安装 CUDA Toolkit。

## 运行

先修改 `start-dflash2.ps1` 顶部的两个模型路径，然后运行：

```powershell
.\start-dflash2.ps1
```

等价的实测命令：

```text
llama-server.exe --model Qwen3.8-27B-Uncensored-Q6_K.gguf --model-draft Qwen3.8-27B-DFlash2-Q8_0.gguf --alias qwen3.8-uncensored-text --host 127.0.0.1 --port 8011 --device CUDA0 --n-gpu-layers all --spec-draft-device CUDA0 --spec-draft-ngl all --ctx-size 262144 --parallel 1 --threads 16 --threads-batch 16 --batch-size 2048 --ubatch-size 1024 --cache-type-k q4_0 --cache-type-v q4_0 --cache-type-k-draft q4_0 --cache-type-v-draft q4_0 --flash-attn on --jinja --spec-type draft-dflash --spec-draft-n-max 7 --temp 0.3
```

DFlash2 命令中未包含多模态 `--mmproj` 配置。这里的 DFlash2 面向纯文本路径；请让已有的多模态服务单独运行。

## RTX 4090 48 GB 实测

实测模型组合：

- 目标模型：`Qwen3.8-27B-Uncensored-Q6_K.gguf`
- 草稿模型：`Qwen3.8-27B-DFlash2-Q8_0.gguf`
- 上下文上限：262,144 tokens
- DFlash2 参数：`--spec-draft-n-max 7`
- GPU：RTX 4090 48 GB，全部层放在 CUDA 上

相同实际配置下的用户实测生成速度：

| 配置 | 空上下文 | 长上下文 |
|---|---:|---:|
| Q6 + DFlash2 | ~70 tok/s | ~50 tok/s |
| Q6 + MTP-2 | ~60 tok/s | ~35 tok/s |

具体速度会随提示词长度、采样参数、接受率、GPU 功耗限制、驱动版本以及客户端的测量方式而变化。DFlash2 属于投机解码：输出仍由目标模型校验，但接受长度会随任务负载变化。

## 许可与署名

本仓库中的脚本和文档采用 MIT 许可发布。llama.cpp 仍遵循其上游许可；模型文件仍遵循各自模型卡中的许可。商业再分发前请先核对相应许可。

---

# Qwen3.8 DFlash2 on Windows (CUDA) — English

Windows build and launch notes for running **Qwen3.8-27B-Uncensored** with
llama.cpp DFlash2 speculative decoding on an RTX 4090 48 GB.

**Prebuilt release**: [v0.1.0-dflash2](https://github.com/zptalk0221-cpu/llama-cpp-dflash2-qwen3.8-windows/releases/tag/v0.1.0-dflash2) provides a prebuilt llama.cpp (PR #27342, DFlash2 speculative decoding) for Windows x64 / CUDA 13.3. The zip bundles the CUDA runtime DLLs (cudart64_13, cublas64_13, cublasLt64_13), so it is extract-and-run: no CUDA Toolkit and no Visual Studio build environment required. Model files are not included — download them per your GPU and VRAM (the release notes have the download list and a VRAM reference).

This repository itself contains configuration and build scripts only, for
building from source. Model files, CUDA runtime DLLs, and the llama.cpp source
tree are intentionally excluded.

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
