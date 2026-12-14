#!/usr/bin/env bash
# ============================================================
#  康复科治疗师科室综合管理技能 - 一键安装脚本 (macOS / Linux)
#  功能：从 GitHub 拉取技能，并部署到个人技能目录，立即可用
#  用法：bash install.sh
#  网络策略：先尝试默认网络，失败后自动降级直连重试
# ============================================================
set -uo pipefail

REPO_URL="https://github.com/GX123-321/symmetrical-octo-tribble.git"
SKILL_NAME="rehab-therapist-management"
TARGET_DIR="${HOME}/.workbuddy/skills"
TMP_DIR="$(mktemp -d)"

echo ""
echo "============================================================"
echo "  康复科治疗师科室综合管理技能 - 一键安装"
echo "============================================================"
echo ""

# --- 检查 git ---
if ! command -v git >/dev/null 2>&1; then
    echo "[错误] 未检测到 git，请先安装 Git：https://git-scm.com/"
    exit 1
fi

# --- 拉取（带降级重试）---
echo "[1/3] 正在从 GitHub 拉取技能..."

clone_success=0

# 尝试 1：默认网络（可能走系统代理）
echo "      尝试 1/2：使用默认网络..."
if GIT_TERMINAL_PROMPT=0 git clone --depth 1 "${REPO_URL}" "${TMP_DIR}" >/dev/null 2>&1; then
    clone_success=1
fi

# 尝试 2：直连（绕过代理）
if [ "${clone_success}" -ne 1 ]; then
    echo "      默认网络失败，尝试 2/2：直连..."
    rm -rf "${TMP_DIR}"
    mkdir -p "${TMP_DIR}"
    if GIT_TERMINAL_PROMPT=0 http_proxy= https_proxy= \
        git clone --depth 1 "${REPO_URL}" "${TMP_DIR}" >/dev/null 2>&1; then
        clone_success=1
    fi
fi

if [ "${clone_success}" -ne 1 ]; then
    echo "[错误] 拉取失败，请检查网络或代理设置。"
    echo "       手动方案："
    echo "         1. 浏览器打开 ${REPO_URL}"
    echo "         2. 下载 ZIP 后解压，将 .workbuddy/skills/${SKILL_NAME} 目录"
    echo "            复制到 ${TARGET_DIR}/ 下即可"
    rm -rf "${TMP_DIR}"
    exit 1
fi
echo "      拉取成功。"

# --- 部署 ---
echo "[2/3] 正在部署到个人技能目录..."
mkdir -p "${TARGET_DIR}"

if [ -d "${TARGET_DIR}/${SKILL_NAME}" ]; then
    echo "      检测到已存在旧版本，正在覆盖更新..."
    rm -rf "${TARGET_DIR}/${SKILL_NAME}"
fi

cp -r "${TMP_DIR}/.workbuddy/skills/${SKILL_NAME}" "${TARGET_DIR}/${SKILL_NAME}"
echo "      部署成功。"

# --- 清理 ---
echo "[3/3] 清理临时文件..."
rm -rf "${TMP_DIR}"
echo "      完成。"

echo ""
echo "============================================================"
echo "  安装完成！"
echo "  技能位置：${TARGET_DIR}/${SKILL_NAME}"
echo ""
echo "  使用方法：在 WorkBuddy 对话中用自然语言触发，例如："
echo "    - 帮我建一个 PT 组治疗师台账"
echo "    - 生成这个月的月度质控报表"
echo "    - 安排实习生下个月的轮转计划"
echo "    - 统计各组治疗工作量与收入的同期环比对比"
echo "============================================================"
echo ""
