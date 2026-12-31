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

## 工程导航

- [版本与选择依据](architecture/environment.md) · [故障排查](docs/development/troubleshooting.md)
- [测试、专服与兼容性操作](docs/testing.md) · [ENV-001 验收条件](specs/core/ENV-001.md)
- [本次验证报告与兼容矩阵](verification/phase-0.md) · [锁定文件](verification/profiles/mods.lock.json)
- [协作流程](CONTRIBUTING.md) · [Codex 工作约定](AGENTS.md) · [MIT 许可](LICENSE)
