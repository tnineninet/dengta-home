# DengTa Home 本次对话全量需求更新表与文档整理总结（2026-11-27）

> **覆盖迭代区间**：`v2.13.54 (versionCode 312)` → **`v2.13.72 (versionCode 330)`**（共 **19 个连续迭代版本** + 3 套外部开源工具独立部署 + SDD 规范体系 + 「大象 + 金鱼」全站审查加固）  
> **最新签名安装包**：[DengTa-2.13.72.apk](file:///D:/GZdeepseek/apk-build/DengTa-2.13.72.apk)（`38,961,450 B`，SHA-256 `ace88594e1cc25cc80e7357edbe6faf78819ed0235e5c64b4b57e38263cfa1a0`）  
> **SDD 合规自动化门禁**：`33 / 33 PASS`（17 项 `SPEC-*` · 22 项 `REQ-*` · 57 条 `TC-*` · 0 缺陷）

---

## 一、本次对话全量需求更新总表

### 1.1 DengTa 主工程版本迭代需求表（按演进波次）

| 序号 | 版本 / Build | 需求编号 & Spec | 核心用户诉求与目标 | 核心落地交付（前后端 / 原生） | 关键提交（BE / FE / Docs） | 验收与门禁状态 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `v2.13.54`–`.57`<br>(`312`–`315`) | `REQ-002` `REQ-006` `REQ-007`<br>`SPEC-MUSIC-STUDIO`<br>`SPEC-SIDEBAR-LAYOUT`<br>`SPEC-MULTIMODAL-PERCEPTION` | 音乐工作室手机端白屏/扫码断连；侧边栏拥挤比例失调；需要跨页不中断的实时感知 | 音乐工作室默认直连扫码工作台 + Android `MediaStore` 零权限存相册 + `803` 幂等缓存；侧边栏单行 `46px` Dock 与可折叠对话区；跨页 0px 多模态感知宿主 + `ScreenGlancePlugin.captureSnapshotNow()`；vivo Android 15 真机实拍 4 项细节根治 | `main` 连续提交 | ✅ 已交付并真机初验 |
| 2 | `v2.13.58`–`.59`<br>(`316`–`317`) | `REQ-008` `REQ-009`<br>`SPEC-PROMPT-PIPELINE` | `agents.md` 四协议真实 KV-Cache 遥测；自定义 API 控制台测速与协议识别；设置页精致化 | 闭合流式/非流式四大协议真实 `cached_input_tokens` 采集与前端可视化；API 控制台实测 `latency_ms` 与 Base URL 智能识协议；设置页 SVG 精度、轻盈动效、Night Glass 高对比与全站 `18px` 复选框锁；`/bootstrap` 预取 40 条消息 | BE `77954fa`/`e4341e4` | ✅ 全测通过 |
| 3 | `v2.13.60`<br>(`318`) | `REQ-003` `REQ-004`<br>`SPEC-CHRONOS` | 伴侣真实时间感（隔夜/跨天不错乱）与防刷屏主动定时唤醒 | 权威 UTC + IANA 时钟修复隔夜首轮误判「刚刚」；`silence_wake` 连续 2 条未读 2× 指数退避上限；AI `manage_wake_schedule` 全功能增删改/推迟/改策略；`<45s` 准秒级前台定时器 + `+10分` 推迟 UI | BE `7be1bbe` | ✅ 全测通过 |
| 4 | `v2.13.61`<br>(`319`) | `REQ-001`<br>`SPEC-CHAT-SPEED` | 聊天记录冷启动与切会话秒开、告别白屏转圈 | 四级缓存（L0 `<48KB` 同步启动快照 + L1 内存/侧边栏悬停预热 + L2 IndexedDB + `?after=` 零冗余增量游标）；`<ChatTranscript>` 80 行首屏窗口与切会话复位 | BE `271e678`<br>FE `1047d9f` | ✅ 全测通过 |
| 5 | `v2.13.62`<br>(`320`) | `REQ-005` `REQ-012`<br>`SPEC-COTTON-PET`<br>`SPEC-SDD-GOVERNANCE` | 小棉花 3D 质感增强；固化 PMGao SDD 规范体系杜绝口头盲改 | 小棉花 49,853 顶点毛绒 AO 阴影 + MToon 防过曝布光 + 蒙皮后法线外扩描边 + 深色摄影棚底色（WebGL 0 报错实拍）；建立 `docs/sdd/` 5 件套与 `verify-sdd-compliance.mjs` 自动化门禁 | FE `f26986e`<br>Docs `e133025` | ✅ WebGL 实拍 & SDD 门禁通过 |
| 6 | `v2.13.63`<br>(`321`) | `REQ-002` `REQ-006`<br>`SPEC-MUSIC-STUDIO` | 修复手机端网易云二维码被裁切、`-462` 风控无提示及 HTTP 音频播不出 | 二维码零裁切适配 + 识别 `-462` 风控自动引导 App 内一键登录；升级网易云音频 CDN URL 为 HTTPS；侧边栏分组标题与 Dock 再精修 | BE `2f056cb`<br>FE `6173272`<br>Docs `cfd09f7` | ✅ 全测通过 |
| 7 | `v2.13.64`<br>(`322`) | `REQ-014`<br>`SPEC-CREATOR-ONBOARDING` | AI 视界不知怎么接 B站/小红书/抖音/剪映；全站「MCP 插件中心」跳转错页 | 修复 `App.jsx` 4 处跳错 Bug（精准直达 `devices#mcp-device-center` 与 `fun#xhs-login-section`）；AI 视界上线「接入向导 · 平台入口」与本机 `18088` 网关一键测试持久化；本机网关放行 Vercel CORS | FE `e664f25`<br>Docs `d1fe85e` | ✅ 全测通过 |
| 8 | `v2.13.65`<br>(`323`) | `REQ-015`<br>`SPEC-QQ-SYNC-AND-SCROLL` | QQ 机器人连接态不明显、6 位绑定码被 AI 误答、人设/记忆同步存疑；AI 工作台滑不动 | 顶部高对比三态大横幅 + `/api/v2/channel-sync/preview` 8 位同步指纹铁证；修复 `qq-bridge` 漏 `user_details`/零记忆陷阱；`qq-cloud` 拦截 6 位码并新增 `/同步状态` 自检；修复 `LocalAgentStudio` 上下滚动 | BE `3a35271`<br>FE `588b4a2`<br>Docs `f68660f` | ✅ 全测通过 |
| 9 | `v2.13.66`<br>(`324`) | `REQ-016`<br>`SPEC-X-HUB-HONEST-STATE` | X / Twitter 未连通却假显示「已连接 / MCP 网关在线」且功能不可用 | 新增 `resolveXConnectionState()` 严格四态判定（未连接 / 已保存未启用 / 离线不可用 / 已连接可用），提供实时测通、一键启用与失败自动翻红；推出双击版 GitHub 同步脚本 | FE `b2f7621`<br>Docs `5b75a95` | ✅ 全测通过 |
| 10 | `v2.13.67`<br>(`325`) | `REQ-017`<br>`SPEC-CREATIVE-PROMPT-PRO` | 涂鸦画室提示词太浅、不同生图模型频繁 400 报错 | 7 层美术指导编译引擎（8 画风 / 5 画幅 / 零 Schema 变更 `__DT_PROMPT_V2__` 加密封套）；按 `gpt-image`/`dall-e-3`/`siliconflow`/`zhipu`/`gemini-image` 渐进降级调用；画室导演台 + 提示词精修 + 免费 AI 润色；X MCP `cloudflared --protocol http2` 脚本 | BE `66dcee8`<br>FE `a213539`<br>Docs `5a3bbd8` | ✅ 全测通过 |
| 11 | `v2.13.68`<br>(`326`) | `REQ-018`<br>`SPEC-PERCEPTION-UX-AND-DANZI` | 切应用权限掉线、聊天按钮太多太挤、不知摄像头/麦怎么用、想要 Siri 呼唤与截屏依据引用、弹字/引用失效、灵动岛歌名裁切与 CD 封面空白 | 原生 `MediaPermissionsPlugin` 一次授权持久恢复；4 项感知与小棉花收纳进左侧星星抽屉（带角标）+ 单行输入框；Siri 语音呼唤 + 32×18 屏幕变化自动截屏依据气泡卡片（零 DB 迁移）；手机端「弹字」无头像回退与「引用」点击跳转高亮；灵动岛防裁切三栏 + 旋转 CD 专辑封面与 `/providers/netease/cover` 自动补全 | BE `38b281c`<br>FE `f00fe1d`<br>Docs `c9f4236` | ✅ 全测通过 |
| 12 | `v2.13.69`<br>(`327`) | `REQ-019`<br>`SPEC-COTTON-V2-AND-EMOTION` | 聊天左下角麦克风点无反应；小棉花像白膜不够灵动、要陀螺仪/甩球/顺滑拎拖/精致菜单/小屋可滑动；灵动岛天气放右侧用 SVG+两字城名去时间；彩虹胶囊杂乱闪屏、定位错误、元气默认 0 不像真人 | 麦克风支持单击录音再点发送 + 长按松手 + 离线语音回落；小棉花 256×256 手绘奶油毛绒纹理 + 24 骨骼实景食盆水碗动画 + 手机陀螺仪满屏跑与甩球物理 + GPU `translate3d` 零闪拎拖 + 磨砂图标菜单 + 小屋滚动修复；天气 SVG 胶囊右移（`上海 9°`）+ 彩虹胶囊「此刻陪伴/天气与工具」双标签去闪屏与简繁归一；恢复健康 `76%` 元气基线与真人 `喜/怒/哀/乐`；修复 PowerShell 5.1 推送脚本 stderr 报错 | BE `1432c61`<br>FE `6d904dd`<br>Docs `312d13d` | ✅ 全测通过 |
| 13 | `v2.13.70`<br>(`328`) | `REQ-020`<br>`SPEC-MUSIC-AUTO-NEXT` | 「一首歌放完之后应该紧接着放下一首」 | 全端 4 套播放器无缝自动连播：灵动岛随心听 `ended` 自动切下首 + `?exclude=` 防重复 + 移动端复用解锁 Audio + `MediaSession`；音乐工作室队列连播自动跳 VIP + 上/下一首按钮；一起听本地预览连播；聊天音乐卡片播完自动衔接灵动岛续播 | BE `24045bd`<br>FE `740d88c`<br>Docs `ba06ca1` | ✅ 后端 42 + 前端 73 全绿 |
| 14 | `v2.13.71`<br>(`329`) | `REQ-021`<br>`SPEC-NURSERY-EAVESDROP-GROWTH` | 家庭模块小孩随机从聊天语料偷学字句，按年龄阶段从咿呀复读成长为独立思考说更多（参考 `tsuru0805/llm-nursery`） | 零 DB 迁移聊天语料随机偷学（PII 脱敏、租户隔离）+ 手动 `/overhear`；五阶段可变阶 Markov + 退避/温度/婴幼儿叠词/家庭词块/LCS+4-gram 护栏；新增 `nursery-cognition.js` + `/reflect`（婴幼儿 0 LLM，大龄自主思考并支持离线回落）；家庭页「偷学小本本」、五阶段发育条与高频词云；拉平 `dengta-home` 远端历史解决 `non-fast-forward` | BE `2498543`<br>FE `357a2d5`<br>Docs `b20af0d` | ✅ 后端 + 前端 53 项全绿<br>（已推 GitHub & Render） |
| 15 | `v2.13.72`<br>(`330`) | `REQ-022`<br>`SPEC-EGM-FULL-AUDIT-HARDENING` | 「用大象和金鱼全面审查目前已有的功能看看能不能都可以用」并彻底优化 | 大象自动扫描（87/87 API、23/23 视图、15/15 Android 插件）+ 四路金鱼代码走查，输出全量审查报告；落地 **16 项 P0 + 18 项 P1 全栈修复**（聊歌兜底崩溃、屏幕+镜头双开 400、Android 麦权限参数错配与唤醒麦冲突、打字镜头抓拍、全球 IANA 时区互动、灵动岛零假红灯与移动端连播只读属性崩溃、四播放器互斥、音乐工作室扫码回退、家庭偷听开关/状态/反思隔离、涂鸦复用接口与惊喜按时揭晓、创作者桥接租户隔离、XHub 一键启用、Chronos 本地闹钟保活与心跳 403、AI 接口空名探测、小棉花切伴侣隔离等） | BE `1f9418d`<br>FE `edeea1c`<br>Docs `bfb19f0` | ✅ 后端 86/86 · 前端 21/21 · ESLint 0 错 · CSP/包体/SDD **33/33** 全绿 |

---

### 1.2 本次对话新增独立开源工具与本地运行环境（与 DengTa 主仓严格隔离）

| 工具名称 | 来源与许可协议 | 本机安装路径 | 用途与合规说明 | 状态 |
| --- | --- | --- | --- | --- |
| **Mika 手机控制引擎** | `wangzan101/Mika` (`v0.1.51`) | 本机 Android 调试目录 | 连接真机 `10AF4G1GUX002N2` 后台虚拟屏联调（严禁绕过系统弹窗/安装确认） | ✅ 已就绪 |
| **bili-cli (`bili-agent 1.4.0`)** | `kukemc/bili-cli` | 本机全局 CLI + Agent Skills | B 站热点/视频元数据与创作者工作流辅助 | ✅ 已安装 |
| **NeroNet v2.0.0** | `RinkaSK/NeroNet`（PolyForm NC 1.0.0） | `D:\GZdeepseek\NeroNet` | 独立内置 Node `v24.22.1`、SHA-256 校验通过的本地 QQ OneBot 运行端；按非商业许可严格置于 DengTa 仓库之外 | ✅ 已安装校验 |

---

## 二、项目核心文档全景整理（Single Source of Truth 地图）

本次对话把分散在聊天记录里的需求、设计、测例、审查结论与运维步骤，统一沉淀为以下 4 组结构化文档：

### 2.1 SDD 规范驱动开发核心五件套（`dengta-home/docs/sdd/`）
1. **系统规范主文档**：[DENGTA-SDD-SPEC.md](file:///D:/GZdeepseek/dengta-home/docs/sdd/DENGTA-SDD-SPEC.md) — 6 条全局红线（`INV-01`~`INV-06`）、17 个模块可执行规范（`SPEC-*`，最新至模块 R `v2.13.72`）与核心接口契约。
2. **全量需求表单**：[REQUIREMENTS-FORM.md](file:///D:/GZdeepseek/dengta-home/docs/sdd/REQUIREMENTS-FORM.md) — `REQ-001` 至 `REQ-022` 的 In/Out 边界、逐步交互路径、红线约束与状态追踪。
3. **可执行验收测例库**：[TEST-CASES.md](file:///D:/GZdeepseek/dengta-home/docs/sdd/TEST-CASES.md) — 57 条覆盖各核心模块的 `TC-*` 验收测例与对应自动化测试命令。
4. **逐条验收打勾清单**：[ACCEPTANCE-CHECKLIST.md](file:///D:/GZdeepseek/dengta-home/docs/sdd/ACCEPTANCE-CHECKLIST.md) — 按模块 A–R 逐项核对代码交付与门禁证据。
5. **版本变更台账**：[CHANGELOG.md](file:///D:/GZdeepseek/dengta-home/docs/sdd/CHANGELOG.md) — `v2.13.53` 到 `v2.13.72` 逐版完整变更日志。

### 2.2 全功能审查与同步记录文档
- **「大象 + 金鱼」全功能可用性审查报告**：[elephant-goldfish-full-audit-v2.13.72.md](file:///C:/Users/24580/.gemini/antigravity/brain/b3697f42-aec5-4d55-b454-14425a36857a/elephant-goldfish-full-audit-v2.13.72.md) — 23 视图 / 87 API / 15 Android 插件体检结果与 P0/P1 修复清单。
- **跨平台同步总台账**：[SYNC-LEDGER.md](file:///D:/GZdeepseek/dengta-home/docs/SYNC-LEDGER.md) — 每次迭代的三仓 Commit、CNB 快照哈希与签名 APK 校验码汇总。
- **本次对话永久总结归档**：[SESSION-SUMMARY-2026-11-27.md](file:///D:/GZdeepseek/dengta-home/docs/SESSION-SUMMARY-2026-11-27.md)（本文档随仓库入 Git 与 CNB）。
- **历史架构与运维基线**：[AI-HANDOVER-2026-11-25.md](file:///D:/GZdeepseek/dengta-home/docs/AI-HANDOVER-2026-11-25.md)、[ENGINEERING-AUDIT-AND-DELIVERY-2026-11-25.md](file:///D:/GZdeepseek/dengta-home/docs/ENGINEERING-AUDIT-AND-DELIVERY-2026-11-25.md)。

### 2.3 自动化门禁与一键发布工具（`dengta-home/tools/`）
- **SDD 合规门禁脚本**：[verify-sdd-compliance.mjs](file:///D:/GZdeepseek/dengta-home/tools/verify-sdd-compliance.mjs)（当前 **33/33 PASS**，自动核验 Spec 双向追踪、APK SHA-256、发布清单一致性与红线守卫）。
- **CNB 工作区快照同步**：[sync-cnb-snapshot.py](file:///D:/GZdeepseek/dengta-home/tools/sync-cnb-snapshot.py)（已同步至最新快照）。
- **v2.13.72 一键同步 GitHub 入口**：双击 [点我一键同步GitHub-v2.13.72.cmd](file:///D:/GZdeepseek/dengta-home/tools/%E7%82%B9%E6%88%91%E4%B8%80%E9%94%AE%E5%90%8C%E6%AD%A5GitHub-v2.13.72.cmd) → 调用 [complete-github-release-v2.13.72.ps1](file:///D:/GZdeepseek/dengta-home/tools/complete-github-release-v2.13.72.ps1)（UTF-8 BOM + PowerShell AST 校验通过，自动复用已保存的 `Jessica-tce` 凭证）。

---

## 三、当前全平台发布状态与最后 2 项待办收口

| 平台 / 环节 | 当前状态 | 说明与下一步动作 |
| --- | --- | --- |
| **本地三仓 Git + CNB 归档** | ✅ 已更新到 **`v2.13.72 (330)`** | backend `1f9418d` · frontend `edeea1c` · docs 最新提交 · CNB 全量同步 |
| **本地签名 Android APK** | ✅ 已签发 **`DengTa-2.13.72.apk`** | 可直接安装到手机或通过一键脚本上传 Release |
| **GitHub 三仓 & Release & Render 后端** | 🟡 线上目前在 `v2.13.71 (329)` | 双击 [点我一键同步GitHub-v2.13.72.cmd](file:///D:/GZdeepseek/dengta-home/tools/%E7%82%B9%E6%88%91%E4%B8%80%E9%94%AE%E5%90%8C%E6%AD%A5GitHub-v2.13.72.cmd) 即可把 `v2.13.72` 代码与 APK 同步至 GitHub 与 Render |
| **Vercel 官网（`www.dengtahome.com`）** | ⚠️ 仍停在旧版 `v2.13.52 (310)` | **导致刚才 `deployment-health.mjs` 报错 `expected 329, got 310` 的唯一原因**：需登录 Vercel 控制台检查 `dengta-home` 项目的 **Settings → Git** 是否关联到 `tnineninet/dengta-home-frontend`（`main`）并点击一次 **Redeploy** |
| **Android 真机终验** | ⏳ 待装包实测 | 安装 [DengTa-2.13.72.apk](file:///D:/GZdeepseek/apk-build/DengTa-2.13.72.apk) 逐项体验麦克风/双开感知、灵动岛连播、家庭小孩偷学、小棉花 3D 陀螺仪、XHub/Chronos 修复效果 |
