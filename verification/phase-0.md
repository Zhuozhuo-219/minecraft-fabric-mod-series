# Phase 0 环境验证报告

2026-12-31，Windows 11 x64，同一台电脑。代码基线 `baf9463`，起点 `1fcdd61`。后续文档提交不改变构建输入。**构建、非零测试、开发客户端和四套成品客户端进世界通过。两套专服停在 EULA。** 不能据此宣布完整联机、全部可选功能或跨实体机验收通过。

PASS 表示已执行且满足该行的条件，FAIL 表示实测失败，BLOCKED 表示运行条件不具备，NOT TESTED 表示未测。不同层次分开判定。

## 环境与变更

|项目|候选|实测|判定|
|---|---|---|---|
|Minecraft Java|26.3|release，游戏元数据 Java 25，两端均加载 26.3|PASS|
|Loader|0.20.1|Fabric Meta stable，运行类路径及日志 0.20.1|PASS|
|Fabric API|0.170.0+26.3|POM、运行类路径、客户端及专服一致|PASS|
|Loom|1.17.21|插件标记与 `Fabric Loom: 1.17.21` 一致|PASS|
|Gradle|9.6.0 bin|官方分发生成 Wrapper，Launcher 和 Daemon 同一 JDK|PASS|
|Java|Temurin 25.0.5+8|25.0.5+8-LTS，javac 25.0.5，main、client、test 编译器均指向该目录，release 25|PASS|
|脚本与工具|PowerShell 7、Git、Groovy|便携 PowerShell 7.7.1、系统 5.1.26100.10248、Git 2.51.0.windows.2、Groovy 4.0.32|PASS|
|编码|UTF-8|源码、资源、测试 JVM 与文档 UTF-8。Gradle 守护进程改用 COMPAT 适配 Windows 参数文件|PASS|

[官方版本与选择依据](../architecture/environment.md) · [安装流程](../docs/development/installation.md)。六个候选组件版本均保留。新增固定 JUnit 5.13.4、Fabric Installer 2.0.1，模组暂定 0.1.0-dev。没有动态版本、快照构建基线或玩法代码。

**历史检查 PASS**。只读检查旧工程两份 Gradle 脚本、属性、Wrapper 配置、模组元数据、DEV_COMMANDS.md、DEVLOG_SILICON_ORE.md、build/libs 和运行日志。历史为 26.1、Loader 0.18.6、API 0.145.1+26.1、Loom 声明 1.15-SNAPSHOT、Wrapper 9.3.0，含两份模板 JAR 和硅矿日志、ModRemap 警告。旧文档此次按 UTF-8 可读。原 JAVA_HOME 和 PATH 为 Oracle 25.0.2，系统 Gradle 9.4.1，默认 GRADLE_USER_HOME 指向旧缓存。未用旧缓存执行新构建，未更改全局设置或已有游戏实例。原始参考文档含私人路径，仅原地保留并忽略。

## 命令与证据

表中 Gradle 参数均接在 `.\gradlew.bat` 后。原始记录在本机 `%LOCALAPPDATA%\IndustrialDev\phase0-263`，下称工作目录。未上传含私有路径的日志。

