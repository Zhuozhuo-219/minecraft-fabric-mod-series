# 模块依赖图

箭头从使用方指向必要依赖。当前唯一节点 `:modules:core` 的内部出边为零。它只依赖 Java、Minecraft、Fabric Loader 和 Fabric API。`:modules` 是 Gradle 层级容器。每个真实子项目独立产出可安装 JAR。

根构建在项目配置结束时遍历声明的 Gradle 项目依赖。拒绝环路、指向模块树外的边、Core 回指其他模块。该检查覆盖所有配置声明的 ProjectDependency，包括测试边。它无法发现仅在 JSON 中新增的边或反射调用，评审时应对照实际打包元数据。需要共享能力时，把最小接口提到更底层模块，保持依赖方向单一。

## 增加独立模块

1. 先在 `specs/<名称>/` 定义用途、Mod ID、两端入口、可见 API、版本要求和下游影响。列出直接依赖，检查不存在返回本节点的路径。
2. 在 `settings.gradle` 增加 `include ':modules:<名称>'` 并创建对应目录和 build.gradle。沿用 Core 的无版本 Loom 插件、公共工具链和依赖坐标。设置唯一 archivesName、Java 包名、loom.mods 键和 metadata.id。为新模块单独确定版本策略，初期可沿用根 mod_version。
3. 使用 main、client、test 三套目录。公共代码不得引用客户端类。按需引入核心能力，例为 `implementation project(':modules:core')`，同时在 fabric.mod.json 的 depends 声明 `"industrial_core": ">=0.1.0-dev"`。新模块必须同时安装所依赖的独立 JAR，禁止把 Core 重新打入下游包。
4. 复制必要的资源展开规则和测试配置。若资源要允许额外强依赖，调整该模块测试的期望集合。不要复制 Core 专属校验逻辑、入口命名、测试世界或实例目录。新模块运行目录和服务端口必须隔离。
5. 用 `projects`、`:modules:<名称>:dependencies`、根 `clean build` 和独立 test 重跑检查。扩展 verify.ps1 的逐模块 XML、JAR 与依赖图核对，再补上缺依赖、单模块、组合加载和专服测试。CI 现阶段强制计数的对象只有 Core。
