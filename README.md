# awesome-workflow

我平时写 Rust、网络服务、Web 后台以及 Windows/Android 客户端攒下来的一套开发笔记、模板和脚本。

## 两份 AGENTS.md 怎么用

| 文件 | 放在哪里 | 负责什么 |
| --- | --- | --- |
| [全局规则](templates/global/AGENTS.md) | Codex 的 `$CODEX_HOME/AGENTS.md`，未设置时用 `~/.codex/AGENTS.md` | 我怎么做决定、怎么协作、写代码和验收 |
| [项目规则](templates/AGENTS.md) | 仓库根目录的 `AGENTS.md` | 这个项目的契约、分工、命令、门禁和发布权限 |

全局规则装一次。项目规则按仓库裁剪，已有同名文件时合并需要的段落，保留项目原有约束。团队成员没有安装个人偏好，也能单独使用项目规则。需要配套预检和 CI 时，可从 [ai-engineering-template](https://github.com/r1172464137/ai-engineering-template) 直接[创建新仓库](https://github.com/r1172464137/ai-engineering-template/generate)。

## 仓库里有什么

- [docs/methodology.md](docs/methodology.md) — 我现在用的单模型和多模型协作流程：版本按 `alpha → beta → rc → stable` 走，先定接口契约，再用独立 `git worktree` 并发写解耦模块（配 `sccache` 防重编），日常靠 L1/L2 自动化测试兜底，每个里程碑合流后做零上下文盲审和一次真机验收。
- [docs/pitfalls-playbook.md](docs/pitfalls-playbook.md) — 22 条实际踩过的坑和改法，涵盖版本节奏、多 worktree 并发、Web 会话与弹窗、NAT/反代握手、静态 musl 容器、Android `VpnService` 断开、Windows 安装包和 GitHub Actions 发布。
- [templates/DESIGN.md](templates/DESIGN.md) — Web 后台（Tailwind v4 + shadcn/ui + Radix）和原生桌面的界面约束。
- [templates/REVIEW_GOVERNANCE.md](templates/REVIEW_GOVERNANCE.md) — 独立盲审标准：P0/P1/P2 分级、五项证据、置信度 `>= 80` 过滤、每版本限两轮。
- [scripts/sync-skills.ps1](scripts/sync-skills.ps1) / [scripts/sync-skills.sh](scripts/sync-skills.sh) — 多 Agent 的 Skill 同步脚本。

## 工具与参考

### 开发与编排

- **T3 Code** — 多模型委派入口，支持按任务分派不同模型和 `worktree` 隔离。
- **Trellis** — 把项目规范按模块放在 `.trellis/spec/` 下，新会话按需读，不用每次把整仓塞进上下文。
- **Orca** — 需要独立分支、终端或多个 Agent 并行跑时用。
- **[huacnlee/cargo](https://github.com/huacnlee/cargo)** + **`sccache`** — 大工作区和多 worktree 并行编译 Rust 时省时间。
- **[EasyTier](https://github.com/EasyTier/EasyTier)** — 组网和隧道底座。
- **[OpenResty](https://openresty.org/) / Nginx** — 管理面反代与公网 TLS，和设备 mTLS/UDP 控制端口分开。

### 界面参考

Web 后台用 Tailwind CSS v4 + shadcn/ui（Radix 版），导航外框和内容区用 `SidebarInset` 分开，去掉旧全局 `button`/`input`/`select` 样式覆盖；Windows 中文避开 `550/650` 假粗体，只用 `400/500/600`。具体写法见 [templates/DESIGN.md](templates/DESIGN.md)。

- 布局参考：[New API](https://github.com/QuantumNous/new-api)
- 角色权限参考：[AxonHub](https://github.com/looplj/axonhub)
- 设备列表筛选参考：[Tailscale Web](https://tailscale.com/docs/features/access-control/device-management/how-to/filter)
- 组件原语：[shadcn/ui](https://ui.shadcn.com/docs/components/radix/sidebar)、[Radix UI](https://www.radix-ui.com/primitives)、[Base UI](https://base-ui.com/)
- 视觉复查：[Impeccable](https://github.com/pbakaus/impeccable)（检查层级和多余装饰）、[ui-ux-pro-max](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill)（仅核对键盘、焦点、对比度和长译文）
- 原生桌面：[Longbridge `nsh-design-guides`](https://github.com/longbridge/nsh/tree/main/skills/nsh-design-guides)

## 同步本地 Skill

同时用 Codex、Claude Code、Gemini 和项目内 `.agents/skills` 时，Skill 很容易分散在不同目录。维护一份源目录后用脚本同步，支持先 dry-run 看变更：

```powershell
# Windows (PowerShell)
.\scripts\sync-skills.ps1 -SourceDir "$HOME\.codex\skills" -DryRun
.\scripts\sync-skills.ps1 -SourceDir "$HOME\.codex\skills"
```

```bash
# Linux / macOS / WSL2
bash scripts/sync-skills.sh --source "$HOME/.codex/skills" --dry-run
bash scripts/sync-skills.sh --source "$HOME/.codex/skills"
```

## License

[MIT](LICENSE)
