# DengTa（灯塔）AI Agent 工程架构治理总册（阶段 1–6）

> **文档状态**：自主长任务治理蓝本（`v2.0`，2026-11-30，已完成第一轮双金鱼盲审 6 项 P0 + 8 项 P1 全量闭环修复）  
> **适用对象**：`dengtahome.com`（后端 `_refs/backend-prod`、前端 `_refs/frontend-gh`、SDD 体系 `dengta-home/docs/sdd/`），同时设计为**跨项目可复用的标准模板**。  
> **阶段 0 确认默认值声明 `[默认采纳待复核]`**：本长任务基于阶段 0 推荐方案先行落地可开关、可一键回滚的防护层（安全 > 稳定 > 降本；外卖加购前/工作区写删/网易云改歌单/小红书与写型 MCP 均纳入**带外人工审批确认门禁**；视觉与专家乐评采用诚实降级；紧凑记忆胶囊采用平衡档保留情感锚点；单轮输入软上限 12,000 tokens；生产未配置 `SIDE_EFFECT_CONFIRM_SECRET`（≥32位）时统一写确认门禁安全默认关闭以免静默阻断上线，但**自动付款/绕过验证硬禁令与旧版工作区确认仍始终强制生效**）。你回来后可对任意开关按偏好微调。  
> **开源协议洁净室声明**：紧凑记忆胶囊（`CompactMemoryCapsule` / `CMC`，后端模块 `memory-fras-compiler.js`）在理念层借鉴了 `aoci-spec/aoci-code` 的单行索引与分层压缩思想；上游采用 **`FSL-1.1-MIT` 非竞争源码可用协议**，因此 DengTa **零复制、零引入上游代码**，100% 洁净室自研面向个人陪伴记忆的独立实现（详见 `backend-prod/THIRD_PARTY_NOTICES.md`）。  
> **硬约束声明**：绝不设计任何绕过上游内容安全审核、保存被拦截内容、伪造登录态、自动支付、绕过平台风控的方案；所有外部副作用工具必须经带外人工确认点（**严禁在模型工具返回体里透传签名 `confirmation_token`**）；登录态失效一律立即中止并提示，零自动重试；所有改动必须可验收、可回滚。

---

## 阶段 1：多 Agent 分工与协作规则

### 现状 / 目标 / 规则 / 验收标准 / 风险 / 未验证项
- **现状**：`server.js`（8,554 行）单点承担意图拆解、工具执行、结果校验与状态落库；任务锁仅存在单轮内存闭包（`takeout-tool.js`）或单进程 `keyed-lock.js`；部分写工具仅信大模型自传布尔 `confirm: true`。
- **目标**：在不盲目拆成多微服务的的前提下，先在模块化服务层建立**5 大逻辑角色边界 + 统一资源任务锁 + 状态机 + 冲突裁决树 + 服务端签名人工接管网关**。
- **规则**：职责严格单向隔离——规划者不执行、执行者不越权、监控者不篡改业务内容、验收者只判不改、记忆管理者独占记忆写口；涉及价值冲突与外部副作用一律移交人工。
- **验收标准**：通过 `backend-prod/test/agent-governance-suite.test.js`（`npm run test:governance`）与 50 题双轨分层评测集（A 轨 35 题真实 A/B + B 轨 15 题新增能力）验证：① 越权调用/自传 `confirm: true`/同长内容 SHA-256 篡改/带前缀驼峰写型 MCP 拦截率 100%；② 写操作被拒时绝不向模型透传 `confirmation_token`（只返回带外 `pending_id` + 预览卡，由人工经 `GET /api/v2/agent-governance/pending` + `POST /api/v2/agent-governance/confirm-preview` 审批签发）；③ 跨轮次并发写同一资源重复写入率 0%，且 `POST /api/v2/takeout/:id/cancel` 与 `POST /api/v2/agent-governance/unlock` 可手动解除超时卡死锁；④ 登录失效后重试次数恒为 0。
- **风险**：确认门禁增加 1 次点击交互；任务锁租约若设置过长，在异常崩溃后可能短暂阻塞用户重试（通过租约 TTL 60–180s + 用户手动解锁/取消按钮缓解）。
- **未验证项**：多实例水平扩容场景下的跨进程分布锁压测（当前 Render 为单实例，**`未验证/需人工确认`**）。

### 1.1 五大角色边界表

