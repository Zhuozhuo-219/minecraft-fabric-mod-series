# 按失败阶段排查

先保存失败命令、退出码和第一段异常，区分下载、配置、编译、测试进程和游戏启动。用 `--stacktrace` 或 `--info` 重试，分享前移除本地路径、账号、令牌、代理和服务器地址。

|现象|检查及处理|
|---|---|
|Wrapper 下载失败|核对四个文件与[官方校验值](https://gradle.org/release-checksums/)。检查 services.gradle.org 及其 GitHub 下载重定向、磁盘空间和 TLS。校验失败不要运行文件。|
|找不到插件或依赖|核对 settings.gradle 的 pluginManagement、Loom 标记坐标和根版本。区分 HTTP 404、证书错误、连接超时和鉴权失败。仓库按序探测时单条 404 可能随后由另一仓库命中，查最终 FAILED。|
|下载慢或卡在资源阶段|检查 maven.fabricmc.net、plugins.gradle.org、repo.maven.apache.org、piston-meta.mojang.com、piston-data.mojang.com、libraries.minecraft.net、resources.download.minecraft.net。可选联测另需 api.modrinth.com 和 cdn.modrinth.com。检查当前网络或单位代理，禁止禁用 TLS 校验。|
|JVM 不一致|对比 Get-Command java,javac -All、JAVA_HOME、Wrapper 输出、checkJvm、IDE 和用户级 gradle.properties。确认指向 JDK 根目录。只在专属缓存下执行 `.\gradlew.bat --stop`，再用测试任务的 --info 看编译工具链。|
|Windows 找不到 GradleWorkerMain|本机 UTF-8 参数文件和 GBK 启动器不匹配。保留仓库 COMPAT 设置，检查个人覆盖项。源码、资源、测试 JVM 继续用 UTF-8。如果系统代码页无法表示路径字符，换可表示的短路径复核。|
|缓存或锁异常|确认无其他构建占用该缓存。先换一个全新 GRADLE_USER_HOME 验证，再按需用 --refresh-dependencies。已联网成功后用 `.\gradlew.bat clean build --offline` 检查缓存。不要清空旧工程缓存。|
|模组冲突|用 `.\gradlew.bat :modules:core:dependencyInsight --dependency fabric-loader --configuration runtimeClasspath` 查看选中版本。检查实例 latest.log、锁表及嵌套依赖。先退回 Clean 复现，每次更换一个变量。|
|游戏登录或 EULA|开发或 Loom 生产运行可能出现 401、Realms 或 SignedJWT 报错。联机请使用有授权的正式启动器。专服停在 EULA 提示时等待本人决定，不能将退出 0 计作启动完成。|

## 会话代理示例

代理地址和端口由本地网络管理员提供。仅在确实需要时设置，关闭终端即失效。勿在仓库或日志中存放密码。

```powershell
$proxy = [uri](Read-Host '输入包含协议和端口的代理地址')
$env:GRADLE_OPTS = "-Dhttps.proxyHost=$($proxy.Host) -Dhttps.proxyPort=$($proxy.Port) -Dhttp.proxyHost=$($proxy.Host) -Dhttp.proxyPort=$($proxy.Port)"
.\gradlew.bat projects --info
```

该变量用于 Gradle。PowerShell 下载按系统网络环境配置，必要时单独对 Invoke-WebRequest 指定 -Proxy。
