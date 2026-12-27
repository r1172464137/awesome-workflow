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

核心理念很简单：**不迷信单一模型、不靠口头验收、不写 vibe-coding 模板 UI。**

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
| **1. 设计前置** | 避免写完代码才发现界面“AI 味重”或交互反人类 | 先找标杆项目拆解，再由强架构/审美模型写提示词、生图模型批量抽卡定调，最后固化进项目 `DESIGN.md` |
| **2. 特长分工** | 避免单模型既当架构师又当码农又当画师导致全面平庸 | 总控模型负责方案、提示词、分诊与复核；执行模型负责批量编码、文档与视觉抽卡 |
| **3. 确定性门禁** | 不让模型用“我觉得没问题”代替编译与测试 | 先跑 `preflight.py`、格式化、Lint、单测与构建，门禁失败不可靠评审抵消 |
| **4. 独立盲审** | 消灭长对话里的同源确认偏误 | 新开**零上下文独立会话**，禁喂旧对话/旧清单/引导材料；按五项证据与置信度 `>= 80` 过滤误报，里程碑限两轮 |
| **5. 真机闭环** | 纸面测试通过 ≠ 真实环境好用 | 在 `read-only` + `cap_drop: [ALL]` 容器与真实反代环境下上手实测，真实槽点立即沉淀为下版路线图 |

---

## 顺手工具与标杆参考

### 1. AI 编排与规范工程

| 工具 / 项目 | 角色定位 | 为什么顺手 |
| --- | --- | --- |
| **T3 Code** | 多模型编排与委派中枢 | 可以在同一工作流里按特长把任务委派给不同模型（如总控、批量实现、原生生图），支持 worktree 隔离与异步回调 |
| **Trellis** | 项目活规范与上下文管理 | 用 `.trellis/spec/` 把编码契约、评审规范与模块边界沉淀在仓库里，新会话直接按需加载，显著降低上下文漂移 |
| **Orca** | Worktree 与多 Agent 协作 | 需要并行分支、独立终端或托管多个编程 Agent 协同推进时顺手 |

### 2. UI / UX 设计哲学与反 AI 味参考

> **关键认知边界**：**Web 控制台** 与 **原生桌面客户端** 的设计哲学不能混用。Web 端需要两层画布与温和层次，原生桌面端适合满屏细线切分；混用就会出现“桌面规范套网页显得干瘪”或“花哨网页套客户端显得山寨”。

| 工具 / 参考 | 适用端 | 为什么顺手 / 怎么用 |
| --- | --- | --- |
| **[New API](https://github.com/QuantumNous/new-api)** | Web 控制台布局标杆 | React + Tailwind + Base UI 范式，标准的 `SidebarInset` 嵌入画布与高密度仪表盘/表格信息架构，极适合运维与网关后台参考 |
| **[AxonHub](https://github.com/looplj/axonhub)** | Web 权限模型标杆 | React + Tailwind + shadcn/ui 范式，细粒度 **角色（Role）+ 权限点（Scope）+ 数据范围 + API Key Profile** 的 RBAC 设计非常成熟 |
| **[Impeccable (`pbakaus/impeccable`)](https://github.com/pbakaus/impeccable)** | Web 反 AI 味 Skill | 专为 Web 端去 AI Slop 打造的开源设计 Skill，通过 `DESIGN.md` 与 `/critique`、`/distill`、`/polish` 约束审美，不靠固定模板糊弄 |
| **[shadcn/ui](https://ui.shadcn.com/) / [Base UI](https://base-ui.com/)** | Web 组件原语底座 | 代码归属项目本身、无障碍与键盘行为开箱即用，搭配 Tailwind CSS 变量极易兼顾浅色与哑光深色主题 |
| **长桥 NSH Design Guides (`nsh-design-guides`)** | 原生桌面 / 移动端 | 顶级原生应用设计准则（视觉克制、等宽数字 `tabular-nums`、上下文减冗余文案、数据密集表格规范）；**最适合指导桌面客户端**，Web 端取其克制原则即可 |
| **`ui-ux-pro-max`** | 工程底线校验 | 审美阶段容易出模板味，但工程落地时适合用 `--density 8` 约束高密度间距、生成 Token 并做无障碍/响应式/对比度检查 |

### 3. 网络、构建与部署效率

| 工具 / 项目 | 角色定位 | 为什么顺手 |
| --- | --- | --- |
| **[EasyTier](https://github.com/EasyTier/EasyTier)** | 组网与隧道底座 | 跨地域内网打通、自托管服务器互联与 Mesh 隧道底层组件 |
| **[huacnlee/cargo](https://github.com/huacnlee/cargo)** | Rust 构建提速 | 在大型 Rust 工作区与 WSL2 构建场景下提供更顺手的 Cargo 体验 |
| **[OpenResty](https://openresty.org/) / Nginx** | Web 入口反代与公网 TLS | 给自托管服务管理口挂公网域名与自动证书，同时把设备级 mTLS/UDP 控制流与网页管理面清晰隔离 |

---

## 开箱即用模板

直接把 `templates/` 下的文件复制到新项目，即可省去每次从零立规矩的成本：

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
.\scripts\sync-skills.ps1 -SourceDir "E:\SDK\CodexData\.codex\skills" -DryRun

# 确认无误后执行同步
.\scripts\sync-skills.ps1 -SourceDir "E:\SDK\CodexData\.codex\skills"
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
