# Universal AI Engineering Standards & Delivery Playbook

> **适用范围**：任意软件项目、任意技术栈（Web / Backend / Mobile / Desktop / CLI / AI App）、任意团队与任意新功能 / 重构 / 排障 / 发布任务。
> **来源沉淀**：本手册提炼自全栈工程迭代（需求规格驱动 SDD、大象与金鱼双轨审计、多端安全与租户隔离、跨平台发布脚本治理、线上健康实测闭环）以及开源社区最佳实践（包含 MIT 许可的 `mattpocock/skills` `grill-me` / `grill-with-docs` 方法论）。

---

## 一、七阶段端到端执行全景（7-Stage Golden Workflow）

任何非 trivial 任务必须严格按以下 7 个阶段推进，**禁止跳过前哨直接写代码、禁止口头宣称“已完成”**：

```mermaid
flowchart LR
    S0["Stage 0<br/>只读侦察<br/>核实真实环境与活跃资源"] --> S1["Stage 1<br/>grill-me 深度拷问<br/>设计树 + 前沿轮次对齐"]
    S1 --> S2["Stage 2<br/>全网开源与工具侦察<br/>GitHub/插件 + 协议门禁"]
    S2 --> S3["Stage 3<br/>SDD 规格先行<br/>In/Out Scope + TC 用例"]
    S3 --> S4["Stage 4<br/>最小变更实现<br/>安全/租户/并发/跨端底线"]
    S4 --> S5["Stage 5<br/>大象 + 金鱼双轨验证<br/>自动化全绿 + 盲审 + 实机"]
    S5 --> S6["Stage 6<br/>本地浏览器实操/验收<br/>已登录态合规闭环"]
    S6 --> S7["Stage 7<br/>交付退出与上线健康门禁<br/>SHA-256 + 账本 + 实测线上"]
```

---

## 二、分阶段执行标准（Execution Standards）

### Stage 0 · 只读侦察（先确认“真实世界”，再谈修改）
1. **以代码与实时状态为准，不轻信过期文档或旧记忆**：动手前先只读检查仓库路径、`git remote`、当前分支、工作区干净度、依赖锁文件、交接文档与线上健康端点。
2. **区分活跃资源与废弃资源**：显式核对当前生效的账号、Git 组织、主分支、生产域名、部署平台与备份目录，杜绝推错仓库、连错环境或覆盖历史备份。

