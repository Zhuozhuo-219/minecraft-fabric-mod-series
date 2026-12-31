# 从空白 Windows 电脑开始

准备 Windows x64、联网环境、可写用户目录和足够的游戏资源空间。编译无需单独安装 Minecraft、全局 Gradle 或 IDE。正式游戏验收还需拥有 Java 版的账号和可用启动器。

## 安装工具

- 从 [Git for Windows](https://git-scm.com/download/win) 安装 Git，从 [PowerShell 发布页](https://github.com/PowerShell/PowerShell/releases) 获取 PowerShell 7 x64。也可将 ZIP 校验后解压到用户目录，直接运行其中的 pwsh.exe。下文默认在 PowerShell 7 执行，Windows PowerShell 5.1 也已在本机验证。
- 从 [Adoptium 25.0.5+8 发布页](https://github.com/adoptium/temurin25-binaries/releases/tag/jdk-25.0.5%2B8) 选择 Windows x64、HotSpot、JDK、ZIP。下列命令只写入用户目录，请先确认目标目录为空。校验值仅适用于这个 ZIP。

```powershell
$tools = Join-Path $HOME 'Tools'
$zip = Join-Path $tools 'OpenJDK25U-jdk_x64_windows_hotspot_25.0.5_8.zip'
$target = Join-Path $tools 'jdk-25.0.5+8'
if ((Test-Path -LiteralPath $zip) -or (Test-Path -LiteralPath $target)) { throw '请检查已有下载或解压目录' }
[void][IO.Directory]::CreateDirectory($tools)
$url = 'https://github.com/adoptium/temurin25-binaries/releases/download/jdk-25.0.5%2B8/OpenJDK25U-jdk_x64_windows_hotspot_25.0.5_8.zip'
Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $zip
if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne '636bdc13dc649ddc7d5921c5c7d23cca6e44fd19d662b45cc9c02135a6c96c42') { throw 'JDK 校验失败，停止解压' }
Expand-Archive -LiteralPath $zip -DestinationPath $tools
& "$target\bin\javac.exe" --version
```

## 检出与首次验证

```powershell
git --version
$repo = Join-Path $HOME 'source\工业模组 开发'
git clone https://github.com/Zhuozhuo-219/minecraft-fabric-mod-series.git "$repo"
Set-Location -LiteralPath $repo
git log -1 --oneline
```

先确认远端包含所需提交。若提交只在原电脑本地，原电脑在 main 分支执行 `git bundle create "$HOME\phase0.bundle" HEAD main`。将文件放入新电脑用户目录后，用 `git clone --branch main "$HOME\phase0.bundle" "$repo"` 替代上面的克隆命令。显式指定 main 可避免部分 Git 默认寻找 master 而留下空工作区。检出无需复制用户缓存、游戏或参考文件，首次构建仍需联网。

接着按 [Windows 终端与 IDE](windows.md) 设置环境。首次校验会下载 Gradle、Loom、游戏和 Maven 依赖，运行客户端时另行下载资源。等待命令结束，核对退出码和非零测试数。
