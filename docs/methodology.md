# 五阶段 AI 工程编排方法论

这套方法论用于**个人或小团队驾驭多模型交付真实工程项目**（尤其是前后端、系统网络、多端协作类仓库），核心目标是在保持高速迭代的同时，守住**产品体感、视觉克制与工程可靠性**。

---

## 阶段 1：定界与设计前置（Design-First）

先从最新的 `main` 切出功能分支或发布分支，例如 `feat/vX.Y.Z`。**禁止直接在 `main` 开发**。新项目可以从[官方工程模板](https://github.com/r1172464137/ai-engineering-template)起步。

先写一条能验收的用户任务。以“在几百台设备中找到一台离线设备并查看详情”为例，比较方案时固定数据、窗口宽度和操作目标，才能看出筛选入口、行密度与详情层级的差别。

### 标准动作
1. **对标拆解**：明确写出参考标杆的**具体模块**，而不是抽象形容词。
   - 错误示范：`给我做一个现代感、高大上的管理后台`
   - 正确示范：`布局参考 New API（shadcn/ui SidebarInset 嵌入画布 + 顶栏指标 + TanStack 表格），权限管理参考 AxonHub（自定义角色 + 功能权限矩阵 + 数据 Scope）`
2. **跨模型视觉抽卡（Cross-Model Visual Gacha）**：
   - 不要让生图模型自己即兴补全提示词（容易陷入霓虹、玻璃毛边、彩虹徽章的 AI Slop 套路）。
   - 由擅长结构与产品约束的模型撰写完整、具体的界面提示词（写清画布分层、色彩预算、禁用的装饰元素、真实业务字段），再交由具备原生生图能力的模型一次批量生成 4–6 张候选图。
   - 人工对比挑出主基调（如浅色选 `SidebarInset` 温和白灰，深色选哑光 Zinc Dark）。
3. **固化 `DESIGN.md`**：把选定的视觉基调、组件原语、Web 与原生端边界写进仓库根目录的 `DESIGN.md`（参见 [templates/DESIGN.md](../templates/DESIGN.md)），后续所有编码模型必须按此执行。候选图和取舍留在 `docs/design/`，验收时用同一组数据复查可操作的界面。

### Web 和原生桌面分别验收

- **先看信息层级。** 参考 New API 的导航与表格、AxonHub 的角色权限、Tailscale Web 的设备筛选。用 `pbakaus/impeccable` 检视主操作是否突出，去掉装饰光晕、彩虹徽章、嵌套卡片和重复标题。图表要能读出时段、单位与真实数值。
- **再看样式来源。** Web 用 Tailwind CSS v4 和 shadcn/ui 的 `variant`、`size` 管控状态。`Sidebar variant="inset"` 与 `SidebarInset` 分出导航外框和内容画布。用 Radix UI 的 `Select`、`Dialog`、`Tabs` 及基于 `Dialog` 的 shadcn/ui `Sheet`。Base UI 可供对照。只安装 Tailwind、保留全局 `button`、`input`、`select` 外观覆盖或给裸标签套空壳组件，都不能通过验收。检查计算样式，再用键盘切换焦点、打开弹层、按 Esc 返回触发控件。
- **用中文走一遍登录。** 在 Windows 上用微软雅黑实测正文、标签和标题。为避免 `font-weight: 550` 和 `650` 导致的假粗或过黑，统一采用 `400/500/600`，辅以留白、细边和 `shadow-xs` 或 `shadow-sm`。居中突出标识和组织名，缩小“登录”标题。断开外网，确认自托管图形验证码仍能刷新和校验。提交账号和密码后，只有服务端返回 2FA 挑战才显示动态码输入框。
- **桌面按平台习惯操作。** 遵循长桥 Longbridge `nsh-design-guides`，保留系统标题栏、快捷键、菜单和可调分栏，避免移植 Web 外框。`ui-ux-pro-max` 仅用作对比度、焦点、缩放和长译文的验收清单。详见[标杆与工具入口](../README.md#顺手工具与标杆参考)。

---

## 阶段 2：按模型特长分工（Multi-Model Routing）

不要把所有活全压给同一个模型或同一个长会话。把角色拆清楚，质量提升非常明显：

| 角色 | 适合的职责 | 核心边界 |
| --- | --- | --- |
| **总控 / 架构师** | 需求定界、阅读代码、写提示词、拆分短任务、审 Diff、分诊评审结果 | 唯一拍板人，不盲信执行者口头总结 |
| **执行者（编码 / 生图）** | 按清晰边界改代码、补单测、打包验证、按既定提示词批量抽卡 | 只接收与当前子任务直接相关的客观事实和验收标准 |
| **独立盲审者** | 在全新零上下文会话里独立审查代码、安全边界与发布物 | 不读历史对话、旧问题清单或整改过程 |

---

## 阶段 3：活规范与确定性门禁（Spec + Preflight）

### 把目录迁移变成可重复的检查

多端仓库只建实际需要的目录。迁移时同步改构建入口、CI、文档与预检，防止下一个任务按旧路径重新建目录。

| 路径 | 职责 |
| --- | --- |
| `apps/{web,desktop,android,openwrt}` | 各端入口、界面和平台打包 |
| `crates/`、`proto/` | 共享 Rust 模块与跨端协议 |
| `deploy/`、`tests/`、`tools/` | 部署文件、跨端测试和工程脚本 |
| `docs/design/`、`docs/archive/` | 当前设计依据和归档材料，归档不充当现行规范 |

在本地和 CI 运行同一份 [`tools/preflight.py`](https://github.com/r1172464137/ai-engineering-template/blob/main/tools/preflight.py)。多端项目启用 `--multi-app`，核对顶层目录白名单，发现旧 `web/` 等目录回流时指出 `apps/web/` 这一目标路径。用 `--i18n apps/web/src/locales` 解析各语言 JSON，按完整键路径比较缺键、多键和占位符。翻译可调换 `{name}` 与 `{count}` 的顺序，不能漏掉或改名。Markdown 本地链接、图片与标题锚点也在预检范围内。

### 进入评审前

- **活规范（Spec-as-Code）**：通过 `AGENTS.md` 和 `.trellis/spec/` 记录架构边界、命名规则、踩坑经验；新任务开始前只读目标层规范，避免把整仓塞进上下文。
- **确定性门禁先行**：凡是能靠脚本和编译器回答的问题，全部交给脚本（格式检查、Lint、单测、文档断链检查、许可证与发行文件完整性检查）。
- **提交粒度**　按功能保留原子化的英文 Conventional Commits，例如 `fix(web): restore focus after closing device details`。保持提交历史，不 squash。
- **硬原则**：门禁未通过不进评审；没跑过的命令不得写成已验证。

---

## 阶段 4：零上下文独立盲审与封板

完整规则见 [templates/REVIEW_GOVERNANCE.md](../templates/REVIEW_GOVERNANCE.md)，精髓只有四条：

1. **零上下文**：等实现与本轮测试全部结束后，新开完全独立的会话送审，**禁止附带历史对话、旧评审结论、修复过程或预期结论**。
2. **五项硬证据**：每条缺陷必须给出 `file:line`、触发条件、实际影响、最小复现步骤、0–100 置信度。
3. **置信度过滤**：仅 `confidence >= 80` 且为 `P0 / P1` 的核实缺陷进入本轮必修清单；`P2` 进下版待办，无复现路径的推测归为“待实测风险”。
4. **限轮封板**：每个里程碑最多 **全量盲审 + 增量验收** 两轮（重大版本可手动加一次仅 P0 阻断的终审），防止无限纠缠细节。

---

## 阶段 5：真机与生产态闭环验收

单元测试全部变绿，不代表真实用户能用得顺手。发版前后必须跑一次“真用户视角”的闭环验证：

- **最小权限容器冒烟**：`read_only: true` + `cap_drop: [ALL]` + `no-new-privileges:true` 下验证初始化、重启持久化与健康检查。
- **真实网络与反代实测**：挂真实 Nginx / OpenResty 公网 HTTPS 证书，实测登录、Cookie/Origin 校验、客户端证书信任链与端口转发。
- **首次上手体检**：以完全陌生用户的视角走一遍“首次打开 → 初始化 → 登录 → 添加节点/资源”，把所有反人类细节（例如手敲 UUID、隐藏在折叠菜单里的关键配置）立即记入下一版本 Roadmap。

### 合回主线并发布

在分支上跑完全量门禁，完成零上下文全量盲审、修复与增量验收两轮封板。确认目标 `main` 与验收基线一致后，获授权再切回 `main`，执行 `git merge --no-ff feat/vX.Y.Z`。复核合并结果和 CI，再从该合并提交打 `vX.Y.Z` 标签、发布 GitHub Release，附各平台归档和 `SHA256SUMS`。

### 从 Release 发布多架构镜像

1. 人工发布 Release 后，GitHub Actions 监听 `release` 事件的 `published` 类型。若 Release 本身由内置 `GITHUB_TOKEN` 创建，把镜像作业接在同一工作流的发布作业之后，避免依赖[不会再触发的事件](https://docs.github.com/en/actions/concepts/security/github_token)。
2. 仅发布作业申请 `contents: read` 和 `packages: write`。按确切标签用 `gh release download` 取回 Linux amd64、arm64 归档和清单。每个文件都须有对应 SHA-256 且校验通过，缺包、缺摘要或不匹配就停止。
3. 用内置 `GITHUB_TOKEN` 登录 `ghcr.io`，无需本地 `write:packages` PAT。Dockerfile 按 `TARGETARCH` 选已验证的二进制，Buildx 用 `--platform linux/amd64,linux/arm64 --push` 发布同一版本，最后用 `docker buildx imagetools inspect` 核对两个平台与摘要。见[可复制的 GHCR 工作流](https://github.com/r1172464137/ai-engineering-template/blob/main/docs/RELEASE_CHECKLIST.md)。
