# AI 工程全流程优化、自我检验与通用规则总纲（v2.0）

> **版本**：`v2.0`（2026-11-29 实证自检升级版）
> **适用对象**：任意软件工程（Web / Backend / Mobile / Desktop / CLI / AI App / 知识库工程）、任意团队与任意 AI 编程代理（Antigravity / Cursor / Claude Code / Codex / Gemini CLI）。
> **本机全局落地**：已同步固化至全局插件 `universal-engineering-kit v1.1.0`（`C:\Users\24580\.gemini\config\plugins\universal-engineering-kit\`），并配套一键自检脚本 `tools/verify-kit.ps1`。

---

## 一、全流程自我检验审计报告（Self-Inspection Findings）

在 `v1.0` 规则落地后，我们对真实多仓库开发、桌面软件控制、跨插件协作与知识库维护做了对抗式自检，定位并修复了 **6 个核心短板**：

| 序号 | 自检发现的真实短板 | 根因与风险 | v2.0 升级解法 |
| :-: | :--- | :--- | :--- |
| 1 | **桌面软件控制盲区** | `v1.0` Stage 6 仅覆盖浏览器（Chrome DevTools / `browser`），对本机桌面软件（Obsidian、剪映、QQ、Electron 应用）缺少标准控制闭环 | 升级为 **Stage 6A（浏览器）+ Stage 6B（桌面软件）**，引入开源 `vercel-labs/agent-desktop`（Apache-2.0）并编写 `desktop-app-control` 技能 |
| 2 | **外置工具“必须接 API Key”误区** | 容易下意识向用户索要 DeepSeek/OpenAI API Key 驱动外部代理框架，徒增费用与密钥泄露风险 | 确立 **“宿主 AI 直驱优先（Zero Extra API Key First）”** 原则：优先选用无内置模型的 CLI/MCP 执行层（如 `agent-desktop`、`chrome-devtools`），由当前宿主 AI 直接充当大脑 |
| 3 | **会话知识易腐烂，未形成活文档闭环** | 高强度长会话（如 19 个迭代 + 34 项全栈修复）结束后，结论散落聊天框，知识库仍停留在旧日期 | 在 Stage 7 强制纳入 **“知识库活文档闭环”**：同步更新 Obsidian 专题层、索引总览与变更记录，遵循无重名分叉、单篇 `≤400 行`、`[[双链]]`、零明文凭据 |
| 4 | **并行会话与跨插件冲突隐患** | ① 同一台机器可能并存多套全局插件（如 `universal-engineering-kit` 与 `thesis-delivery-studio` 均含 `grill-me`）；② 同一本地仓库/Obsidian 库可能存在并行会话刚写入的改动 | ① Stage 0 强化“实盘先查”，绝不制造重名目录或覆盖他人成果；② 合并吸收 `dev-delivery-standards` 的改前备份、离线 Vendor、`cmd /c npx.cmd`、`.bat` GBK、300 DPI 代码出图规则；③ 自检脚本主动报告跨插件同名技能 |
| 5 | **规则本身缺少自动化验证** | 只检查业务代码却未检查规则插件自身（可能突破 24KB 上限、YAML frontmatter 损坏、误写密钥或漏注册） | 编写并实跑 `tools/verify-kit.ps1`，把插件自身也纳入“大象外部裁判”自动化门禁 |
| 6 | **PowerShell 与 Windows 桌面操作细节缺口** | PowerShell 裸写 `@ref` 会被当 splatting 吃掉参数；最小化窗口无法操作；Electron 应用快照超时易误判为空树 | 将 `agent-desktop skills get platform`（Windows）的实测防坑全部固化进 `desktop-app-control` 技能与工程硬不变量 |

---

## 二、八阶段端到端标准主流程（8-Stage Golden Workflow）

```mermaid
flowchart LR
    S0["Stage 0 只读侦察<br/>查真实现场/活跃资源/并行改动"] --> S1["Stage 1 grill-me 拷问<br/>设计树 + 前沿轮次对齐"]
    S1 --> S2["Stage 2 全网开源侦察<br/>GitHub/插件 + 协议门禁 + 免API优先"]
    S2 --> S3["Stage 3 SDD 规格先行<br/>In/Out Scope + 交互路径 + TC用例"]
    S3 --> S4["Stage 4 最小变更实现<br/>安全/备份/租户/并发/跨端底线"]
    S4 --> S5["Stage 5 大象+金鱼外部裁判<br/>自动化全绿 + 零预设盲审"]
    S5 --> S6["Stage 6 本机双端实操验收<br/>6A 已登录浏览器 · 6B agent-desktop"]
    S6 --> S7["Stage 7 交付闭环与线上健康<br/>SHA-256 + 知识库反哺 + 实测线上"]
