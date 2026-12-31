# Windows 开发会话

## 每次打开新终端

进入克隆根目录，确认以下 JDK 路径包含 bin。若采用本次验证机上的便携工具，可把第一行改成 `$env:JAVA_HOME = Join-Path $env:LOCALAPPDATA 'IndustrialDev\phase0-263\jdk-25.0.5+8'`。不要求特定盘符。

```powershell
$env:JAVA_HOME = Join-Path $HOME 'Tools\jdk-25.0.5+8'
if (!(Test-Path -LiteralPath "$env:JAVA_HOME\bin\javac.exe")) { throw '请先检查 JDK 路径' }
$env:Path = "$env:JAVA_HOME\bin;$env:Path"
$env:GRADLE_USER_HOME = Join-Path $env:LOCALAPPDATA 'IndustrialDev\phase0-263\gradle'
Get-Command git,java,javac -All
java --version
javac --version
.\tools\doctor.ps1
.\tools\verify.ps1
```

关闭窗口即结束临时变量。若策略限制脚本，先检查来源、内容和组织策略，允许时使用 `pwsh -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\verify.ps1`。不要更改机器级策略。doctor 会使用已有 GRADLE_USER_HOME，因此有历史缓存的电脑也要执行上面的隔离设置。

## IDE

- IntelliJ IDEA 打开含 settings.gradle 的根目录。Project Structure 中将 Project SDK 指向上述 JDK。Settings → Build Tools → Gradle 选择 Wrapper，把 Gradle JVM 指到同一 JDK，Gradle user home 指到上述隔离目录。源码编码设置 UTF-8，再刷新 Gradle。
- VS Code 从已设置变量的终端打开根目录。安装 Java 与 Gradle 扩展，在个人设置中为 Java 运行时与 Gradle 导入选择相同的 JDK，使用 Wrapper。检查集成终端的 `.\gradlew.bat --version` 与外部终端一致。
- 需要 Gradle 命令时始终在根目录执行。`.\gradlew.bat :modules:core:tasks --all` 查看实际任务。`.\gradlew.bat clean build --stacktrace` 生成二进制和源码包，`.\gradlew.bat :modules:core:test --rerun-tasks` 单独重跑断言。

开发客户端、专服与成品实例见[运行和测试](../testing.md)。
