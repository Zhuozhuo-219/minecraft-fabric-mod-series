# Industrial Core

临时 ID 为 `industrial_core`，版本来自根属性。此阶段仅验证入口、依赖和测试路径，无方块、物品、机器、Mixin 或注册逻辑。

|目录|职责|
|---|---|
|src/main/java|IndustrialCore 实现 ModInitializer，打印 `[industrial_core] common initialized`|
|src/client/java|IndustrialCoreClient 实现 ClientModInitializer，打印 `[industrial_core] client initialized`|
|src/main/resources|fabric.mod.json 由 processResources 展开版本和依赖|
|src/test/java|MetadataTest 检查处理后的资源、入口分离、依赖集合和初始化接口|

从仓库根目录运行 `.\gradlew.bat :modules:core:build`。交付前再运行 `.\tools\verify.ps1`。二进制位于 `modules/core/build/libs/`，带 -sources 的包只用于读源码。开发和安装验证见[测试指南](../../docs/testing.md)。
