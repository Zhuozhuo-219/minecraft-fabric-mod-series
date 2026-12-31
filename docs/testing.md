# 构建与运行验收

先执行 [Windows 会话设置](development/windows.md)。所有命令从根目录执行。报告模板可参考[本机实测](../verification/phase-0.md)。自动脚本不会启动游戏、接受 EULA 或公开服务。

## 自动检查

```powershell
.\tools\verify.ps1
if ($LASTEXITCODE) { throw '检查失败' }
.\gradlew.bat :modules:core:dependencies --configuration runtimeClasspath
jar tf .\modules\core\build\libs\industrial_core-0.1.0-dev.jar
Get-FileHash .\modules\core\build\libs\industrial_core-0.1.0-dev.jar
```

verify 调用 doctor 校验环境、Wrapper、Gradle 进程，再列项目与任务、clean build、强制重跑 Core 测试，读取 `modules/core/build/test-results/test/TEST-*.xml`，检查实际执行数和 JAR 元数据及入口类。HTML 见 `modules/core/build/reports/tests/test/index.html`。资源任务无输入不影响测试，test 任务自身必须执行。失败时用单独进程运行脚本并检查退出码。

## 开发环境

```powershell
.\gradlew.bat :modules:core:runClient
# 保存并退出后确认端口空闲
Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue | Where-Object LocalPort -in 25583,25584
.\gradlew.bat :modules:core:runServer
```

客户端使用 `modules/core/run/client`。只创建一次性世界，保存、重进再退出。在 logs/latest.log 搜索两条 [Core 标记](../modules/core/README.md)。若端口有占用，先不要启动，禁止停止不明进程。

专服使用 `modules/core/run/server`，启动参数指定 industrial-dev 和 25583。配置强制 `server-ip=127.0.0.1`、`online-mode=true`。首次可能在生成 eula.txt 后退出。由用户本人阅读 [Minecraft EULA](https://aka.ms/MinecraftEULA)，本人同意并自行在对应实例确认后再启动。不要在脚本里自动修改协议文件。

等待 Done，核对日志只有公共入口，用 `Get-NetTCPConnection -LocalPort 25583 -State Listen` 核实监听地址。在原控制台输入 `stop`，检查世界保存和退出码，重启复核。不要将只打印初始化标记计为完整启动。

## 独立成品客户端

实例根目录是 `%LOCALAPPDATA%\IndustrialDev\phase0-263\instances`。脚本按[分组](../verification/profiles/groups.json)和[锁表](../verification/profiles/mods.lock.json)下载并核对 SHA-512，复制根项目生成的 Core 二进制。不会替换不同内容的同名文件。如果已有旧 JAR，先核对并将旧测试目录移至安全备份位置。禁止指向日常游戏目录。

```powershell
.\tools\prepare-profile.ps1 -ProfileName Clean
.\gradlew.bat :modules:core:runPackagedClient -Pprofile=Clean
```

该任务使用 Loom ClientProductionRunTask，禁用默认附加模组集合，比较磁盘安装包与本次构建的字节，加载实例 mods。先检查 Clean 只有两个 JAR，再进世界、保存、正常退出。独立账号验收另用有授权的启动器，新建完全隔离的原版 26.3 配置并启动一次，再从 [Fabric Installer](https://fabricmc.net/use/installer/) 安装该版本和 Loader 0.20.1。新建启动配置，游戏目录指向 Fabric-26.3-Clean，Java 可执行文件选同一 JDK 的 bin/javaw.exe。确认日志和世界加载，禁止改动旧启动项。

纯净组成功后，按 Performance、Technical、Full 顺序将下方变量分别替换后执行，每完成一组再继续。可复制本次新建且已退出的测试世界到各自空 saves 下。不得共用读写目录。

```powershell
$name = 'Performance'
.\tools\prepare-profile.ps1 -ProfileName $name
.\gradlew.bat :modules:core:runPackagedClient "-Pprofile=$name"
```

- Performance 检查 Sodium、Lithium 和 Iris，按 I 选择 shaderpacks 中的 Complementary，K 开关。做性能比较时再分单模组，以同世界、后端、视距、帧率上限和预热时长记录帧时间分位数与 MSPT。
- Technical 依次检查 Carpet 规则、MaLiLib 组件配置与快捷键、投影和 MiniHUD。保留原始规则作对照。
- Full 在资源包菜单启用 Faithful，F3+T 重载。按 I 启用光影。首次退出后将世界地图快捷键设为 J，MiniHUD 的 hudAlignment 设为 bottom_right，保留 M 给投影。检查地图、Jade、中文聊天、物品搜索和告示牌。隔离脚本不会改动个人热键设置。

## 独立成品专服

从[官方 Maven](https://maven.fabricmc.net/net/fabricmc/fabric-installer/2.0.1/) 取得 fabric-installer-2.0.1.jar 并放在用户 Tools 下。确认目标是新建空实例，安装器只需首次运行。若已有服务端，请先核对版本并跳过安装。

```powershell
.\tools\prepare-profile.ps1 -ProfileName Server
$server = Join-Path $env:LOCALAPPDATA 'IndustrialDev\phase0-263\instances\Fabric-26.3-Server'
$installer = Join-Path $HOME 'Tools\fabric-installer-2.0.1.jar'
if ((Get-FileHash -LiteralPath $installer).Hash -ne '156f5daf48d3a50157c79259cb5221ccb775a19ce7ccfb2ebc4c4284e2715f71') { throw '安装器校验失败' }
Push-Location -LiteralPath $server
try {
    if (!(Test-Path .\fabric-server-launch.jar)) {
        java -jar "$installer" server -mcversion 26.3 -loader 0.20.1 -downloadMinecraft -dir .
        if ($LASTEXITCODE) { throw '安装失败' }
    }
    java -Xmx2G -jar .\fabric-server-launch.jar nogui
} finally { Pop-Location }
```

启动前核对 server.properties 中地址为 127.0.0.1，端口 25584，世界 industrial-release，online-mode=true。只装 API 与 Core。协议、监听和 stop 流程同上，使用本实例各自的 eula.txt。正式账号客户端连接 `127.0.0.1:25584`，退出重连，确认保存与重启。专服联测只选明确支持服务端的组件，不能把 Full 的 mods 整目录复制过去。

## 干净复现

在已提交的本地仓库执行以下命令。另一台实体电脑先完成安装，再从相同提交克隆。比较 `git rev-parse HEAD`、测试 XML 与 JAR 哈希，区分同机模拟和跨机器结论。

```powershell
$tempRoot = Join-Path $env:TEMP ([guid]::NewGuid().ToString())
$env:GRADLE_USER_HOME = Join-Path $tempRoot '全新 缓存'
$dest = Join-Path $tempRoot '干净 检出'
git clone --no-local . "$dest"
Set-Location -LiteralPath $dest
git status -sb
.\tools\verify.ps1
.\gradlew.bat clean build --offline
```

CI 见 [.github/workflows/verify.yml](../.github/workflows/verify.yml)。工作流使用 Windows、Wrapper 校验、Temurin 和独立缓存执行 verify，图形界面、账号和 EULA 仍需单独验收。
