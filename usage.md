# 使用说明

本工具用于**批量给视频生成字幕（.srt 文件）**。把视频放在一个文件夹里，运行一条命令，
即可在每个视频旁边生成同名的 `.srt` 字幕文件。

双平台实现，用法一致（只有安装方式不同）：

| 平台 | 后端 | 一键安装 | 批量脚本 |
|---|---|---|---|
| macOS（Apple Silicon） | mlx-whisper | `./install-mac.sh` | `batchWhisper.sh` |
| Windows（NVIDIA CUDA / CPU） | faster-whisper | `.\install-windows.ps1` | `batchWhisper.ps1` |

---

## 一、macOS（Apple Silicon）

### 1. 准备条件

| 项目 | 要求 |
|---|---|
| 电脑 | Apple M 系列芯片 |
| 系统 | macOS 13 及以上 |
| Python | 3.9+（`python3 --version` 能输出版本即可） |
| ffmpeg | 必需，用于解码 mp4/mkv |
| Homebrew | 用于安装 ffmpeg |

检查与补装（终端执行）：

```bash
python3 --version        # 能输出版本号即可
brew install ffmpeg      # 没有 ffmpeg 时执行
```

### 2. 安装（只需一次）

```bash
cd 本工具文件夹
./install-mac.sh
```

脚本自动完成：创建 venv → 清华源安装依赖 → 检查 ffmpeg → 验证安装。
结尾看到 `mlx_whisper OK` 即成功。

### 3. 生成字幕

```bash
# 处理当前目录下所有视频，日语
./batchWhisper.sh . ja

# 处理指定文件夹，粤语
./batchWhisper.sh ~/Movies yue
```

参数说明（位置参数，顺序固定）：

```bash
./batchWhisper.sh [视频文件夹] [语言]
```

| 参数 | 默认值 | 说明 |
|---|---|---|
| 视频文件夹 | 当前目录 `.` | 支持 `.mp4` `.mkv` `.wav`，含子文件夹 |
| 语言 | `de` | 见下方语言代码表 |

> macOS 版模型固定使用 `mlx-community/whisper-large-v3-mlx`，写在 `batchWhisper.sh` 内；
> 如需换模型（如 turbo），编辑脚本中 `--model` 一行即可。

macOS 只有 Apple GPU 一种推理方式，无需指定设备。

---

## 二、Windows

### 1. 准备条件

| 项目 | 要求 |
|---|---|
| 操作系统 | Windows 10 / 11（64 位） |
| Python | 3.11 / 3.12 / 3.15 任一版本 |
| ffmpeg | 任意近期版本 |
| 显卡 | 可选。有 NVIDIA 显卡更快，没有也能用 |
| 磁盘空间 | 至少 10 GB 空闲 |

检查是否已装好（在 PowerShell 中执行）：

```powershell
python --version
ffmpeg -version
```

两条命令都能输出版本号即可。若提示“无法识别”：

- **没装 Python**：到 <https://www.python.org/downloads/> 下载安装，安装第一屏**务必勾选 “Add python.exe to PATH”**，装完重新打开 PowerShell。
- **没装 ffmpeg**：执行下面这条，装完重新打开 PowerShell。

```powershell
winget install --id Gyan.FFmpeg --exact --accept-package-agreements --accept-source-agreements
```

### 2. 安装（只需一次）

1. 打开本工具文件夹（能看到 `install-windows.ps1` 的那一层）
2. 点击文件夹窗口顶部的地址栏，输入 `powershell` 后按回车
3. 执行安装命令：

```powershell
.\install-windows.ps1
```

> 无 NVIDIA 显卡的电脑请改用：`.\install-windows.ps1 -CpuOnly`

安装过程会下载约 1.5 GB 依赖，需要几分钟，屏幕滚动大量文字属正常现象。
结尾看到类似下面的输出即为成功：

```
av 17.0.0
CUDA devices 1
```

- `CUDA devices 1`（或更大）→ 将使用显卡加速
- `CUDA devices 0` → 将使用 CPU（无显卡电脑的正常结果）

### 3. 生成字幕

```powershell
# 处理 D:\Movies 下所有视频，日语
.\batchWhisper.ps1 "D:\Movies" ja

# 不确定语言，交给程序自动识别
.\batchWhisper.ps1 "D:\Movies" auto

# 英语视频，用速度更快的模型
.\batchWhisper.ps1 "D:\Movies" en large-v3-turbo

# 无显卡电脑，建议指定 CPU 和 small 模型
.\batchWhisper.ps1 "D:\Movies" en small cpu
```

参数说明（位置参数，顺序固定）：

```powershell
.\batchWhisper.ps1 [视频文件夹] [语言] [模型] [设备]
```