```

### Stage 0 · 只读侦察（Read-Only Recon）
- **实盘优先**：动手前必查目标目录、`git status` / `git remote` / 分支、现有规范（如 `AGENTS.md`、Obsidian `建库规范.md`）、已运行进程与线上健康端点。
- **防误操作与防重名**：核清活跃账号 vs 停用账号、主开发仓 vs 旧副本目录、是否已有并行会话新建了同名目录——有则审查合并增强，绝不制造重复分叉。

### Stage 1 · `grill-me` / `grill-with-docs` 前置深度拷问
- **触发边界**：所有新功能、重构、架构调整、外部工具集成、知识库结构改动或存在模糊点的需求；仅单行明确微修复或用户明示“跳过拷问”可豁免。
- **设计树 + 前沿轮次**：每轮只问前置条件已确定的问题，格式固定为 `❓ **Q1** - **标题**: ...` + `➡️ 推荐答案`，措辞让用户回“是”即可全盘采纳。
- **事实归 AI，决策归用户**：代码、配置、磁盘、日志、GitHub 能查到的客观事实一律 AI 自己查，只把产品取舍、范围与风险偏好交给用户拍板；未获确认前不动业务代码。
- **领域沉淀（`grill-with-docs`）**：术语拍板即刻写入 `GLOSSARY.md`（零实现细节）；ADR 严格遵守「难逆转 + 无上下文困惑 + 真实取舍」三门禁。

### Stage 2 · 全网开源侦察、协议门禁与“宿主 AI 直驱优先”
1. **Scout-First**：编码前检索 GitHub、Agent Marketplace、npm/PyPI/crates 与成熟独立软件，输出 2–4 个候选方案的精简对比表。
2. **开源协议门禁**：
   - ✅ **可安全集成**：`MIT`、`Apache-2.0`、`BSD-2/3-Clause`、`ISC`（保留署名到 `THIRD_PARTY_NOTICES.md`）。
   - ⚠️ **弱传染库级**：`LGPL`、`MPL-2.0`（维持独立动态链接/库边界）。
   - 🚫 **高传染/非商用严禁入主仓**：`AGPL`、`GPL`、`SSPL`、`PolyForm-NC`、`CC BY-NC-*`、`No License` —— 仅可独立外置目录/进程隔离使用并披露边界。
   - 🚫 **品牌与非授权素材排除**：即使代码为 MIT，上游商标/Logo/商业字体与音视频素材不得商用再分发。
3. **宿主 AI 直驱优先（Zero Extra API Key First）**：
   - 外部工具能用无内置模型的 CLI / MCP / 无障碍树执行层（由当前 AI 直接驱动），就绝不装重型外部代理框架或索要用户额外 LLM API Key。
   - 示例：`vercel-labs/agent-desktop`（Apache-2.0，27k+★）自身不含模型，Antigravity 直接驱动即可零成本操控本机软件。
4. **官方源校验**：仅从官方仓库/包源安装，下载二进制必须核验 `SHA-256` 与实际命令状态。

### Stage 3 · SDD 规格先行（Single Source of Truth）
- 动代码前沉淀可执行契约：`In Scope`、`Out Scope`、`前置条件 -> 用户操作 -> 系统响应 -> 上限约束 -> 失败降级兜底`、以及至少 1 条正向 + 1 条异常 `TC-*` 验收用例。
- 拒绝模糊形容词（如“更快/更好看”），必须写成可判定条件（如 `0ms L0 首帧`、`44x44px 热区`、`33/33 PASS`）。

### Stage 4 · 最小变更实现与工程硬不变量

| 维度 | 硬不变量（违背即判不合格） |
| :--- | :--- |
| **1. 安全、密钥与隐私** | 零明文密码/API Key/Token/Keystore/Cookie/PII 进对话、代码、Git、知识库、日志或截图；生产缺关键密钥 **Fail-Closed**；日志剥离 `token/key/auth/code/secret/cookie/password`；破坏性 DB 迁移、删备份、改 DNS、`git push --force` 需二次确认。 |
| **2. 改前备份与零幻觉** | 改动核心老源码/全局配置/现有数据包前确保有备份或干净 Git 快照；只陈述工具亲眼观测到的事实，严禁编造路径、指标、符号或测试结论。 |
| **3. 多租户与并发状态** | 后端按鉴权作用域读写，前端缓存按 `账号 + Profile` 隔离；禁用生产数据当测试数据；切号/切页 `AbortController` 取消或作废过时异步响应；JSON/配置读-改-写串行加锁且解析失败**中止写入**。 |
| **4. 契约与平台对称** | 前后端字段、索引（`1..N` vs `0..N-1`）、枚举、错误码完全对称；尊重只读 Web/DOM 属性（如 `HTMLMediaElement.ended`）；使用合法 IANA 时区；互斥音频/麦/镜头句柄先释放再切换。 |
| **5. UI/UX 与图表离线化** | 严禁硬编码“在线/正常”或把报错染成成功绿；默认值符合常识；覆盖深/浅主题及 `360px`/`390px`/桌面视口；触控热区 `>=44x44px`；尊重 `prefers-reduced-motion`；消除首帧闪屏；关键前端库优先离线 Vendor；中文/数值架构图与统计图一律用代码（Mermaid / Python `300 DPI`）生成，禁用 AI 生图。 |
| **6. 最小差异与 Windows 防坑** | 不改无关文件与非本任务脏文件；PowerShell 5.1 禁用 `&&`、原生 CLI 局部 `$ErrorActionPreference='Continue'` + 查 `$LASTEXITCODE`；含中文 `.ps1` 用 **UTF-8 with BOM** + AST 校验；含中文 `.bat` 用 `gbk` 无 BOM；受 ExecutionPolicy 拦截时用 `cmd /c npm.cmd` / `cmd /c npx.cmd`；PowerShell 传 `agent-desktop` 引用加单引号 `'@snap:eN'`。 |

### Stage 5 · 大象与金鱼双轨外部裁判验证
- **大象（Elephant · 外部自动化裁判）**：实跑 Lint/Typecheck（0 Error）、单测/集成/回归测试（**严禁删减或放宽旧断言**）、前后端契约对齐、生产构建、SDD/插件自检脚本，全部核对真实进程退出码。
- **金鱼（Goldfish · 零预设对抗盲审）**：切换清零上下文（或派发独立子代理）逐项审视实现真实性（死代码/假数据/未接通回调/吞异常）、安全/租户/协议风险与过度设计；评审对象冻结后审查，并留存可复现证据。

### Stage 6 · 本机双端协同实操与视觉验收

#### Stage 6A · 已登录浏览器（`logged-in-browser-ops`）
- 优先使用 `chrome-devtools-plugin`（复用本机 Chrome 持久登录态 + 控制台/网络/性能检查）或内置 `browser` 子代理（交互与多视口视觉 QA）。
- 闭环：`复用/打开标签页 -> 等待就绪 -> 快照定位 -> 最小必要交互 -> 截图与控制台取证`。

#### Stage 6B · 本机桌面软件控制（`desktop-app-control` · `agent-desktop`）
- 优先使用 **`vercel-labs/agent-desktop`**（Windows UIA / macOS AX / Linux AT-SPI 无障碍树），对 Obsidian/VS Code 等软件采用**「文件系统原子写入 + URI/CLI 精准定位 + `agent-desktop` 拉起/快照/截图实证」**组合拳。
- Windows 关键守则：
  1. PowerShell 引用必须单引号包裹：`'@s8f3k2p9:e1'`；
  2. 最小化窗口先 `restore --app <image>` 再快照，不乱用 `focus-window` 抢前台；
  3. Electron/Chromium 应用传 `--timeout-ms 15000`，用 `--skeleton` 建骨架再 `--root` 下钻；
  4. 仅在 `disposition.retry === "safe"`（`not_delivered`）时重试；
  5. `type`/`focus`/双击等需 `--headed`，仅在用户授权时使用。

#### 双端绝对合规护栏
- 严禁导出/打印浏览器 Cookie、密码或将无关桌面隐私内容写入公共日志/仓库/聊天。
- 严禁求解或绕过 **CAPTCHA/人机验证、2FA、登录墙、UAC 提权/系统权限弹窗、安装拦截或支付页**；遇阻立刻暂停并保留现场，由用户本人完成后续接。

### Stage 7 · 产物一致性、知识库活文档闭环与线上实时健康门禁
1. **产物四处一致**：涉及安装包/发布物时，版本号、字节大小、`SHA-256` 在二进制、清单、下载页与配置四处完全一致。
2. **知识库活文档沉淀**：重要架构变更、SDD 规格、踩坑防复发与交接状态同步沉淀至本地 Obsidian 知识库（遵守目标库建库规范：frontmatter 完整、单篇 `≤400 行`、`[[双链]]` 0 断链、无重复目录、零明文凭据）。
3. **上线后实时健康门禁（Push ≠ Live）**：推送 Git 或打完 Release 不等于上线成功；必须实测线上生产地址，验证版本/`versionCode` 真实前进、TLS 正常、关键资源 HTTP 200；若某平台卡在旧版必须如实标出未生效平台、当前线上版本与修复路径。

---

## 三、10 项交付退出门禁表（Definition of Done）

向用户宣告“完成”前逐条核验，任意未达标项须如实标为**受阻/待办**：

| # | 门禁项 | 硬性验收标准 |
| :-: | :--- | :--- |
| 1 | **需求对齐** | 完成 `grill-me` 确认，实际改动 100% 落在 `In Scope` 内 |
| 2 | **开源与直驱** | 完成 GitHub/生态侦察与许可证合规登记，宿主直驱免不必要外置 API |
| 3 | **自动化全绿** | Lint、测试、构建、契约/SDD/插件自检脚本在最后一次编辑后实跑退出码 `0` |
| 4 | **金鱼与实图验收** | 完成零预设盲审；UI、桌面软件或导出文档已真实运行并目视截图核验 |
| 5 | **安全与仓库清洁** | `git diff` 零明文密钥/PII、零误改无关脏文件、零残留临时垃圾 |
| 6 | **产物四处一致** | 若涉及构建发布物，版本号、大小与 `SHA-256` 在四处完全一致 |
| 7 | **知识库活文档** | 需求表、变更日志、交接摘要与 Obsidian 知识库同步更新，0 断链 0 重名 |
| 8 | **版本控制与备份** | Git 提交清晰、工作区干净、本地/镜像备份已同步（仅按要求推远端） |
| 9 | **线上实时健康** | 若涉及上线发布，实测线上真实版本前进且核心端点 HTTP 200 |
| 10 | **可复现交接** | 汇报真实命令结果、全量可点击 `file:///` 链接、启动方式与剩余已知限制 |

