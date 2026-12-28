# Repository Agent Rules (`AGENTS.md`)

> 精简通用的项目级 AI 协作入口规则模板，按需裁剪后放入仓库根目录。

## 工作方式

- **小事直办**：问答、只读检查、单文件小改动直接处理并按需验证后结束，不走重规划或归档流程。
- **大改先对齐**：涉及多文件或架构级改动，先读代码，列出目标、涉及文件、预计改动规模和验证方法；确认一次后再动工。
- **并行编排（Wave 0/1/2 Worktree DAG）**：横向解耦模块或同一契约下的多端开发，采用 **Wave 0 契约先行（总控提交共享 Schema/Proto/DTO 与文件白名单）→ Wave 1 2–4 路独立 `git worktree` 隔离并行 → Wave 2 总控审 Diff、按功能原子合流并跑全量 L1/L2 门禁**。并行 Worker 严禁直接修改锁文件、版本清单、路线图与编译内嵌产物；强前后依赖或单点小改保持串行。
- **版本归类与验收节奏**：用户提出新问题、缺陷或需求时无需指定版本号，由 AI 按“单版本主题聚焦、小步快跑”原则自动排入合适里程碑并维护 `docs/ROADMAP.md`（遵循 `alpha → beta → rc → stable` 四阶段轨道）。开发阶段按功能拆分为独立提交并由 L1/L2 自动化测试（静态检查、单测、仿真与容器冒烟）兜底，不在单个小项完成后频繁打扰用户实测，统一在当前版本里程碑合流后交付一次性 L3 真机验收清单。
- **分支**：从最新 `main` 切出功能或发布分支（如 `feat/vX.Y.Z`），禁止直接在 `main` 开发。
- **设计前置**：先读根目录 `DESIGN.md`。新界面先确定任务与真实字段，跨模型视觉抽卡，人工选定方案并写入契约后再编码。
- **Web**：用 Tailwind CSS v4、shadcn/ui 变体和 `SidebarInset` 双层画布。交互用 Radix 版 `Select`、`Dialog`、`Sheet`、`Tabs`。去掉装饰光晕和空卡片，删除旧全局 `button`、`input`、`select` 外观覆盖。所有 Modal / Sheet 支持点空白遮罩与 `Esc` 关闭（未保存表单防误触）。Windows 中文用 `400/500/600`，避免 `550/650` 假粗体。居中登录页用自托管离线图形验证码，仅在收到 2FA 挑战后展示第二步，会话通过 `HttpOnly + SameSite=Strict` Cookie 持久化。
- **原生桌面与移动端**：桌面遵循长桥 `nsh-design-guides`，保留平台窗口、菜单和快捷键，最终交付一键安装程序而非黑框脚本。客户端默认单地址自动发现与自然语言诊断。`ui-ux-pro-max` 仅用于交付检查。
- **多端目录**：应用入口放 `apps/{web,desktop,android,openwrt}`，按需使用 `crates/`、`deploy/`、`docs/{design,archive}`、`proto/`、`tests/`、`tools/`。用 `tools/preflight.py` 检查顶层目录白名单、旧目录回流、结构化 i18n 键与占位符、Markdown 链接和锚点。
- **确定性门禁优先**：能用脚本、Lint、单测、构建确认的项必须实跑并核对退出码，不以口头判断替代实测。
- **独立盲审**：里程碑或发版前遵循 `docs/REVIEW_GOVERNANCE.md`，在新开零上下文会话中独立评审，禁止附带历史对话、旧清单或引导材料；大版本（> 1500 行或横跨后端与多端）阶段 1 支持按领域 2 路并行零上下文盲审，由总控汇总去重。
- **Git 规范**：提交信息使用英文 Conventional Commits（`type(scope): imperative summary`），按功能原子提交，禁止 squash。全量门禁通过、零上下文全量盲审与增量验收两轮封板后，才用 `git merge --no-ff` 合回 `main`。在合并提交上打标签并发布。
- **GHCR 与发行包**：发行压缩包仅保留运行文件与合规许可，不夹带仓库源码杂物；容器镜像优先静态 musl + `alpine`（或 `scratch`）并以最小权限非 root 运行。发布作业用内置 `GITHUB_TOKEN` 和 `packages: write`，从同一 Release 下载并逐包核对 SHA-256，用 Buildx 推送 `linux/amd64,linux/arm64` 镜像，不依赖本地 PAT。
- **显式发布边界**：验证完成后汇报结果；仅在用户明确要求时执行 `git commit`、`git push`、发版或归档。
