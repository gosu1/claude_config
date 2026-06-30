#!/bin/bash
# Claude Code status line  ->  ~/.claude/statusline.sh
# stdin 으로 들어온 세션 JSON 을 읽어 한 줄 status line 을 stdout 으로 출력.
# 필요 도구: jq, git   (macOS: brew install jq)

input=$(cat)

# jq 없으면 최소 출력만
if ! command -v jq >/dev/null 2>&1; then
  printf 'Claude  (jq 설치 필요: brew install jq)\n'
  exit 0
fi

# --- ANSI 색상 ---
esc=$'\033'
dim="${esc}[2m"; reset="${esc}[0m"
cyan="${esc}[36m"; blue="${esc}[34m"; green="${esc}[32m"
yellow="${esc}[33m"; red="${esc}[31m"; magenta="${esc}[35m"

# --- JSON 필드 (전부 optional + fallback) ---
model=$(printf '%s' "$input" | jq -r '.model.display_name // "Claude"')
dir=$(printf  '%s' "$input" | jq -r '.workspace.current_dir // .cwd // ""')
ctx=$(printf  '%s' "$input" | jq -r '.context_window.used_percentage // empty')
cost=$(printf '%s' "$input" | jq -r '.cost.total_cost_usd // 0')
style=$(printf '%s' "$input" | jq -r '.output_style.name // "default"')

# --- 디렉토리 짧게 (홈은 ~, basename) ---
short="${dir/#$HOME/~}"
short="${short##*/}"
[ -z "$short" ] && short="~"

# --- git branch (cwd 기준) ---
branch=""
if [ -n "$dir" ] && git -C "$dir" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  branch=$(git -C "$dir" --no-optional-locks symbolic-ref --short HEAD 2>/dev/null \
           || git -C "$dir" rev-parse --short HEAD 2>/dev/null)
fi

sep="  ${dim}|${reset}  "

# --- 라인 조립 ---
line="${cyan}◆ ${model}${reset}${sep}${blue}${short}${reset}"
[ -n "$branch" ] && line="${line}  ${magenta}⎇ ${branch}${reset}"

# context % (50%↑ 노랑, 80%↑ 빨강)
if [ -n "$ctx" ]; then
  ci=${ctx%.*}
  col=$green
  [ "$ci" -ge 50 ] 2>/dev/null && col=$yellow
  [ "$ci" -ge 80 ] 2>/dev/null && col=$red
  line="${line}${sep}${col}ctx ${ci}%${reset}"
fi

# session cost
printf -v costfmt '$%.2f' "$cost" 2>/dev/null || costfmt="\$${cost}"
line="${line}${sep}${dim}${costfmt}${reset}"

# output style (default 아닐 때만, 예: caveman)
[ "$style" != "default" ] && line="${line}${sep}${dim}${style}${reset}"

printf '%s\n' "$line"