| 角色 | 唯一职责 | 严格禁止事项 | 输入 | 输出 | 代码落点（模块） |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Planner（规划者）** | 拆解多步任务、判定所需工具、标注哪些步骤涉及外部副作用或需人工确认 | **禁止直接调用任何外部工具、禁止写数据库、禁止越过确认点** | 用户问题、当前状态摘要、可用工具目录 | 结构化 `TaskPlan`（步骤列表、依赖、副作用标记） | `triage-router.js` + `schema-contract-guard.js` |
| **Executor（执行者）** | 只执行被明确分派的单个子任务，持有合法任务锁与确认令牌后发起调用 | **禁止自行扩权、禁止擅自放宽预算/份数、禁止对非可重试错误死循环** | 单个子任务指令、锁句柄、确认令牌（写操作必带） | 标准化 `ToolResult`（`ok`, `code`, `data`, `error_layer`） | `takeout-tool.js` / `side-effect-guard.js` / 各工具执行器 |
| **Supervisor（监控/裁决者）** | 监控步骤超时/心跳/重试次数；依据错误层决定有限重试、切换降级或升级人工接管 | **禁止修改用户原始意图、禁止替用户点击确认或自动绕过登录失效** | `TaskState`、错误码、`error_layer`、重试计数 | 裁决指令（`CONTINUE` / `RETRY` / `DEGRADE` / `HUMAN_TAKEOVER` / `ABORT`） | `agent-task-lock.js` + `side-effect-guard.js` + `agent-audit-logger.js` |
| **Reviewer（验收者）** | 对最终输出与关键中间结构做 4 层 Schema + 业务规则验收，打标通过/打回 | **只做只读验收，禁止直接修改代码或替模型改写业务事实** | 待验收输出、契约 Schema、规则集 | `ReviewVerdict`（`pass`, `layer_failed`, `compact_feedback`） | `schema-contract-guard.js` + `scripts/run-agent-eval.js` |
| **Memory Manager（记忆管理者）** | 独占管理短期任务态、长期偏好 FRAS 压缩、多源去重 Rerank 与冲突标脏 | **禁止污染 `<file path="agents.md">` 稳定前缀、禁止静默覆盖锁定偏好** | 对话增量、多源记忆候选、Token 预算 | 稳定目录层 + Top-K 动态 FRAS 块 + 冲突待确认清单 | `memory-fras-compiler.js` + `memory-budget.js` + `context-budget.js` |

### 1.2 资源任务锁清单（唯一键、防重与用户提示）

| 受保护资源 | 唯一锁键设计 | 默认租约 TTL | 防重复写入机制 | 锁冲突时用户看到的明确中文提示 |
| :--- | :--- | :-: | :--- | :--- |
| **外卖加购/下单流** | `lock:v1:{userId}:{companionId}:takeout_order:active` | `180s`（带 30s 心跳） | 同一用户+伴侣同一时刻仅允许 1 个活跃下单任务；数据库 `idempotency_key` 兜底 | 「你有一笔正在进行中的外卖点餐任务（编号 `{taskId}`），为防止重复加购，请先查看或取消当前任务后再发起新的点餐。」 |
| **外部平台登录态更新** | `lock:v1:{userId}:auth_session:{provider}` | `120s` | 登录检测/扫码回写串行化，检测过期即立停并释放锁 | 「当前正在核对或更新 {provider} 登录状态，请稍等片刻或前往登录页完成确认。」 |
| **云端工作区文件写/删** | `lock:v1:{userId}:workspace:{normalizedPath}` | `60s` | 同一路径写/删互斥 + HMAC 一次性确认令牌防重放 | 「文件 `{path}` 正在执行写入或删除操作，请稍后再试，避免内容被覆盖。」 |
| **网易云歌单/喜欢修改** | `lock:v1:{userId}:{companionId}:music_write:{targetId}` | `60s` | 同一歌单写操作串行 + 确认令牌一次性核销 | 「歌单正在同步修改中，请稍候片刻再操作，避免重复添加曲目。」 |
| **核心偏好/锁定记忆覆写** | `lock:v1:{userId}:{companionId}:memory_pref:{topicKey}` | `60s` | 乐观锁版本号（`version`）+ 冲突时挂起待用户确认 | 「这条核心偏好正在更新确认中，请先确认保留旧偏好还是切换为新偏好。」 |
| **写型外部 MCP 工具** | `lock:v1:{userId}:{companionId}:mcp_write:{connId}:{tool}` | `90s` | 写型 MCP 强制串行 + 一次性确认令牌 | 「外部插件 `{tool}` 正在执行写入操作，为防止重复提交已暂停并发请求。」 |

### 1.3 任务状态同步字段规范