### Stage 1 · `grill-me` / `grill-with-docs` 任务前深度拷问
> 源自 Matt Pocock [`mattpocock/skills`](https://github.com/mattpocock/skills)（MIT License），已作为本机全局技能安装并融入日常主流程。

1. **何时必须触发**：所有新功能、架构变更、模块重构、外部集成、发布流程改造或存在任何模糊点的需求。
2. **唯一允许跳过的场景**：单点明确微修复（如错别字、单行语法/空指针修复）或用户明确声明“跳过拷问直接执行”。
3. **设计树 + 前沿轮次（Design Tree + Frontier Rounds）**：
   - 把未决项组织成一棵决策树；每轮只抛出**前置条件已确定**的“前沿问题”（`Q1`、`Q2`…），把互相依赖的下游问题留到下一轮。
   - 每个问题必须附带明确推荐方案（`➡️`），且措辞设计成**用户回复“是 / 按推荐来”即可确认**。
   - **查事实是 AI 的职责，做决策才是用户的职责**：代码里、日志里、配置里、公开文档里能查到的客观事实，AI 必须自己先查明，绝不反问用户。
   - 直到前沿清空、所有分支无隐含假设，且**获得用户明确确认**后，才能进入下一阶段。
4. **何时用 `grill-with-docs`**：在真实代码仓库开展变更、需要沉淀跨团队统一语言时使用：
   - 术语一经拍板**实时写入 `GLOSSARY.md`**（只写业务概念定义与边界，**严禁夹带实现细节**）。
   - 架构决策记录（`docs/adr/NNNN-*.md`）严格遵守**三条件门禁**：仅当同时满足「难逆转 + 无上下文会令人困惑 + 有真实取舍」时才创建。

### Stage 2 · 任务前全网开源与工具侦察（Scout-First）
> 对应全局技能 `github-open-source-scout`。**核心原则：先找现成好用的轮子，再决定自己写什么。**

1. **多源主动检索**：编码前并行搜索 GitHub（热门项目 / Release / `awesome-*`）、Agent Marketplace 插件/技能、语言生态包源（npm / PyPI / crates / Maven）与成熟独立软件。
2. **开源协议合规门禁（不可协商）**：

| 协议分类 | 常见许可证 | 合规处理策略 |
| :--- | :--- | :--- |
| **宽松商用友好** | `MIT`, `Apache-2.0`, `BSD-2/3-Clause`, `ISC`, `Unlicense` | ✅ 可集成依赖、复用或二次改造；必须在 `THIRD_PARTY_NOTICES.md` 保留上游版权与协议声明。 |
| **弱传染/库级** | `LGPL`, `MPL-2.0` | ⚠️ 保持独立库边界/动态链接，修改库本身需按协议开源。 |
| **强传染/非商用严控** | `AGPL-3.0`, `GPL-3.0`, `SSPL`, `PolyForm-NC`, `CC BY-NC-*`, `No License` | 🚫 **严禁**合并进闭源或商业产品源码仓库！若用户确需使用，必须以**独立外置目录/独立进程/外置工具**方式解耦运行，并提前向用户披露协议边界。 |
| **商标与素材** | 上游 `brand/`、`logo/`、非授权字体/媒体 | 🚫 即使代码是 MIT，品牌与非授权素材仍不得商业再分发。 |

3. **输出候选决策表 & 安全落地**：
   - 输出 2–4 个主流候选方案的精简对比表（维护活跃度、生态成熟度、协议结论、推荐接入方式）。
   - 能下载直接用的成熟 CLI / 插件 / 桌面工具直接从**官方渠道**下载，校验 `SHA-256` / 压缩包完整性后放入独立工具目录使用，不做脆弱重复封装。

### Stage 3 · 规格驱动开发（SDD Spec as Single Source of Truth）
动手编码前，将对齐结论写入清晰的需求规格（或项目的 `REQUIREMENTS-FORM.md` / `TEST-CASES.md`）：

```markdown
### REQ-XXX：<需求名称>
- **In Scope**：明确本次要交付的能力清单
- **Out Scope**：明确本次不做、留待后续的范围
- **用户路径**：前置条件 -> 用户操作 -> 系统响应 -> 数值/权限上限 -> 失败降级兜底
- **依赖与协议**：新增第三方库/工具及其 License
- **验收用例**：
  - `TC-XXX-01`（正向）：...
  - `TC-XXX-02`（异常/边界）：...
```

### Stage 4 · 最小变更实现与五大工程硬不变量

1. **安全、密钥与隐私红线**
   - **零明文泄漏**：对话、代码、Git 提交、文档、日志、报错栈与截图中绝不出现真实密码、API Key、Token、私钥、Keystore、Cookie 或真实用户隐私数据；文档只写“存放在哪个文件/哪个环境变量”。
   - **Fail-Closed**：生产环境缺少必需的签名/加密/鉴权密钥时直接拒绝启动，禁止静默降级为弱默认密钥。
   - **日志与 URL 脱敏**：输出日志前剥离 `token` / `key` / `auth` / `code` / `secret` / `cookie` / `password`。
   - **高危操作二次确认**：破坏性生产数据库迁移、删除历史备份、修改 DNS、`git push --force` 必须先得用户明示确认。

2. **多租户、数据与并发一致性**
   - **严格作用域隔离**：后端按当前鉴权租户/账号作用域读写；前端本地存储、草稿与离线队列按 `账号 + Profile/空间` 隔离，切号必须同步清理或切换上下文；严禁用生产数据当测试数据。
   - **防过期异步覆盖**：切换账号、页面或会话时，使用 `AbortController` 或请求递增序号作废在途旧请求。
   - **原子读-改-写**：修改 JSON/配置文件/共享状态时按键串行加锁；读取或解析失败时**中止写入**，绝不用空对象覆盖用户原数据。
   - **契约与平台细节对称**：前后端字段名、数组下标（`1..N` vs `0..N-1`）、枚举与错误码完全对称；尊重只读 DOM/媒体属性（如 `HTMLMediaElement.ended` 不可直接赋值）；使用合法 IANA 时区而非硬编码单一时区；互斥资源（音频播放、麦克风、摄像头、串口）切换前显式释放旧句柄。

3. **UI/UX 与跨端品质红线**
   - **诚实的状态反馈**：严禁硬编码“在线/正常”；错误/降级态绝不能使用绿色成功样式伪装；关键指标默认值必须符合领域常识（不能把正常活跃初始值设成 0）。
   - **视口与主题矩阵**：同时核验浅色/深色主题对比度；覆盖桌面与移动端窄屏（`360px`、`390px`、平板宽度），杜绝文字重叠、按钮裁切、浮层互挡与横向滚动条。
   - **体验细节**：移动端触控热区 `>= 44x44px`；拖拽/动画走 GPU `transform: translate3d` 并尊重 `prefers-reduced-motion`；消除弹窗/WebGL/Canvas 首帧闪屏。

4. **最小差异改动**
   - 只动本次 `In Scope` 相关文件，不顺手重排无关代码风格或重构未授权模块。

5. **Windows / PowerShell 5.1 与跨平台脚本纪律**
   - PowerShell 5.1 严禁混用 `&&` 链式符（改用 `;` 或换行并显式判断 `$LASTEXITCODE`）。
   - 调用 `git` / `node` / `python` 等会把正常进度写入 `stderr` 的原生 CLI 时，局部设置 `$ErrorActionPreference = 'Continue'`，依据 `$LASTEXITCODE` 判断成败而非误报 `NativeCommandError`。
   - 含中文的 `.ps1` 保存为 **UTF-8 with BOM**，交付前必须通过 PowerShell Parser AST 语法解析校验；含特殊字符的构建参数必须加引号；网络脚本兼顾直连与代理并校验 HTTP 状态码与产物完整性。

### Stage 5 · 大象与金鱼双轨验证（Elephant & Goldfish Gates）

| 轨道 | 定位 | 必须执行的硬校验 |
| :--- | :--- | :--- |
| **大象（Elephant）**<br/>长效记忆 + 自动化门禁 | 防止回归、固化契约、留下可复现证据 | 1. Linter / Typecheck 0 Error<br/>2. 单元 + 集成 + 新增回归测试全绿（**严禁删减/放宽旧断言来凑绿**）<br/>3. 前后端路由/API 契约对齐检查<br/>4. 生产构建/打包成功（含包体/安全/CSP 检查）<br/>5. 项目内置 SDD/合规校验脚本全过 |
| **金鱼（Goldfish）**<br/>零预设盲审 + 实机体验 | 跳出开发者盲区，按新用户与攻击者视角挑刺 | 1. **实现细节盲审**：核查是否真按规格落盘，有无死代码、假数据、未接通回调、吞异常<br/>2. **安全与架构盲审**：核查越权、串号、竞态、句柄泄漏、依赖协议风险<br/>3. **极简与可维护性盲审**：去掉多余抽象与临时文件<br/>4. **真实界面与视口实测**：在真实浏览器（含 `390x844` 窄屏）或真机实操并截图核验，不可仅靠单测宣称可用 |

### Stage 6 · 用户本地浏览器登录态合规执行 SOP
> 对应全局技能 `logged-in-browser-ops`。

1. **优先选用正确工具**：
   - 需要复用用户桌面 Chrome 的持久登录态、排查 Network/Console/性能/无障碍 -> **`chrome-devtools-plugin`（Chrome DevTools MCP）**。
   - 需要交互式网页操作、JS 渲染页面浏览、本地 `localhost:PORT` 视觉 QA -> **Antigravity 内置 `browser` 子代理**（复核 `BROWSER_HOST_FACTS` 验证真实访问源与最新截图）。
2. **标准 5 步操作闭环**：`复用/打开标签页 -> 等待页面就绪 -> 快照/DOM 定位 -> 最小必要交互（高危按钮先确认） -> 截图与状态取证`。
3. **不可逾越的合规护栏**：
   - 严禁读取、导出、落盘或打印浏览器 Cookie、本地密码库或明文会话 Token。
   - 严禁求解、点击绕过或自动通过 **CAPTCHA / 人机验证 / 2FA / 登录墙 / 权限控制 / 支付页**。
   - 遇到登录、扫码、验证码或付款确认页，**立即暂停并告知用户停在何处**，保留同一会话/标签页待用户在可见窗口亲自操作完成后继续恢复。

### Stage 7 · 产物完整性、多备份与上线后实时健康门禁
1. **四处一致（Artifact Parity）**：发布包/安装包的版本号、字节大小、`SHA-256` 必须在「二进制文件 / Release 清单 / 下载页 / 跳转或配置」四处完全一致。
2. **文档与备份同步**：同步更新需求更新表、变更日志、交接摘要与镜像/本地备份（仅在用户明确要求时推送远端）。
3. **上线后实时健康门禁（Push ≠ Live）**：
   - 代码推上 Git 或打完 Release **不等于线上已更新**。
   - 必须实测线上生产地址：校验实时版本/commit/`versionCode` 确实前进、TLS 证书有效、核心接口与静态资源 HTTP 200。
   - 若某云平台（如 CDN / Vercel / Render）卡在旧版本，必须如实标出未更新的平台、当前线上版本号、根因及明确修复步骤。

---

## 三、9 项交付退出门禁表（Delivery Exit Gate）

每次向用户宣布“任务完成”前，逐项自检；任何未完成项必须如实标为**受阻/待办**：

| # | 门禁项 | 达标标准 |
| :-: | :--- | :--- |
| 1 | **需求对齐** | 已完成 `grill-me` 拷问确认，代码改动 100% 落在 `In Scope` 内 |
| 2 | **开源与协议** | 已做 GitHub/生态侦察，复用组件均符合许可证要求并登记 `THIRD_PARTY_NOTICES.md` |
| 3 | **自动化全绿** | Lint、Typecheck、测试套件、生产构建、契约/SDD 脚本均在最终状态实跑通过 |
| 4 | **金鱼盲审与实测** | 已完成清零视角审查；UI 改动已在真实浏览器/窄屏或真机验证并留图 |
| 5 | **安全无泄漏** | 复核 `git diff`：零明文密钥、零隐私数据、零无关文件污染、零临时垃圾文件 |
| 6 | **产物四处一致** | 若涉及构建/安装包，版本号、大小与 `SHA-256` 在所有清单/页面/文件间一致 |
| 7 | **文档与交接** | 需求表、变更记录、术语/ADR（如需）与运维脚本已同步更新 |
| 8 | **版本控制与备份** | Git 工作区干净、提交清晰、本地/镜像备份已同步 |
| 9 | **上线后实时健康** | 若涉及发布上线，已实测线上真实版本前进且关键端点全绿（未生效处已明示） |

---

## 四、如何快速套用到其他软件、其他项目或其他人的电脑

### 方式 A：Antigravity 本机全局生效（已为你安装好）
已安装全局插件至：
`C:\Users\24580\.gemini\config\plugins\universal-engineering-kit\`

包含：
- `rules/AGENTS.md`（全局常驻，打开任意工作区自动生效）
- `skills/grill-me/SKILL.md`（Matt Pocock MIT 设计树深度拷问）
- `skills/grill-with-docs/SKILL.md`（拷问 + `GLOSSARY.md` + 三条件 `docs/adr/`）
- `skills/github-open-source-scout/SKILL.md`（任务前 GitHub / Marketplace 开源侦察与协议门禁）
- `skills/logged-in-browser-ops/SKILL.md`（本地已登录浏览器合规执行 SOP）

**发给别人复用**：直接把整个 `universal-engineering-kit/` 文件夹复制给对方，放到对方电脑的 `~/.gemini/config/plugins/universal-engineering-kit/` 下即可自动启用。

### 方式 B：套用到任意仓库或其它 AI 工具（Cursor / Claude Code / Codex / Gemini CLI）
将下方极简模板复制为目标仓库根目录的 `AGENTS.md`（或 `CLAUDE.md` / `.cursorrules`）：

```markdown
# Project AI Engineering Standards

1. **Read-Only Recon First**: Inspect git remotes, active branches, docs, and live state before editing anything.
2. **Grill Before Coding**: For any new feature, refactor, or ambiguous request, interview the user in numbered frontier rounds (`Q1` + recommended answer `->` phrased so "yes" accepts). Research facts yourself; wait for explicit confirmation before writing code.
3. **Scout Open Source First**: Before building custom code, search GitHub/registries for mature libraries/tools. Enforce license gate (`MIT`/`Apache-2.0`/`BSD` reusable with notices; `AGPL`/`GPL`/`PolyForm-NC` strictly isolated outside commercial repos).
4. **SDD Spec First**: Define `In Scope`, `Out Scope`, user flows, failure fallbacks, and executable `TC-*` test cases before coding.
5. **Engineering Invariants**: Zero plaintext secrets/PII; fail-closed auth/config; strict tenant/cache isolation; cancel stale async requests; atomic read-modify-write; honest UI status; mobile + dark/light viewport verification; minimal diff.
6. **Authorized Browser Ops**: Use persistent Chrome DevTools MCP or browser agent for authenticated web apps/visual QA. Never exfiltrate cookies/passwords; never bypass CAPTCHA, 2FA, login walls, or payment gates — pause for user action.
7. **Elephant & Goldfish Delivery Gate**: Never claim done without passing lint/tests/build/contract checks (never weaken assertions), fresh-context adversarial audit, real-viewport visual check, clean diff, synced docs, and post-deploy live health verification (push != live).
```

---

## 五、开源署名与参考
- `grill-me` / `grilling` / `grill-with-docs` / `domain-modeling` 方法论改编自 [mattpocock/skills](https://github.com/mattpocock/skills)（MIT License, Copyright (c) 2026 Matt Pocock）。
