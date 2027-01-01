# Fabric 工业模组系列

Phase 0 验证多项目构建、两端加载、测试和独立安装。当前只有 [Industrial Core](modules/core/README.md)，没有工业玩法。每个后续模组各自出包，依赖方向见[模块架构](architecture/modules.md)。

## 从这里开始

1. 新电脑先按[安装指南](docs/development/installation.md)准备 Git、PowerShell 和 JDK。已有 JDK 的电脑按 [Windows 说明](docs/development/windows.md)设置当前终端的 Java 和专属缓存。
2. 在根目录执行以下命令。首次运行需要联网。

```powershell
.\tools\doctor.ps1
.\tools\verify.ps1
.\gradlew.bat :modules:core:runClient
```

3. 安装包是 `modules/core/build/libs/industrial_core-0.1.0-dev.jar`。在独立测试实例使用 Minecraft 26.3、Loader 0.20.1 和 Fabric API 0.170.0+26.3。不要安装 sources 包。

## 客户端与服务端启动速查

在仓库根目录打开 PowerShell，按 [Windows 说明](docs/development/windows.md)设置 JDK 25 和隔离缓存。**要打开游戏窗口，请启动客户端。** 单人测试或向局域网开放单人世界时，无需另开专服。

### 客户端

| 用途 | 启动命令 |
| --- | --- |
| 开发客户端，测试当前源码 | `.\gradlew.bat :modules:core:runClient` |
| 独立成品客户端，测试 Clean 实例中的 JAR | `.\gradlew.bat :modules:core:runPackagedClient -Pprofile=Clean` |

首次使用 Clean 实例时，先完成上面的构建，再执行 `.\tools\prepare-profile.ps1 -ProfileName Clean`。实例中的 Core JAR 必须与当前构建产物一致。依赖和游戏资源已缓存时，可在 Gradle 命令末尾加 `--offline`。

### 独立服务端（无游戏窗口）

启动前确认对应端口空闲。两套专服都以无界面模式运行，日志显示在当前终端。

**开发专服**（`127.0.0.1:25583`，运行目录 `modules/core/run/server`）

```powershell
.\gradlew.bat :modules:core:runServer
```

**成品专服**（`127.0.0.1:25584`，首次使用先按[测试指南](docs/testing.md#独立成品专服)安装 Server 实例）

```powershell
$server = Join-Path $env:LOCALAPPDATA 'IndustrialDev\phase0-263\instances\Fabric-26.3-Server'
Push-Location -LiteralPath $server -ErrorAction Stop
try {
    java -Xmx2G -jar .\fabric-server-launch.jar nogui
} finally {
    Pop-Location
}
```

### 本机连接与停服

1. 若首次启动生成 `eula.txt` 后退出，请本人阅读 [Minecraft EULA](https://aka.ms/MinecraftEULA)。同意后，在对应专服运行目录的 `eula.txt` 中手动将 `eula=false` 改为 `eula=true`，保存并重启该专服。两套专服分别确认。
2. 等待服务端输出 `Done`，保持终端打开。另开客户端，在「多人游戏 → 直接连接」中输入上方对应地址。两套专服都只允许本机连接，并开启正版验证。Gradle 客户端的测试身份可能无法通过验证，联机验收请使用已登录正版账号的客户端。
3. 在服务端终端输入 `stop` 并回车，等待世界保存和进程退出。

## 工程导航

- [模组设计手册](design/README.md) · [功能路线图](design/roadmap.md) · [创意库](design/concepts/README.md)
- [版本与选择依据](architecture/environment.md) · [故障排查](docs/development/troubleshooting.md)
- [测试、专服与兼容性操作](docs/testing.md) · [ENV-001 验收条件](specs/core/ENV-001.md)
- [本次验证报告与兼容矩阵](verification/phase-0.md) · [锁定文件](verification/profiles/mods.lock.json)
- [协作流程](CONTRIBUTING.md) · [Codex 工作约定](AGENTS.md) · [MIT 许可](LICENSE)