| 参数 | 默认值 | 说明 |
|---|---|---|
| 视频文件夹 | 当前目录 | 支持 `.mp4` `.mkv` `.wav` `.wmv`，含子文件夹 |
| 语言 | `de` | 见下方语言代码表；不知道语言时用 `auto` |
| 模型 | `large-v3` | 日常推荐 `large-v3-turbo`（快 2~3 倍，精度略低） |
| 设备 | `auto` | 默认自动：有 NVIDIA 卡走 CUDA，无卡降级 CPU；也可 `cuda` / `cpu` 强制指定 |

运行时会显示实际使用的设备（`cuda` = 显卡 / `cpu` = CPU）。想中途停止按 `Ctrl + C`。

---

## 三、通用说明

### 语言代码

| 代码 | 语言 |
|---|---|
| `de` | 德语 |
| `es` | 西班牙语 |
| `en` | 英语 |
| `yue` | 粤语 |
| `ja` | 日语 |
| `auto` | 自动识别（**仅 Windows 版支持**；macOS 版需手动指定语言） |

> `auto` 会先听开头最多 30 秒来判断语言，再整段转写，判断结果会打印在屏幕上。
> 如果开头是纯音乐、静音或多人混杂语言，可能判断失误，这时手动指定语言更稳妥。
> 另外 `auto` 不会使用各语言的专用提示词，标点与语气词的效果会略弱于手动指定。

### 输出结果

字幕生成在**视频所在文件夹**，与视频同名：

```
/movie01.mkv
/movie01.srt   ← 生成的字幕
```

> 注意：同名 `.srt` 会被覆盖。如果您手工修改过字幕，重跑前请先备份。

### 模型下载

首次使用某个模型时会先自动下载模型（几百 MB ~ 3 GB，只下载一次），之后不再联网。
两个平台的脚本都已默认走国内镜像 `hf-mirror.com`；如需自定义，运行前设置环境变量 `HF_ENDPOINT`。

---

## 四、常见问题

### macOS

**1. 提示 `command not found: ffmpeg`**

```bash
brew install ffmpeg
```

**2. 下载模型报 `SSLError` / 连不上 huggingface.co**

脚本已默认使用国内镜像，通常无需处理。若仍失败：先关闭代理软件重试，
或手动指定镜像后运行：

```bash
HF_ENDPOINT=https://hf-mirror.com ./batchWhisper.sh . ja
```

**3. 安装或运行报错，想彻底重来**

```bash
rm -rf venv
./install-mac.sh
```

只删除本工具的运行环境，不影响系统里的 Python 和其他软件。

### Windows

**1. 提示“在此系统上禁止运行脚本”**

这是 PowerShell 的安全策略限制，执行下面这条放开（只需一次），然后重试：

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

**2. 报错 `SSLError` / `UNEXPECTED_EOF_WHILE_READING`（下载模型时连不上 huggingface.co）**

脚本已默认改用国内镜像 `hf-mirror.com`，并让相关域名绕过系统代理，通常无需手动处理。
如果仍然出现该报错：

- 先关闭系统里的代理软件（VPN / 加速器 / Clash 等）再运行
- 或手动指定镜像后重试：

```powershell
$env:HF_ENDPOINT = "https://hf-mirror.com"
.\batchWhisper.ps1 "D:\Movies" ja
```

**3. 模型已下载过，运行时仍卡在联网检查**

强制使用本地缓存（不会联网）：

```powershell
$env:HF_HUB_OFFLINE = "1"
.\batchWhisper.ps1 "D:\Movies" ja
```

**4. 提示显存不足（Out of Memory）**

- 换小一点的模型：`.\batchWhisper.ps1 "D:\Movies" ja large-v3-turbo`
- 关闭占用显存的程序（如浏览器、游戏）
- 仍不行则强制用 CPU：`.\batchWhisper.ps1 "D:\Movies" ja large-v3-turbo cpu`

**5. CPU 电脑跑得太慢**

`large-v3` 在 CPU 上非常慢，建议改用 `small` 模型：

```powershell
.\batchWhisper.ps1 "D:\Movies" en small cpu
```

**6. 安装或运行报错，想彻底重来**

```powershell
Remove-Item -Recurse -Force venv
.\install-windows.ps1
```

> 模型缓存位置：Windows 为 `C:\Users\<用户名>\.cache\huggingface`，macOS 为 `~/.cache/huggingface`。

---

## 五、卸载

删除本工具文件夹即可。如需同时清理下载的模型缓存（约数 GB）：

```powershell
# Windows
Remove-Item -Recurse -Force "$env:USERPROFILE\.cache\huggingface"
```

```bash
# macOS（连同 venv 一起删除）
rm -rf venv ~/.cache/huggingface
```