---

## 四、跨项目 / 跨机器一键复用模板

### 1. Antigravity 全局复用
直接复制整个目录 `C:\Users\24580\.gemini\config\plugins\universal-engineering-kit\` 到目标电脑的 `~/.gemini/config/plugins/universal-engineering-kit/`，然后运行一次：
```powershell
powershell -ExecutionPolicy Bypass -File ~/.gemini/config/plugins/universal-engineering-kit/tools/verify-kit.ps1
```

### 2. Cursor / Claude Code / Codex / Gemini CLI 极简项目 `AGENTS.md` 模板
```markdown
# Universal AI Engineering Standards (v2.0)

1. **Stage 0 Recon**: Inspect real disk state, git remotes/status, active vs deprecated accounts, and existing docs/vaults before editing anything.
2. **Stage 1 Grill First**: For any new feature, refactor, or ambiguous task, run numbered frontier rounds (`Q1` + recommended `->` phrased so "yes" accepts). Research objective facts yourself; wait for explicit confirmation before coding.
3. **Stage 2 Scout & Host-First**: Search GitHub/registries first. Enforce License Gate (`MIT`/`Apache-2.0`/`BSD` with notices; isolate `AGPL`/`GPL`/`PolyForm-NC` strictly outside commercial repos). Prefer zero-extra-API CLI/MCP tools driven directly by the host AI (e.g., `vercel-labs/agent-desktop`).
4. **Stage 3 SDD Spec**: Lock `In Scope`, `Out Scope`, user flows, failure fallbacks, and executable `TC-*` cases before writing code.
5. **Stage 4 Invariants**: Zero plaintext secrets/PII; fail-closed auth; backup before risky edits; strict tenant/cache isolation; cancel stale async requests; atomic read-modify-write; honest UI states; dark/light + mobile viewports; PowerShell 5.1 discipline (no `&&`, quote `'@ref'`, UTF-8 BOM for Chinese `.ps1`).
6. **Stage 5 Elephant & Goldfish**: Pass real automated lint/tests/build/compliance gates (never weaken assertions) + fresh-context adversarial audit.
7. **Stage 6 Dual Local Control**: Use persistent Chrome DevTools MCP / browser agent for web UIs, and `agent-desktop` (OS accessibility tree) for native desktop apps. Never exfiltrate cookies/secrets or bypass CAPTCHA/2FA/UAC/login/payment walls.
8. **Stage 7 Living Docs & Live Health**: Sync Obsidian/project docs with zero dead links/duplicates, verify artifact SHA-256 parity, and confirm live production health after deploy (push != live).
```