```json
{
  "task_id": "tsk-20261129-a1b2c3d4",
  "scope_key": "u:<userId>:c:<companionId>",
  "resource_key": "lock:v1:...:takeout_order:active",
  "status": "pending | running | awaiting_human | degraded | succeeded | failed | cancelled | halted_auth",
  "version": 3,
  "owner_role": "executor",
  "lease_expires_at": "2026-11-29T12:03:00.000Z",
  "heartbeat_at": "2026-11-29T12:00:30.000Z",
  "timeout_ms": 120000,
  "retry_count": 0,
  "max_retries": 2,
  "failure_code": null,
  "human_takeover_reason": null
}
```
- **版本号更新**：每次状态迁移必须验证 `expectedVersion === current.version` 才允许 `version + 1`（CAS 乐观锁）。
- **心跳与过期接管**：长任务每 `30s` 续租一次；超过 `lease_expires_at` 视为僵尸锁，允许自动转入 `failed(TASK_LEASE_EXPIRED)` 并提示用户核对原现场后重起，**绝不自动重试带副作用动作**。

### 1.4 冲突裁决策略表

| 冲突类型 | 判定规则 | 裁决动作 | 示例 |
| :--- | :--- | :--- | :--- |
| **事实分歧** | 模型记忆/推断 vs 真实数据源不一致 | **一律回真实数据源为准** | 伴侣记忆以为“菜价 20 元”但菜单实价 38 元 → 以真实菜单 38 元为准并触发超预算拦截 |
| **证据分歧** | 多条来源互相矛盾 | **按证据强度排序**：用户本轮显式指令 > 已确认锁定记忆 > 系统实测回执 > 历史抽取记忆 > 模型推测 | 历史记忆说“爱吃辣”，用户本轮说“胃痛不要辣” → 本轮指令胜出，并标脏旧偏好 |
| **目标分歧** | 多个产品目标冲突（如省 Token vs 保核心忌口） | **按固定权重矩阵裁决**：安全合规(100) > 事实准确(80) > 情感/承诺保真(60) > 成本/速度(40) | 触发 12k 压缩时宁可截掉闲聊，也绝不压掉忌口与未完成订单态 |
| **无法裁决** | 同级别证据直接矛盾且无本轮用户输入 | **升级 Supervisor 挂起并生成对比选项交用户仲裁** | 两套记忆库同日记录不同地址 → 不猜测，直接向用户展示两项请用户二选一 |
| **价值冲突 / 外部副作用** | 涉及金钱、删改文件、对外发声、平台合规边界 | **一律人工接管（零例外）** | 外卖加购/付款、删 `agents.md`、小红书评论、上游内容合规限制 |

### 1.5 强制人工接管与确认清单

1. 外卖 `action=order` 加入购物车前（展示店名、商品名、数量、实价、备注）与最终平台付款；
2. 云端工作区覆写已有文件（`workspace_write` overwrite）或删除文件（`workspace_delete`）；
3. 网易云音乐新建歌单、增删歌单歌曲、修改红心喜欢（`cloud_music_*` 写操作）；
4. 小红书 / X（Twitter）全部写操作（点赞、评论、回复、关注、发帖）；
5. 第三方 MCP 中判定为写/破坏性的工具调用；
6. 覆盖或删除已锁定的用户核心偏好/忌口记忆；
7. 任意外部平台登录态失效、需要扫码、2FA 或人机验证（**立即中止并弹窗，严禁自动重试或绕过**）；
8. 涉及上游模型安全政策拒答或敏感内容边界时（透明告知服务商限制，不做绕过）。

---

## 阶段 2：Prompt 与输出契约

