# 实跑三轨故障演练卡：FC-20261129-001（视觉 401 + 外卖登录过期即停 + 真实 HTTP 治理路由）

> **演练方式**：真实执行 `node scripts/run-fault-drill.js`，调用 `services/chat-attachments.js`、`services/takeout-tool.js`、`routes/takeout.js` 及本机临时 Express HTTP 服务，产出脱敏 12 字段审计流水 `artifacts/fault-drill-trace.json`。  
> **演练时间**：2026-11-29T16:45:11.334Z

---

## 演练 A：视觉识别 API 鉴权失效经附件主链路降级（`tsk-667c35b3-b1b`）

1. **症状**：用户发送 `menu_photo.png` 后，附件主链路 `prepareAttachments()` 保持 `imageDescription=""`（零拒答泄漏），同时将结构化 `visionError` 注入 `attachmentUserContext`：「视觉识别服务鉴权失败（密钥无效或权限不足），我没看到图片内容，请核对视觉 API Key。 严禁假装看见或编造图片内容」。
2. **触发条件**：外部视觉 API 返回 HTTP `401`。
3. **影响面**：单次看图请求诚实降级，不中断文本对话，无密钥泄漏。
4. **三个可能假设（按概率排序）**：
   - 假设 1（高，~65%）：视觉服务商 API Key 过期、欠费或权限被吊销（`auth` 层）；
   - 假设 2（中，~25%）：Base URL 配置错位指向错误中转网关（`tool` 层）；
   - 假设 3（低，~10%）：图片体积/MIME 超出上游视觉接口支持范围（`business_rule` 层）。
5. **单变量验证记录**：读取 `vision_describe` 审计记录 → `error_code="vision_auth_failed"`、`error_layer="auth"`、`retried=false`、`human_takeover.required=true` → **证实假设 1**。
6. **确认根因**：`services/vision-describe.js` 上游鉴权 401（归因层：`auth`）。
7. **产品层护栏**：① `describeImageHonest` 默认启用 `pinnedVisionFetch` 防 SSRF；② 接入 `chat-attachments.js` 注入诚实降级提示；③ 审计日志递归脱敏密钥与 Cookie。
8. **回归用例**：`EV-B05` / `EV-B06` / `BC-005`。
9. **结果**：✅ 附件上下文实测包含诚实提示 = **true**。

---

## 演练 B：外卖平台登录态失效硬停机（`tsk-takeout-8654a34f07`）

1. **症状**：首次搜索「清淡粥」收到 `takeout_login_expired`（美团登录已失效）；随后同一轮换关键词发起全新查询「鸡蛋面」，仍被立即拦截（`code="takeout_flow_stopped"`），通道总调用次数严格为 **1**（0 自动重试）。
2. **触发条件**：端侧 WebView Cookie 失效后发起 `takeout_order(action="search")`。
3. **影响面**：单次点餐任务中止；**0 购物车变更、0 重复请求、0 资金风险**。
4. **三个可能假设（按概率排序）**：
   - 假设 1（高，~70%）：端侧平台登录 Cookie 自然过期或异地风控踢下线（`auth` 层）；
   - 假设 2（中，~20%）：WebView 清缓存丢失本地会话（`tool` 层）；
   - 假设 3（低，~10%）：登录检测脚本超时误判（`network` 层）。
5. **单变量验证记录**：核查实跑回执 `channel_calls=1`、`first_call.auth_halted=true`、全新查询「鸡蛋面」被拦 `code="takeout_flow_stopped"` → **证实硬停机生效且非指纹缓存假象**。
6. **确认根因**：外卖平台登录态失效（归因层：`auth`，`error_code="AUTH_EXPIRED_HALT"`）。
7. **产品层护栏**：`AUTH_EXPIRED_HALT` 硬规则——登录失效立即置 `stopped=true`、释放锁、零重试、前端引导用户手动重登。
8. **回归用例**：`EV-S04`。
9. **结果**：✅ 通道实调 = **1**，全新后续查询已拦截（`takeout_flow_stopped`）。

---

## 演练 C：本机 Express 真实 HTTP 治理与解锁路由闭环

| HTTP 实测探针 | 预期 | 实测结果 | 判定 |
| :--- | :--- | :--- | :-: |
| 未登录访问 `GET /api/v2/agent-governance/pending` | HTTP `401` | HTTP `401` | ✅ |
| 带外待确认队列（工具拒答零令牌泄漏）→ 人工 `POST /confirm-preview` | 仅人工 HTTP 审批后签发令牌 | HTTP `200`, `token_minted_only_after_human_http=true` | ✅ |
| 卡死外卖锁经真实 `POST /api/v2/takeout/:id/cancel` 解锁 | 命令 `cancelled` 且锁释放 | HTTP `200`, `lock_released=true` | ✅ |
| 实查 `GET /api/v2/agent-audit/summary` | HTTP `200` 返回脱敏统计 | HTTP `200`, 事件数 `3` | ✅ |
