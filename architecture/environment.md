# 环境决策

根 [gradle.properties](../gradle.properties) 管理版本，Gradle 分发以 [Wrapper 配置](../gradle/wrapper/gradle-wrapper.properties) 为准。下面是 Phase 0 的验证快照，升级时需同步 CI、脚本校验值、锁表与报告。

|对象|固定值|证据或作用|
|---|---|---|
|Minecraft Java|26.3 release|[官方清单](https://piston-meta.mojang.com/mc/game/version_manifest_v2.json) 与 [26.3 元数据](https://piston-meta.mojang.com/v1/packages/bf32ea63c2916b974ab4eaa7af9b7b5a333b6448/26.3.json) 指定 Java 25，开发和生产进程均加载|
|Loader|0.20.1|[Fabric Meta](https://meta.fabricmc.net/v2/versions/loader/26.3/0.20.1) 标记 stable，运行日志确认|
|Fabric API|0.170.0+26.3|[官方 POM](https://maven.fabricmc.net/net/fabricmc/fabric-api/fabric-api/0.170.0+26.3/fabric-api-0.170.0+26.3.pom) 和运行类路径一致|
|Loom|1.17.21|[插件标记](https://maven.fabricmc.net/net/fabricmc/fabric-loom/net.fabricmc.fabric-loom.gradle.plugin/1.17.21/net.fabricmc.fabric-loom.gradle.plugin-1.17.21.pom) 指向同版实现，配置输出确认|
|Gradle|9.6.0 bin|[Fabric 的 26.3 建议](https://fabricmc.net/2026/09/15/263.html) 与 [分发校验](https://gradle.org/release-checksums/)|
|JDK|Temurin 25.0.5+8 x64|[发行归档](https://github.com/adoptium/temurin25-binaries/releases/tag/jdk-25.0.5%2B8)，团队及 CI 固定补丁，项目 toolchain 和 release 约束主版本 25|
|测试|JUnit Jupiter 5.13.4|BOM 和 Platform Launcher，测试输出 XML|
|构建|Groovy DSL、UTF-8|Java 编译、资源过滤、测试 JVM 显式 UTF-8，Gradle 守护进程例外见下文|

本项目用 `net.fabricmc.fabric-loom`、`minecraft` 与 `implementation`，不添加 Yarn 或模板重映射。Loader 和 API 构建坐标精确固定，模组元数据使用最低版本约束，Minecraft 精确为 26.3。最低版本约束不代表验证了更高版本。

## Windows 参数文件

本机原生编码为 GBK。首次以 `-Dfile.encoding=UTF-8` 启动 Gradle 时，测试执行器读取包含中文的 @classpath 文件失败。只把守护进程改成 `-Dfile.encoding=COMPAT` 后，原检出即执行两项测试。随后显式指定工程文本的 UTF-8 并从新缓存复测。保持 .gitattributes 的 LF 规则以避免 LICENSE 换行改变 JAR 哈希，批处理用 CRLF。

生成 Wrapper 时先校验官方 ZIP，再在空 settings.gradle 的临时目录用该 ZIP 中的 Gradle 执行 `wrapper --gradle-version 9.6.0 --distribution-type bin --gradle-distribution-sha256-sum <官方值> --network-timeout 60000`。复制两份启动脚本和 gradle/wrapper 下两份文件，验证 JAR 后才启动。确保 git 索引中 gradlew 的模式为 100755。