|命令或动作|退出码|判定与证据|
|---|---|---|
|`--version`、`projects`|0、0|PASS，根项目、:modules 和 :modules:core|
|`:modules:core:tasks --all`|0|PASS，含 runClient、runServer、runPackagedClient 与 test|
|`:modules:core:dependencies` 及追加 `--configuration runtimeClasspath`|各 0|PASS，finaldeps.log 无 FAILED，finalruntime.log 含目标 Loader、API 与 Minecraft common|
|`clean build --stacktrace`|初次 1，修复后 0|初次 FAIL，最终 PASS，公共与客户端编译、资源处理、打包和测试执行|
|`:modules:core:test --rerun-tasks`|0|PASS，2 执行，0 跳过、失败和错误。另用 --info 核实工具链|
|`jar tf modules/core/build/libs/industrial_core-0.1.0-dev.jar`、Get-FileHash|0|PASS，含根 fabric.mod.json、LICENSE、MANIFEST.MF、IndustrialCore.class 和 client/IndustrialCoreClient.class。无测试类、游戏内容或嵌套 JAR|
|`.\tools\doctor.ps1`、`.\tools\verify.ps1`|各 0|PASS，原机 verifyFinal.log，空缓存 finalFresh.log|
|副本声明 a → b → a、无效 JAVA_HOME、移除测试源|各 1|PASS，分别拒绝循环依赖、错误 JDK、test NO-SOURCE。最后一项 Gradle 自身仍返回成功|
|`clean build --offline`|0|PASS，已完成联网构建后的独立检查|
|`:modules:core:runClient`|0|PASS，client.log。09:25:50/51 通用和客户端初始化。09:27:13 与 09:27:44 两次进入 New World，均保存，09:27:57 Stopping!|
|`:modules:core:runServer`|0|PASS 加载，BLOCKED 完整运行。server.log 09:25:27 公共入口，未见客户端入口，随后要求 EULA|
|`java -jar fabric-installer-2.0.1.jar server -mcversion 26.3 -loader 0.20.1 -downloadMinecraft -dir .`|安装输出完成|PASS，实际本地文件名 installer.jar，已校验并生成独立服务端。server.jar 的 SHA-1 与官方清单一致|
|`java -Xmx2G -jar fabric-server-launch.jar nogui`|0|PASS 成品加载，BLOCKED 完整运行。packaged.log 09:29:16 公共入口，09:29:17 EULA 提示|
|`.\tools\prepare-profile.ps1 -ProfileName <组名>`|0|PASS，五组文件均校验，Clean 另用空下载目录重新下载 API|
|`:modules:core:runPackagedClient -Pprofile=Clean`|0|PASS，默认 Clean。prod.log 09:30:49 双入口，09:31:16 进世界，09:31:44 保存，09:31:50 正常退出|
|同任务 Performance、Technical、Full、Full 复测|各 0|PASS 进入世界、保存并退出。使用本次 Clean 的隔离存档副本及临时 `-I quick.gradle` 传入 `--quickPlaySingleplayer "New World"`，手动选择同一世界也可。日志分别为 Performance、Technical、Full-first、Full 的 .log|

JUnit XML 位于 `modules/core/build/test-results/test/`。MetadataTest 的 expandsRequiredMetadata 检查 schema、ID、占位符和依赖集合，separatesEntrypoints 检查入口名称与通用接口。报告按单轮统计，未累计重复执行。processClientResources、processTestResources 等任务没有输入，不计入测试。

## 产物与校验值

|文件|SHA-256|
|---|---|
|`modules/core/build/libs/industrial_core-0.1.0-dev.jar`|`eef1e4c6038acb4010d0c15a8684c91336f04a31d4575740cf20c0e8fde5fe2a`|
|`modules/core/build/libs/industrial_core-0.1.0-dev-sources.jar`|`b8d31af37f91f2d6e01a889937532c5c37184c373233bbb140fb7d1a300ab062`|
|`gradle/wrapper/gradle-wrapper.jar`|`497c8c2a7e5031f6aa847f88104aa80a93532ec32ee17bdb8d1d2f67a194a9c7`|
|`gradle-9.6.0-bin.zip`|`bbaeb2fef8710818cf0e261201dab964c572f92b942812df0c3620d62a529a01`|

安装时只取第一行。原仓库已有 LICENSE 的工作区换行曾为 CRLF，导致第一次出包与新检出的哈希不同。按仓库属性检出为 LF 后重新构建和安装，Git 中许可内容未变。主仓库、模拟检出与五套实例使用相同二进制。

## 故障与复现

