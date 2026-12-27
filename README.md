<div align="center">

# Awesome Workflow

**个人顺手工具清单 · 多模型 AI 工程编排方法论 · 反 AI 味设计模板**

[![License: MIT](https://img.shields.io/badge/License-MIT-0F766E.svg)](LICENSE)
[![Workflow: Multi-Model](https://img.shields.io/badge/Workflow-Multi--Model%20Orchestration-18181B.svg)](docs/methodology.md)
[![Design: Anti-Slop](https://img.shields.io/badge/Design-Anti--Slop%20Web%20%26%20Native-0D9488.svg)](templates/DESIGN.md)

[核心方法论](#核心方法论五阶段闭环) · [顺手工具清单](#顺手工具与标杆参考) · [开箱模板](#开箱即用模板) · [跨 Agent Skill 同步](#跨-agent-skill-统一同步)

</div>

---

这个仓库记录我在真实系统级开发（Rust、网络隧道、多端控制台、容器运维）中筛选出的**顺手工具**、**多模型协作工程方法论**，以及直接可复用的**设计契约、独立盲审与跨 Agent 同步模板**。

新项目可以直接[一键创建仓库](https://github.com/r1172464137/ai-engineering-template/generate)。官方起步模板 [ai-engineering-template](https://github.com/r1172464137/ai-engineering-template) 已配好设计契约、预检脚本、CI 和发布清单。已有项目可以[按需复制模板](#开箱即用模板)。

---

## 核心方法论：五阶段闭环

针对 AI 编程最常见的三大通病（**上下文漂移、自我盲审失灵、写完才发现交互反人类**），将研发流程收敛为固定五阶段闭环（详见 [docs/methodology.md](docs/methodology.md)）：

```mermaid
flowchart LR
    S1["1. 定界与设计前置<br/>标杆拆解 · 抽卡定调 · DESIGN.md"]
    S2["2. 多模型特长分工<br/>总控拆单 · 专精执行"]
    S3["3. 活规范与确定性门禁<br/>Spec-as-Code · Preflight · CI"]
    S4["4. 零上下文独立盲审<br/>P0/P1/P2 · 置信度 ≥ 80 · 限两轮"]
    S5["5. 真机生产态验收<br/>只读容器 · 真反代 · 槽点回流"]

    S1 --> S2 --> S3 --> S4 --> S5
    S5 -.->|"迭代需求回流 Roadmap"| S1
```

| 阶段 | 解决什么问题 | 关键动作 |
| --- | --- | --- |
| **1. 设计前置** | 让候选方案解决同一项真实任务 | 拆解标杆页面，跨模型视觉抽卡，人工选定构图和交互，写进 `DESIGN.md` 再实现 |
| **2. 特长分工** | 避免单模型既当架构师又当码农又当画师导致全面平庸 | 总控模型负责方案、提示词、分诊与复核；执行模型负责批量编码、文档与视觉抽卡 |
| **3. 确定性门禁** | 不让模型用“我觉得没问题”代替编译与测试 | 先跑 `preflight.py`、格式化、Lint、单测与构建，门禁失败不可靠评审抵消 |
| **4. 独立盲审** | 消灭长对话里的同源确认偏误 | 新开**零上下文独立会话**，禁喂旧对话/旧清单/引导材料；按五项证据与置信度 `>= 80` 过滤误报，里程碑限两轮 |
| **5. 真机闭环** | 纸面测试通过 ≠ 真实环境好用 | 在 `read-only` + `cap_drop: [ALL]` 容器与真实反代环境下上手实测，真实槽点立即沉淀为下版路线图 |

---

## 从分支到发布

- **分支**　从最新 `main` 切功能或发布分支（如 `feat/vX.Y.Z`），禁止直接在 `main` 开发。按功能保留原子化的英文 Conventional Commits。全量门禁通过，完成零上下文全量盲审和增量验收两轮封板，才用 `git merge --no-ff` 合回 `main`。在合并提交上打标签、发 Release。
- **目录**　多端项目把入口放进 `apps/{web,desktop,android,openwrt}`，其余按 `crates/`、`deploy/`、`docs/{design,archive}`、`proto/`、`tests/`、`tools/` 分工。用 `tools/preflight.py` 检查顶层目录白名单、旧目录回流、结构化 i18n 键与占位符、Markdown 链接与锚点。
- **镜像**　GitHub Actions 从同一 Release 下载两个架构的归档，逐包校验 SHA-256，再用 Buildx 推送 `linux/amd64` 和 `linux/arm64` 到 GHCR。只给发布作业的内置 `GITHUB_TOKEN` 授予 `packages: write`，本地无需 `write:packages` PAT。见[发布流程](docs/methodology.md#从-release-发布多架构镜像)。

---

## 顺手工具与标杆参考

### 1. AI 编排与规范工程

| 工具 / 项目 | 角色定位 | 为什么顺手 |
| --- | --- | --- |
| **T3 Code** | 多模型编排与委派中枢 | 可以在同一工作流里按特长把任务委派给不同模型（如总控、批量实现、原生生图），支持 worktree 隔离与异步回调 |
| **Trellis** | 项目活规范与上下文管理 | 用 `.trellis/spec/` 把编码契约、评审规范与模块边界沉淀在仓库里，新会话直接按需加载，显著降低上下文漂移 |
| **Orca** | Worktree 与多 Agent 协作 | 需要并行分支、独立终端或托管多个编程 Agent 协同推进时顺手 |

### 2. UI / UX 设计哲学与反 AI 味参考

Web 控制台要同时避开两类问题。去掉霓虹、玻璃和装饰卡片后，还要打开开发者工具看按钮和表单的样式来源。**装了 Tailwind CSS v4，却仍由旧全局 `button`、`input`、`select` 规则覆盖组件**，会让主次操作、焦点和禁用状态都长得一样。

用 `SidebarInset` 分开导航外框与主画布，组件用 shadcn/ui 的 `variant`、`size` 和 Tailwind 工具类。选择、弹窗、抽屉和页签采用 Radix 版 `Select`、`Dialog`、`Sheet`、`Tabs`。原生桌面遵循长桥规范，保留系统窗口和菜单习惯。两端分别按[设计契约](templates/DESIGN.md)验收。

Windows 上用微软雅黑实测中文层级，避免 `550/650` 假粗体，统一用 `400/500/600`，浮层按需用 `shadow-xs` 或 `shadow-sm`。登录页居中突出组织名，图形验证码自托管、离线可用。仅在服务端要求 2FA 时进入第二步输入动态码。

| 工具 / 参考 | 适用端 | 为什么顺手 / 怎么用 |
| --- | --- | --- |
| **[New API](https://github.com/QuantumNous/new-api)** | Web 控制台布局 | 对照导航、仪表盘和表格的布局，确定哪些信息需要同时可见 |
| **[AxonHub](https://github.com/looplj/axonhub)** | Web 权限模型 | 对照角色、权限点和数据范围，检查用户能否看懂一项授权会影响哪些资源 |
| **[Tailscale Web](https://tailscale.com/docs/features/access-control/device-management/how-to/filter)** | Web 设备列表 | 对照真实检索任务，检查名称、状态和筛选条件能否帮用户迅速定位设备 |
| **[Impeccable (`pbakaus/impeccable`)](https://github.com/pbakaus/impeccable)** | Web 反 AI 味 Skill | 对照 `DESIGN.md` 复查信息层级，找出抢占主操作的装饰、重复文案和无意义的色块 |
| **[shadcn/ui](https://ui.shadcn.com/docs/components/radix/sidebar) / [Radix UI](https://www.radix-ui.com/primitives) / [Base UI](https://base-ui.com/)** | Web 组件与交互 | 本契约选 shadcn/ui 的 Radix 版本。对照 Base UI 理解原语的组合方式，同一控件只用一套行为实现 |
| **长桥 Longbridge [`nsh-design-guides`](https://github.com/longbridge/nsh/tree/main/skills/nsh-design-guides)** | 原生桌面 | 检查标题栏、菜单、快捷键、可调面板与密集表格，避免把网页外框套进原生窗口 |
| **[`ui-ux-pro-max`](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill)** | 仅作验收清单 | 核对键盘、焦点、响应式布局、对比度与长译文。视觉方向和主题由项目契约决定 |

### 3. 网络、构建与部署效率

| 工具 / 项目 | 角色定位 | 为什么顺手 |
| --- | --- | --- |
| **[EasyTier](https://github.com/EasyTier/EasyTier)** | 组网与隧道底座 | 跨地域内网打通、自托管服务器互联与 Mesh 隧道底层组件 |
| **[huacnlee/cargo](https://github.com/huacnlee/cargo)** | Rust 构建提速 | 在大型 Rust 工作区与 WSL2 构建场景下提供更顺手的 Cargo 体验 |
| **[OpenResty](https://openresty.org/) / Nginx** | Web 入口反代与公网 TLS | 给自托管服务管理口挂公网域名与自动证书，同时把设备级 mTLS/UDP 控制流与网页管理面清晰隔离 |

---

## 开箱即用模板

把 `AGENTS.md` 和 `DESIGN.md` 放到项目根目录，`REVIEW_GOVERNANCE.md` 放到 `docs/`。已有约定的项目逐条合并。

| 文件 | 用途 | 补齐的短板 |
| --- | --- | --- |
| [templates/DESIGN.md](templates/DESIGN.md) | 项目前端设计契约模板（Web `SidebarInset` + 原生桌面分流 + Anti-Slop 红线） | 把交互与视觉定型前置到写代码之前 |
| [templates/REVIEW_GOVERNANCE.md](templates/REVIEW_GOVERNANCE.md) | 零上下文独立盲审、P0/P1/P2 分级与置信度 `>= 80` 锁单规范 | 杜绝自我审查幻觉与无限返工内耗 |
| [templates/AGENTS.md](templates/AGENTS.md) | 精简、无废话的仓库级 AI 协作总则 | 统一不同 Agent 进入仓库后的行为边界 |
| [docs/methodology.md](docs/methodology.md) | 完整五阶段方法论、多模型路由表与提示词抽卡实操 | 把个人在线纠偏经验沉淀为可复制流程 |

---

## 跨 Agent Skill 统一同步

当你同时使用 **Codex / Claude Code / Gemini (Antigravity) / 项目内 `.agents/skills`** 时，Skill 很容易散落在各自目录里互相看不见。

仓库内置了跨平台同步脚本，允许维护**唯一一份 Skill 源目录**，一键同步到各 Agent 目录（默认支持演练模式 `--dry-run` / `-DryRun`，不破坏已有文件）：

```powershell
# Windows (PowerShell) — 先预览同步计划
.\scripts\sync-skills.ps1 -SourceDir "$HOME\.codex\skills" -DryRun

# 确认无误后执行同步
.\scripts\sync-skills.ps1 -SourceDir "$HOME\.codex\skills"
```

```bash
# Linux / macOS / WSL2 — 先预览同步计划
bash scripts/sync-skills.sh --source "$HOME/.codex/skills" --dry-run

# 确认无误后执行同步
bash scripts/sync-skills.sh --source "$HOME/.codex/skills"
```

---

## 持续维护原则

- **只收真正在生产/实战中顺手的东西**，不堆没用过的列表链接。
- 每踩一次坑（如设计错位、反代兼容、权限过粗、评审误报），把对应解法沉淀成模板里的一条可执行规则。

## License

[MIT](LICENSE)
