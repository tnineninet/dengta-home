@echo off
title DengTa AI Agent 全套评测与质量看板
echo ============================================================
echo   DengTa AI Agent 45题分层评测 + Bad Case门禁 + 可视化看板
echo ============================================================
cd /d D:\GZdeepseek\_refs\backend-prod
echo [1/4] 运行 45 题分层评测（变更前 vs 变更后）...
node scripts\run-agent-eval.js
if errorlevel 1 goto :fail
echo [2/4] 运行 Bad Case 生命周期门禁（连续 3 次稳定校验）...
node scripts\run-bad-case-gate.js
if errorlevel 1 goto :fail
echo [3/4] 运行 12 字段故障排障演练...
node scripts\run-fault-drill.js
if errorlevel 1 goto :fail
echo [4/4] 生成并打开离线交互式质量看板...
node scripts\build-quality-dashboard.js
if errorlevel 1 goto :fail
start "" "D:\GZdeepseek\dengta-home\artifacts\agent-quality-dashboard.html"
echo.
echo 全部门禁通过！已打开可视化质量看板。
pause
exit /b 0
:fail
echo.
echo [警报] 评测或 Bad Case 门禁未通过！请检查上方失败项并按规则触发回滚。
pause
exit /b 1