- **FAIL → PASS** 初次测试进程报 `java.lang.ClassNotFoundException: worker.org.gradle.process.internal.worker.GradleWorkerMain` 和 `Process 'Gradle Test Executor 1' finished with non-zero exit value 1`，尚未执行测试。build.log、clone.log 保存原始输出。Windows 启动器原生 GBK，Gradle 写入的 UTF-8 参数文件含中文。只覆盖守护进程的 file.encoding 为 COMPAT 后在同一副本离线重跑成功，见 compat.log。随后固定源文件、资源和测试 JVM 编码，再全新检出验证。
- **FAIL → PASS** 首次直连 projects 长时间未结束，采用已有网络代理的会话参数重试成功后停止重复任务。Faithful 直连报 `curl: (28) Operation timed out after 140003 milliseconds with 8775488 out of 13116019 bytes received`，经代理重新下载并验证 SHA-512。安装使用已验证副本，未使用残缺文件。无私人代理配置进入仓库。
- **PASS 模拟新机** 两次独立 `git clone --no-local`，分别验证修复提交 c4bf175 和构建提交 baf9463。后者使用工作目录下的“最终 检出”和“最终 空缓存”，PowerShell 7.7.1 运行 verify.ps1 返回 0，测试 2/2，二进制哈希一致。使用同机便携 JDK 和网络代理，未复制 Gradle 缓存或未提交文件。
- **NOT TESTED** 第二台实体电脑、GitHub 托管 runner、IDE 实际导入。已核对工作流引用的三个 Action 清单，未推送或触发远端任务。
- **BLOCKED** 两份 eula.txt 保留 false。开发端配置回环、参数 25583/industrial-dev，成品端配置回环、25584/industrial-release。双方 online-mode=true。日志 `You need to agree to the EULA in order to run the server.` 尚无 Done，未验证实际监听、stop、重启和重连。
- **BLOCKED** 未取得可用的已授权正式启动器会话。生产任务使用 Loom 自带的测试身份，出现用户属性 401、Realms SignedJWT 或超时。没有做正式启动器原版对照、正版登录或联机。成品客户端的本地加载与单人世界有独立实测证据。

## 第三方兼容性矩阵

[锁表](profiles/mods.lock.json) 记录 Modrinth 项目与版本 ID、来源、CDN 文件名、SHA-512、平台依赖、端别及 JAR 内 depends、breaks、嵌套声明。[分组](profiles/groups.json) 只作用于外置实例，Server 只装 API 和 Core。已核对全部 16 个文件为适用 26.3 的 release，模组筛选 Fabric，两个 ZIP 按资源类型放置。下表的 PASS 仅对应注明的实测范围。除 API 外，专服功能均 NOT TESTED。

|候选和版本 ID|适用范围|实测结论|
|---|---|---|
|Fabric API 0.170.0+26.3 · uim1dISX|双端，Loader ≥0.19.3、Java ≥25|PASS 两端加载|
|Sodium 0.9.4 · WpLMZKBh|客户端，排斥 Iris ≤1.12.0|PASS 性能组和全集渲染。触发 NVIDIA_THREADED_OPTIMIZATIONS_BROKEN 兼容处理|
|Lithium 0.26.6 · W9og9eYF|双端可选，MixinExtras ≥0.5.5|PASS 客户端加载，实际 0.5.5。NOT TESTED 性能收益|
|Iris 1.12.3 · fvZhQOqk|客户端，Sodium ≥0.9.3-|PASS 0.9.4 联合启动和 K 切换。平台 required 指向 tFcTKXDx 即 0.9.3，未替换实测候选|
|Complementary Reimagined r5.10.1 · fokAwHpM|客户端 shaderpacks|PASS 选择、启用、关闭、恢复及全集再次加载。FAIL 局部解析，inIceCaves 未识别 BIOME_ICE_CAVES，block.10104 忽略 stone_slab.variant。R 独立重载未取得成功证据|
|Carpet 26.3 · yt9oDFOj|服务端及集成服，客户端可选|PASS 单机加载 26.3+v260915。NOT TESTED 规则、tick|
|MaLiLib 0.30.4 · FYrw9l7s|客户端，需要 networking 和 resource-loader-v1|PASS 组件共同加载，满足反向排斥边界|
|Litematica 0.29.3 · 1x4fInAx|客户端，需 MaLiLib ≥0.30.3- 且 <0.31.0-|PASS M 打开菜单。NOT TESTED 实际投影|
|MiniHUD 0.41.4 · Z6YJFFsj|客户端，同一 MaLiLib 区间|PASS 时间、坐标、朝向叠加。默认重叠见下文|
|Tweakeroo 0.30.3 · yfmmWpne|客户端，同一 MaLiLib 区间|PASS X+C 打开设置。首次配置加载 FAIL，Full 复测未再报错|
|TweakerMore 3.35.0 · PyId1FtM|客户端，MaLiLib ≥0.29.4、conditional-mixin ≥0.2.0|PASS 共同加载，实际嵌套 0.6.5。NOT TESTED 各项开关|
|Xaero’s Minimap 26.6.3 · nlWMQvIZ|客户端，服务端可选，World Map ≥1.47.1 若存在|PASS 小地图可见|
|Xaero’s World Map 1.47.3 · WcnIWnOg|客户端，服务端可选，Minimap ≥26.6.1 若存在|PASS 改 J 后打开世界地图。两包都含 XaeroLib 1.8.11|
|Jade 26.3.5+fabric · 71CTWqdE|双端可选，API ≥0.160.3|PASS 方块提示显示 Tall Grass|
|IMBlocker 原项目 7.3.4 · ItyT6CSP|客户端，Java ≥25、Fabric API|PASS W 未弹候选，聊天中文上屏后 Esc 取消，M 正常。NOT TESTED 告示牌、搜索、Alt+Tab|
|Faithful 32x 26.3-september-2026 · lDYpMiqk|客户端 resourcepacks|PASS 日志确认启用，F3+T 后画面恢复。NOT TESTED 全纹理覆盖|

