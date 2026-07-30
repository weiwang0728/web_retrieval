#!/bin/bash
# Mano CUA 评测启动脚本
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# ====== 任务配置 ======
INPUT="$PROJECT_DIR/data/example_tasks.json"       # 任务 JSON 文件
OUTPUT="$PROJECT_DIR/test_results/uitars"  # 输出目录

# ====== 构建 CDP_URLS ======
# 本地 Chrome CDP（先用 bash scripts/start_chrome_cdp.sh 启动 Chromium）
CDP_URLS=(
    "http://localhost:9222"
)

echo "🔗 CDP URLs (${#CDP_URLS[@]}):"
for u in "${CDP_URLS[@]}"; do
    echo "  ${u}"
done

# ====== 模型配置 =====
# --- 闭源模型（API 模式，推荐用于备赛）---
# 填入你自己的 API key 后即可运行。允许的厂商/版本见评测指南 FAQ。
# kimi-2.6（Moonshot OpenAI 兼容接口）
API_BASE="https://ark.cn-beijing.volces.com/api/plan/v3"
API_KEY="your-api-key-here"
MODEL="kimi-2.6"
PROMPT_STYLE="kimi"
VLM_PORTS=""

# --- 本地模型（vLLM 服务，需自部署 Qwen2.5-VL / Qwen3-VL）---
# 启动服务: bash scripts/run_online_service_multi.sh
# MODEL="uitars"
# PROMPT_STYLE="qwen2vl_user"
# VLM_PORTS="8001 8002 8003 8004 8005 8006 8007 8008"
# API_BASE=""
# API_KEY=""

# ====== 启动 ======
python ../src/agent/main.py \
    --input "$INPUT" \
    --output "$OUTPUT" \
    --cdp_url "${CDP_URLS[@]}" \
    --model "$MODEL" \
    --prompt_style "$PROMPT_STYLE" \
    ${VLM_PORTS:+--vlm_ports $VLM_PORTS} \
    ${API_BASE:+--api_base "$API_BASE"} \
    ${API_KEY:+--api_key "$API_KEY"}