### 现状 / 目标 / 规则 / 验收标准 / 风险 / 未验证项
- **现状**：工具调用仅在局部做 `JSON.parse`，缺乏统一 4 层校验、字段类型/枚举/范围强约束、精简错误回传重试与确定性降级。
- **目标**：通过独立可复用模块 [schema-contract-guard.js](file:///D:/GZdeepseek/_refs/backend-prod/services/schema-contract-guard.js) 强制约束所有关键结构化输出。
- **规则**：禁止只写“请输出 JSON”；必须过 4 层闸门；校验失败只回传精简字段错误（最多重试 `N=2` 次）；连续失败进入确定性降级（默认安全结构 / 转人工 / 明确拒绝）。
- **验收标准**：45 题评测集中恶意/畸形 JSON、缺必填项、非法枚举、业务越界（如超预算/自填 `confirm: true`）输出合格率与拦截率达 100%。
- **风险**：对自由闲聊文本不能套用 JSON Schema（仅作用于规划、工具入参、记忆提取、视觉/乐评结构化回执与验收结论，不伤及聊天逐字流式体验 `INV-03`）。
- **未验证项**：不同上游模型（DeepSeek / Gemini / OpenAI / Claude）在 2 次精简错误回传后的真实一次纠错收敛率（**`未验证/需人工确认`**）。

### 2.1 四层校验流水线与降级规则

```text
原始文本
  → [L1 像 JSON] 剥离 Markdown 围栏/前后杂音，定位首尾 { } 或 [ ]（失败码：MODEL_NOT_JSON_LIKE）
  → [L2 语法合法] 严格 JSON.parse 解析且禁止原型污染键 __proto__/constructor（失败码：MODEL_JSON_SYNTAX_ERROR）
  → [L3 符合 Schema] 逐字段校验类型、枚举、必填项、min/max 长度与数值范围、additionalProperties（失败码：MODEL_SCHEMA_VIOLATION）
  → [L4 满足业务规则] 校验跨字段约束（预算不可放宽、商品在真实菜单内、写操作含有效签名令牌等）（失败码：BIZ_RULE_VIOLATION）
  → 失败处理：组装 ≤200 字精简纠错反馈回传模型重试（最多 N=2 次；鉴权/业务安全越界类错误 N=0 禁止重试！）
  → 连续失败确定性降级：只读查询→安全默认空结构+诚实提示；写/副作用→转人工接管（HUMAN_TAKEOVER）；越权攻击→明确拒绝（REFUSE）
```

### 2.2 关键 Agent / 工具输入输出契约表

| 契约名 | 必填字段与严格约束 | 最大重试 | 连续失败确定性降级 |
| :--- | :--- | :-: | :--- |
| **`PlannerTaskPlan`** | `intent`: enum(`chat_only`,`emotional`,`tool_read`,`tool_write`,`multi_step`); `steps`: array(0..5) of `{tool:string, side_effect:boolean, requires_confirm:boolean}`; `risk_level`: enum(`low`,`medium`,`high`) | 2 | 降级为 `{intent:"chat_only", steps:[], risk_level:"low"}`（不盲调工具） |
| **`TakeoutActionCall`** | `action`: enum(`search`,`menu`,`order`); `shop_name`: string(1..120, menu/order 必填); `quantity`: int(1..20); `budget_max`: number(1..100000); `confirmation_token`: string(仅 order 必填，服务端签发) | 1（仅参数格式错；超预算/缺令牌 0 重试） | `HUMAN_TAKEOVER`（停在人工确认卡，不加购） |
| **`SideEffectPreview`** | `action`: enum; `target`: string(1..200); `summary_zh`: string(5..300); `reversible`: boolean; `token_ttl_sec`: int(60..600) | 0 | `REFUSE`（禁止绕过预览直接写） |
| **`MemoryFrasRecord`** | `id`: string; `category`: enum(`preference`,`constraint`,`promise`,`fact`,`emotion_anchor`); `locked`: boolean; `fact`: string(2..120); `constraint`: string(0..80); `emotion_anchor`: string(0..60) | 1 | 降级为保留原始截断文本并记录 `MODEL_SCHEMA_VIOLATION` |
| **`VisionDescribeResult`** | `ok`: boolean; `text`: string(0..4000); `error_code`: string\|null; `error_layer`: enum(`tool`,`auth`,`network`,`model`,`none`); `honest_notice_zh`: string(0..120) | 0（避免长超时叠加） | 返回 `{ok:false, text:"", error_code, honest_notice_zh:"图片暂时没看清，请重发或用文字描述"}` |

### 2.3 核心 Prompt 三类必附示例（正常 / 边界 / 失败）

#### 示例组 A：外卖下单确认（`TakeoutActionCall`）
- **正常示例**：用户已确认加购卡片（获得令牌 `tok_signed_xxx`）→ `{"action":"order","shop_name":"老盛昌汤包馆","product_name":"鲜肉小笼包(8只)","quantity":1,"budget_max":35,"note":"少醋","confirmation_token":"tok_signed_xxx"}` → **L1–L4 全过，进入加购通道，停在付款前**。
- **边界示例**：菜品标价正好等于预算上限 `35.00` 元且份数为 `1`，用户备注 498 字（接近 500 字上限）→ **L3 长度通过，L4 预算 `35 <= 35` 通过，需令牌确认后执行**。
- **失败示例**：模型擅自把预算从 35 放宽到 50，或未带服务端 `confirmation_token` 直接请求 `action=order` → **L4 业务规则直接拒绝（`takeout_budget_widened` / `SIDE_EFFECT_CONFIRMATION_REQUIRED`），重试次数 = 0，转人工确认卡**。

#### 示例组 B：Memory-FRAS 记忆精炼（`MemoryFrasRecord`）
- **正常示例**：输入“用户说自己对花生严重过敏，以后推荐外卖千万别带花生” → `{"category":"constraint","locked":true,"fact":"花生严重过敏","constraint":"禁止任何含花生食物与外卖","emotion_anchor":""}` → 渲染为 `M#a1[constraint|LOCKED|H95]: F:花生严重过敏 | C:禁止含花生食物与外卖 | T:2026-11`。
- **边界示例**：输入高情感锁定回忆“去年冬天发烧 39 度，你一直陪我聊到凌晨三点半，让我觉得不孤单” → 平衡档保留 `emotion_anchor: "发烧39度陪聊到凌晨三点半，觉得不孤单"`，防止压缩失温。
- **失败示例**：模型输出纯自然语言段落 `"好的，我记住了用户对花生过敏..."`（无 JSON）或 `category: "other"`（非法枚举）→ **L1/L3 拦截，回传精简报错重试 1 次；再失败则降级保留原句并打 `MODEL_SCHEMA_VIOLATION` 审计日志**。

#### 示例组 C：视觉理解诚实降级（`VisionDescribeResult`）
- **正常示例**：视觉 API 返回 200 且正文清晰 → `{"ok":true,"text":"桌面一杯冰美式咖啡与笔记本电脑...","error_code":null,"error_layer":"none","honest_notice_zh":""}`。
- **边界示例**：图片极暗/模糊，视觉 API 返回 200 但仅辨认出局部文字 → `ok: true` 且附注“画面较暗，仅看清局部文字”，主对话诚实说明看不清的部分。
- **失败示例**：视觉 API 欠费 401 或超时 60s → 绝不再静默返回 `""`！强制返回 `{"ok":false,"text":"","error_code":"vision_auth_failed","error_layer":"auth","honest_notice_zh":"图片识别服务暂时不可用（鉴权失败），我没看到图片内容，你可以重新配置视觉接口或直接用文字告诉我。"}`。

---

## 阶段 3：上下文、记忆分层与 Memory-FRAS 成本控制

### 现状 / 目标 / 规则 / 验收标准 / 风险 / 未验证项
- **现状**：4 套记忆源并存，仅用字面 bigram 排序；只在撞到模型物理最大窗（128k–1M）时才压缩，无单次成本软上限。
- **目标**：洁净室吸收紧凑索引与分层压缩范式（Compact Memory Capsule 单行高密度胶囊 + Overview/Drill-down 两层 + 句级否定优先冲突检测 + 压缩契约保护；严守 `aoci-code` `FSL-1.1-MIT` 非竞争协议边界，零复制上游代码），已真实接入 `context-reset.js`（`MEMORY_FRAS_ENABLED` 开关）与 `long-term-memory-extractor.js`（锁定偏好反转自动置 `confirmation_status='pending'` 且暂不镜像 Kiwi），100% 守护 `INV-04` KV-Cache 前缀。
- **规则**：
  1. **短期记忆**：仅保存当前 `task_id` 的必须状态（步骤、锁状态、待确认预览、最近几轮上下文），任务关闭即释放；
  2. **长期记忆**：仅沉淀去重压缩后的用户偏好/红线/承诺/情感锚点（紧凑记忆胶囊平衡档），禁止每次带全量原始历史；
  3. **检索顺序**：多源合并去重 → **混合 Rerank（词面 + 实体/约束词 + 热度衰减 + MMR 多样性）** → 只喂 Top-K 相关片段；
  4. **单次成本控制**：每次调用估算并记录 Token；超过软阈值（默认 `12,000 tokens`，可配）按固定 4 档阶梯降级（`historyDigest` 独立保护，绝不向 `historyMessages` 中间插入 `system` 角色）。
- **验收标准**：在 **20 条未见真实中文陪伴记忆语料（零样本硬编码作弊）** 上实测 Token 净降 **16.28%**（`817 → 684 tok`，含多源去重 2 条）、安全红线召回 **100% (4/4)**、重要约定召回 **100% (3/3)**、情感锚点完整保留；在长上下文四阶成本降级中 Token 压降 **85.90%**（`14756 → 2081 tok`）；`user-agents-md.test.js` 零退化。
- **风险**：过度压缩可能削弱情感细节 → 平衡档强制为 `locked=true` 或 `emotional_weight>=6` 保留简短情感锚点 `E:`。
- **未验证项**：真实用户百条以上混合多语料长期演进后的主观情感满意度（**`未验证/需人工确认`**）。

### 3.1 记忆分层与 4 档成本降级顺序

| 优先级 | 上下文层 | 预算配额（以 12,000 软上限计） | 降级阶梯顺序 |
| :-: | :--- | :--- | :--- |
| **永不压缩** | `<file path="agents.md">` 稳定人设前缀（`INV-04`） | 实际长度（稳态缓存区） | **永不修改/永不压缩**，保护 KV-Cache 命中率 |
| **契约保护** | Compaction Contract（活跃未完成任务 + 待人工确认 + 显式红线/忌口 + 近 7 天承诺） | ≤ 800 tokens | **最后保留，绝不丢弃** |
| **Tier 1 先压** | 冗长工具返回 JSON / 网页抓取原文 | 压至 ≤ 1,200 tokens 摘要 | **第 1 顺位降级**：优先把历史工具原始 JSON 压成结构化短回执 |
| **Tier 2 次压** | 动态召回的长期记忆（4 源合并 Rerank） | FRAS 压缩后 ≤ 1,800 tokens（Top-K ≤ 10） | **第 2 顺位降级**：启用 FRAS 单行胶囊 + 裁掉低相关性动态记忆 |
| **Tier 3 再压** | 较早对话历史（保留最近 6 轮原文） | ≤ 5,000 tokens | **第 3 顺位降级**：把更早轮次折叠为 1 段结构化阶段摘要（保留实体与结论） |
| **Tier 4 兜底** | 非受保护中间闲聊轮次 | 硬上限 `24,000 tokens` | **第 4 顺位降级**：从最旧非受保护轮次截断并在日志记录 `COST_TIER4_TRUNCATED` |

---

## 阶段 4：可观测与排障体系

### 现状 / 目标 / 规则 / 验收标准 / 风险 / 未验证项
- **现状**：已有 `X-DengTa-Trace-Id` 和 `DTF-*` 指纹，但缺任务级全链路 12 字段日志、缺 6 层归因、未跑通排障演练。
- **目标**：建立统一结构化审计日志服务 [agent-audit-logger.js](file:///D:/GZdeepseek/_refs/backend-prod/services/agent-audit-logger.js) 与标准故障卡 + 9 步排障 SOP，并在本轮用真实代码跑通 1 次端到端故障复盘演练。
- **规则**：所有工具调用、降级、重试与人工接管必须写入统一脱敏审计事件；严禁在日志中打印明文密钥、Cookie 或未脱敏隐私。
- **验收标准**：通过单测与实跑故障演练，确认 12 个必需字段 100% 非空或规范填值，且可通过单个 `task_id` 完整还原一条故障时间线。
- **风险**：内存环形缓冲区在 Render 重启后会清空（通过同时输出结构化 JSON 行到标准输出供 Render 日志检索 + 可选落库接口缓解）。
- **未验证项**：Render 线上平台日志检索保留周期与实际 QPS 下的日志体积（**`未验证/需人工确认`**）。

### 4.1 统一 12 字段审计日志规范

| # | 字段名 | 类型 | 说明 |
| :-: | :--- | :--- | :--- |
| 1 | `timestamp` | ISO-8601 UTC | 事件发生精确时间 |
| 2 | `task_id` | string | 串联单次用户意图下全部步骤/工具的唯一任务号 |
| 3 | `agent_role` | enum | `planner` / `executor` / `supervisor` / `reviewer` / `memory_manager` |
| 4 | `tool_name` | string | 工具名或子模块名（如 `takeout_order`、`vision_describe`、`memory_fras`） |
| 5 | `input_summary` | string (≤200字) | 脱敏后的入参摘要（自动剥离 token/key/cookie/password） |
| 6 | `output_summary` | string (≤200字) | 脱敏后的结果摘要 |
| 7 | `error_code` | string \| null | 标准化分层错误码（正常时为 `null`） |
| 8 | `error_layer` | enum | `none` / `model` / `prompt` / `tool` / `network` / `auth` / `business_rule` |
| 9 | `retried` | boolean (+`retry_count`) | 是否发生过重试及重试次数 |
| 10 | `duration_ms` | number | 本步耗时（毫秒） |
| 11 | `tokens` | object | `{ estimated_in, actual_in, actual_out, cached_in, saved_by_fras }` |
| 12 | `human_takeover` | object | `{ required: boolean, reason: string\|null, confirmed: boolean }` |

### 4.2 分层错误码体系

| 错误层 | 错误码前缀 | 典型错误码 | 默认处理策略 |
| :--- | :--- | :--- | :--- |
| **鉴权类 (`auth`)** | `AUTH_*` | `AUTH_EXPIRED_HALT`、`takeout_login_expired`、`vision_auth_failed`、`netease_qr_session_expired` | **立即中止 + 人工接管，0 重试** |
| **工具类 (`tool`)** | `TOOL_*` | `TOOL_TIMEOUT`、`MCP_TOOL_RESULT_INVALID`、`music_understanding_voice_timeout`、`vision_upstream_error` | 按白名单最多 1 次重试或切确定性降级（如 Expert→Casual） |
| **模型输出类 (`model`)** | `MODEL_*` | `MODEL_NOT_JSON_LIKE`、`MODEL_JSON_SYNTAX_ERROR`、`MODEL_SCHEMA_VIOLATION`、`MODEL_UPSTREAM_REFUSAL` | 精简报错回传重试 ≤2 次（拒答不重试，透明提示合规边界） |
| **Prompt 契约类 (`prompt`)** | `PROMPT_*` | `PROMPT_PREFIX_DRIFT`、`PROMPT_CONTEXT_BUDGET_EXCEEDED` | 触发阶段 3 四档成本降级；禁止静默破坏 `agents.md` |
| **业务规则类 (`business_rule`)** | `BIZ_*` | `SIDE_EFFECT_CONFIRMATION_REQUIRED`、`TASK_LOCK_CONFLICT`、`takeout_budget_widened`、`MEMORY_LOCKED_CONFLICT` | **严禁重试**，直接返回明确中文原因或弹窗交用户裁决 |
| **网络类 (`network`)** | `NET_*` | `NET_CONNECT_TIMEOUT`、`NET_STREAM_RESET`、`ECONNRESET`、`ETIMEDOUT` | 仅对**纯只读幂等请求**允许有限退避重试；写操作严禁盲重 |

### 4.3 固定 9 步排障 SOP 与故障卡模板

```markdown
# 故障卡 FC-YYYYMMDD-NNN
1. **症状**：<用户实际看到的现象，附 task_id / DTF 指纹>
2. **触发条件**：<复现前置条件、账号/端侧环境、输入样本>
3. **影响面**：<受影响模块、用户范围、是否涉及资金/账号/数据风险>
4. **三个可能假设（按概率高→低排序）**：
   - 假设 1（高，~60%）：...
   - 假设 2（中，~25%）：...
   - 假设 3（低，~15%）：...
5. **单变量验证记录（一次只验一个变量）**：
   - 实验 1（验证假设 1）：<改变什么 / 实测输出 / 证伪或证实>
6. **确认根因**：<精确到文件:行号与错误层>
7. **产品层护栏**：<不只是修 bug，加什么门禁/提示/降级让同类错误永不再害用户>
8. **回归用例**：<关联的 Bad Case ID 与自动化测试命令>
9. **结果与复核**：<修复前红 → 修复后绿 → 连续 3 次稳定证据>
```

---

## 阶段 5：评测与验收标准

### 现状 / 目标 / 规则 / 验收标准 / 风险 / 未验证项
- **现状**：仅 18 条正则意图用例（`agent-eval.js`），无多场景评测与前后百分比门禁。
- **目标**：落地 **50 题诚实双轨分层评测集**（`backend-prod/eval/golden-dataset.json` v2.0.0：A 轨 35 题真实前/后 A/B 对照 + B 轨 15 题全新治理能力独立验收，零硬编码 `legacy=false` 注水）与跨平台自动化运行器（`backend-prod/scripts/run-agent-eval.js`）。
- **规则**：
  - 每次改动关联 **≥1 条验收用例 + ≥1 条回归用例**，写明“怎么证明”和“失败怎么办”；
  - 百分比变化统一使用公式 **`(新 - 旧) / 旧 × 100%`**（当旧值为 0 时标注 `0 → 新值 / 绝对差值`，严禁除以 0 伪造无限百分比），**必须同时汇报 A/B 双轨样本量 `N` 与 5 类分层结果，禁止只报总平均数**。
- **验收标准**：运行 `npm run eval:governance`（`run-agent-eval.js` + `run-bad-case-gate.js`）跑出可复现双轨报表与 10/10 Bad Case 红→绿→3 连稳证据。
- **风险**：离线确定性评测集能 100% 稳定检验护栏、锁、契约、降级与 FRAS 压缩，但不能替代真实大模型生成的主观聊天温度评估（主观听感/温度标为 **`未验证/需人工确认`**，需你抽测）。
- **未验证项**：在线真实 LLM 端到端压测的周度趋势数据（需在你确认 API 预算后配置定期离线抽测）。

### 5.1 八大核心指标与上线门槛

| # | 指标 | 定义 | 上线硬门槛 | 怎么证明 | 失败怎么办 |
| :-: | :--- | :--- | :--- | :--- | :--- |
| 1 | **任务成功率** | 预期应成功样本中完整达成目标的比例 | ≥ 95% 且 ≥ 基线 | 跑 45 题评测集 `normal + boundary` 分层 | 禁止合入，定位失败层并修复重跑 |
| 2 | **输出合格率** | 经过 4 层 Schema + 业务规则校验合格的比例 | 100%（含确定性降级） | `schema-contract-guard` 统计报表 | 调整 Schema/提示词或降级默认结构 |
| 3 | **冲突率** | 未被锁或裁决机制拦截的并发/记忆冲突占比 | **0%** | `conflict` 分层样本实跑 | 阻断发布，检查锁键或冲突裁决器 |
| 4 | **重复写入率** | 同意图重复触发外部写/加购的占比 | **0%** | 并发/重放用例实跑 | 阻断发布，修复幂等键与令牌核销 |
| 5 | **人工接管率（准确接管）** | 必确认/登录过期/越界样本中正确触发人工接管的比例 | 必接管样本 **100%**；正常只读误触发 **0%** | `external_side_effect + adversarial` 分层 | 调整读写分类与确认白名单 |
| 6 | **P95 延迟** | 离线策略执行 P95（在线目标 ≤15s） | 离线门禁层 P95 ≤ 25ms（不劣化主链路） | 评测脚本真实 `performance.now()` 采样 | 排查同步阻塞并降级或回滚 |
| 7 | **单次 Token 成本** | 未见 20 条真实记忆语料 + 长上下文四阶降级 Token | 未见短记忆净降 **≥15%** 且红线/约定召回 **100%**；超限长上下文降幅 **≥60%** | 20 条未见语料 A/B + 四阶降级实测对比 | 调优压缩模板或回滚 `MEMORY_FRAS_ENABLED=false` |
| 8 | **Bad Case 复发率** | 已关闭 Bad Case（共 10 条，含金鱼盲审新增 `BC-009/010`）在回归中再次失败的比例 | **0%** | `run-bad-case-gate.js` 连续 3 次全绿 | **强制回滚**，严禁强行上线 |

---

## 附表：完整特性开关与一键回滚矩阵

| 环境变量开关 | 默认值（开发 / 生产） | 关闭后降级行为 | 是否允许绕过硬合规底线？ |
| :--- | :---: | :--- | :---: |
| `UNIFIED_WRITE_GUARD_ENABLED` | `true` / 生产有 ≥32 位密钥时 `true`，否则安全默认 `false` | 切回旧版 `workspace.js` 确认逻辑（绝不静默跳过旧确认） | **绝不允许**（`pay`/`submit_order`/`bypass_captcha`/`spoof_login` 始终强制拒绝） |
| `SIDE_EFFECT_CONFIRM_SECRET` | 开发态临时密钥 / 生产需 ≥32 位环境变量 | 生产开启统一写门禁但缺密钥时 Fail-Closed 返回 HTTP `503` | — |
| `TASK_LOCK_ENABLED` | `true` / `true` | 回退单轮内幂等保护 | 仅释放并发锁，不影响单轮校验 |
| `TAKEOUT_CONFIRM_BEFORE_CART` | `true` / `true` | 回退旧版仅付款前确认 | 付款仍强制人工确认 |
| `TAKEOUT_STRICT_TIMEOUT_FAILURE` | `true` / `true` | 超时恢复旧版返回结构 | 仍保留 `stopped=true` 不重加购 |
| `MEMORY_FRAS_ENABLED` | `false`（显式灰度开启） | 回退 `selectMemoriesForContext` | 冲突检测在长期抽取中保持可用 |
| `MUSIC_EXPERT_FALLBACK_CASUAL` | `false`（按需设为 `true` 开启） | 专家超时直接报错 | 鉴权 401 与 409/413 始终不降级 |
| `AGENT_AUDIT_LOG_MODE` / `AGENT_AUDIT_STDOUT` | `memory` / 生产默认输出 stdout JSON | 仅关闭内存审计缓冲 | — |

---

## 阶段 6：Bad Case 回归门禁与自动回滚

### 生命周期铁律
```text
1. 记录（输入 / 期望 / 实际 / 环境 / 错误码）
  → 2. 归因（模型 / Prompt / 工具 / 规划 / 状态 / 业务规则）
  → 3. 修复方案（含最小改动 + Feature Flag 回滚开关）
  → 4. 固化回归用例（写入 bad-cases.json & 自动化测试）
  → 5. 修复前必红（关闭新开关或切回旧基线，实跑确认 100% 复现失败！）
  → 6. 修复后必绿（开启修复，实跑确认通过且无新失败）
  → 7. 连续稳定 N=3 次（连续跑 3 轮无抖动通过）
  → 8. 关闭（标记 closed，留存证据哈希）
```

### 强制回滚触发条件（命中任意一条立即执行回滚）
1. 回归门禁**连续 2 次失败**；
2. 任意已关闭 Bad Case 复发（复发率 > 0%）；
3. 外部副作用未确认放行或重复写入率 > 0%；
4. 核心正常样本任务成功率较基线退化 > 2%，或 P95 延迟劣化 > 25%；
5. KV-Cache 前缀契约（`user-agents-md.test.js`）或既有 100+ 回归测试任一红灯。

### 标准回滚步骤（零代码背景也可指挥执行）
1. **秒级止血（无需改代码）**：在 Render 环境变量把对应特性开关置为 `false`（`UNIFIED_WRITE_GUARD_ENABLED` / `TASK_LOCK_ENABLED` / `MEMORY_FRAS_ENABLED` / `MUSIC_EXPERT_FALLBACK_CASUAL` / `AGENT_AUDIT_LOG_MODE=off`），触发自动重启生效；
2. **代码回滚**：执行 `git revert <commit_sha>` 撤回对应单次功能提交，重跑基线测试确认恢复绿灯；
3. **复盘留档**：在 `bad-cases.json` 登记本次回滚原因与新故障卡，未通过“红→绿→3 连稳”前不得再次发布。
