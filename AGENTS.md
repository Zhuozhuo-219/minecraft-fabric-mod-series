# 仓库维护约定

从根目录开始。先读 README、最近的模块 README、对应 specs 和 architecture，再运行 `git status -sb`。尊重已有改动，查看差异后再写入。团队文档统一用 UTF-8 中文。

- 先确认当前目标、模块边界、验收项和回归范围。Phase 0 只管基础设施。没有明确需求时不添加玩法、占位 Mixin、客户端辅助依赖或发布配置。
- 开新终端先按 docs/development/windows.md 选择会话级 JDK 和隔离缓存。仅用 Wrapper，禁止把本机路径、凭据或代理写进仓库。不要读取登录令牌，勿碰既有游戏目录、旧工程和存档。
- 版本以 gradle.properties 和 Wrapper 为准。版本调整要有具体失败证据，在副本一次改一项，记下前后值、首因和重测结果。核对锁表、CI、文档，不使用动态版本或快照。
- 模块强依赖同时写入 Gradle 和 fabric.mod.json。公共入口不得加载客户端类。接口变化先更新 specs，再改实现和有效断言。第三方联测只用 verification/profiles 中的清单。
- 交付前运行 `.\tools\verify.ps1`、`git diff --check` 和 `git status -sb`。改动入口或运行环境时按 docs/testing.md 复测两端。确认 test XML 中的执行数、最终 JAR 条目和哈希。禁止用 NO-SOURCE、跳过或只编译代替测试。
- 报告区分 PASS、FAIL、BLOCKED、NOT TESTED，标明命令、退出码、实际路径或环境变量、限制和人工步骤。只保留脱敏摘录。不得代签 EULA、关闭正版验证、推送或发布未经授权的内容。