**FAIL → PASS 全集默认配置**。M 同时分配给 Litematica 与世界地图，实测先弹投影菜单。MiniHUD 与小地图都在左上角。只在 Full 测试副本将地图键改 J、hudAlignment 改 bottom_right。重启后 J 打开世界地图，右下角坐标和左上角小地图分别可见。Technical 与 Full 首次报告 `Failed to load config file ... tweakeroo.json`，退出后配置生成，Full 重进未再出现。默认配置冲突不会由安装脚本自动改写。

另有非致命提示。开发环境无客户端资源文件时 Loader 提示 build/resources/client 缺失。部分实例提示 minecraft:end_of_frame 不存在、SpecialGuiElementRegistryImpl 或 WorldTimeUniforms 类探测失败，生产运行还有原生访问和 Unsafe 警告。未观察到因此阻止进世界，不据此推断所有渲染路径正常。GPU 为 RTX 4060 Laptop、OpenGL。独立 Sodium/Lithium 对照、帧时间、MSPT、路标联动、完整热键和长时稳定性仍为 NOT TESTED。

## 交付结构和下一步

```text
README.md、AGENTS.md、CONTRIBUTING.md、LICENSE
.gitattributes、.gitignore、.github/workflows/verify.yml
settings.gradle、build.gradle、gradle.properties、gradlew、gradlew.bat
gradle/wrapper/{gradle-wrapper.jar,gradle-wrapper.properties}
architecture/{environment,modules}.md
docs/development/{installation,windows,troubleshooting}.md
docs/testing.md
specs/core/ENV-001.md
modules/core/{README.md,build.gradle}
modules/core/src/main/{java/.../IndustrialCore.java,resources/fabric.mod.json}
modules/core/src/client/java/.../client/IndustrialCoreClient.java
modules/core/src/test/java/.../MetadataTest.java
tools/{doctor,verify,prepare-profile}.ps1
verification/{phase-0.md,profiles/groups.json,profiles/mods.lock.json}
```

原有 README.md、.gitignore 已修改，LICENSE 的 Git 内容不变，其余列出文件均新增。Java 包根为 io.github.zhuozhuo219.industrial.core。游戏目录位于 modules/core/run/{client,server} 和工作目录 instances/Fabric-26.3-{Clean,Performance,Technical,Full,Server}，均不随仓库分发。

建议先由用户决定协议并完成[专服与正式客户端验收](../docs/testing.md)，再做跨机和 CI 复核。玩法开发前确定正式命名、模块 API 与版本策略，用独立规格记录依赖及兼容标准。光影变量和快捷键冲突应独立追踪，不能在 Core 里强制安装或修改辅助模组。
