#!/usr/bin/env bash
#
# 사람의 수작업 절차를 단계별로 안내하는 대화형 위저드 스크립트.
# /wizard 스킬로 생성됨.
#
# "STAGES" 마커 위쪽은 공통 위저드 라이브러리이므로 직접 수정하지 마세요.
# 마커 아래쪽에 단계별 stage를 작성합니다.

set -euo pipefail

# ──────────────────────────────────────────────────────────────────────────
# Wizard library: 모든 위저드에서 동일하게 유지되는 공통 UX 라이브러리
# ──────────────────────────────────────────────────────────────────────────

if [[ -t 1 ]] && command -v tput >/dev/null 2>&1 && [[ "$(tput colors 2>/dev/null || echo 0)" -ge 8 ]]; then
  BOLD=$(tput bold || true); DIM=$(tput dim || printf '\033[2m'); RESET=$(tput sgr0 || true)
  BLUE=$(tput setaf 4 || true); GREEN=$(tput setaf 2 || true); YELLOW=$(tput setaf 3 || true)
else
  BOLD=""; DIM=""; RESET=""; BLUE=""; GREEN=""; YELLOW=""
fi

TOTAL_STAGES=0

_STAGE_INDEX=0
ENV_FILE="${ENV_FILE:-.env}"
WRITTEN_ENV=()
WRITTEN_SECRET=()
SKIPPED=()

_clear() {
  [[ -t 1 ]] || return 0
  if command -v tput >/dev/null 2>&1 && tput clear 2>/dev/null; then return 0; fi
  printf '\033[2J\033[3J\033[H'
}

banner() {
  _clear
  printf '\n%s%s  %s%s\n' "$BOLD" "$BLUE" "$1" "$RESET"
  printf '%s  총 %s단계%s\n\n' "$DIM" "$TOTAL_STAGES" "$RESET"
  printf '%s  브라우저 조작은 직접 수행하시고, 복사한 값을 여기에 붙여넣으면 자동으로 저장합니다.\n' "$DIM"
  printf '  이미 저장한 값은 기억되므로 언제든 Ctrl-C로 중단하고 나중에 다시 실행할 수 있습니다.%s\n' "$RESET"
  pause "시작할 준비가 되면 Enter를 누르세요."
}

stage() {
  _clear
  _STAGE_INDEX=$((_STAGE_INDEX + 1))
  printf '\n%s%s▸ 단계 %s/%s · %s%s\n' \
    "$BOLD" "$BLUE" "$_STAGE_INDEX" "$TOTAL_STAGES" "$1" "$RESET"
}

say()  { printf '  %s\n' "$1"; }
step() { printf '  %s•%s %s\n' "$BLUE" "$RESET" "$1"; }
note() { printf '  %s%s%s\n' "$DIM" "$1" "$RESET"; }
warn() { printf '  %s⚠ %s%s\n' "$YELLOW" "$1" "$RESET"; }

open_url() {
  local url="$1"
  printf '  %s↗ 열기%s %s\n' "$GREEN" "$RESET" "$url"
  { if   command -v wslview      >/dev/null 2>&1; then wslview "$url"
    elif command -v explorer.exe >/dev/null 2>&1; then explorer.exe "$url"
    elif command -v xdg-open     >/dev/null 2>&1; then xdg-open "$url"
    elif command -v open         >/dev/null 2>&1; then open "$url"
    else false; fi
  } >/dev/null 2>&1 || warn "브라우저를 자동으로 열지 못했습니다. 직접 접속해 주세요: $url"
}

pause() {
  printf '  %s%s%s ' "$DIM" "${1:-계속하려면 Enter를 누르세요}" "$RESET"
  read -r _ || true
}

confirm() {
  local reply=""
  printf '  %s? %s [y/N] ' "$YELLOW" "$1"
  read -r reply || true
  [[ "$reply" =~ ^[Yy] ]]
}

_existing() {
  [[ -f "$ENV_FILE" ]] || return 1
  local line value sq="'\\''"; line=$(grep -E "^${1}=" "$ENV_FILE" | tail -n1) || return 1
  value="${line#*=}"
  if [[ "$value" == \'*\' ]]; then value="${value:1:${#value}-2}"; value="${value//"$sq"/\'}"
  elif [[ "$value" == \"*\" ]]; then
    value="${value:1:${#value}-2}"
    [[ "$value" == *[\\\$\"]* ]] && return 2
  fi
  printf '%s' "$value"
}

ask() {
  local key="$1" prompt="$2" current input s=$'\001' e=$'\002' p rc=0 existing_rc=0
  current=$(_existing "$key") || existing_rc=$?
  p="  $s$BOLD$e$prompt$s$RESET$e "
  [[ -n "$current" ]] && p+="$s$DIM$e[Enter 입력 시 기존 값 유지]$s$RESET$e "
  while :; do
    input=""
    read -e -r -p "$p" input || rc=1
    (( existing_rc == 2 && !rc )) && [[ -z "$input" ]] || break
    warn "${ENV_FILE}에 저장된 $key 값을 읽지 못했습니다. 다시 입력해 주세요"
  done
  if (( rc )) && [[ -z "$input" ]]; then return 1; fi
  [[ -z "$input" && -n "$current" ]] && input="$current"
  printf -v "$key" '%s' "$input"
}

ask_secret() {
  local key="$1" prompt="$2" current input rc=0 existing_rc=0
  current=$(_existing "$key") || existing_rc=$?
  while :; do
    if [[ -n "$current" ]]; then
      printf '  %s%s%s %s[Enter 입력 시 기존 값 유지]%s ' "$BOLD" "$prompt" "$RESET" "$DIM" "$RESET"
    else
      printf '  %s%s%s ' "$BOLD" "$prompt" "$RESET"
    fi
    input=""
    read -rs input || rc=1
    printf '\n'
    (( existing_rc == 2 && !rc )) && [[ -z "$input" ]] || break
    warn "${ENV_FILE}에 저장된 $key 값을 읽지 못했습니다. 다시 입력해 주세요"
  done
  if (( rc )) && [[ -z "$input" ]]; then return 1; fi
  [[ -z "$input" && -n "$current" ]] && input="$current"
  printf -v "$key" '%s' "$input"
}

write_env() {
  local key="$1" value="$2" tmp sq="'\\''"
  [[ -e "$ENV_FILE" ]] || (umask 077 && : > "$ENV_FILE")
  tmp=$(mktemp)
  grep -vE "^${key}=" "$ENV_FILE" > "$tmp" || true
  printf "%s='%s'\n" "$key" "${value//\'/$sq}" >> "$tmp"
  cat "$tmp" > "$ENV_FILE"
  rm -f "$tmp"
  printf -v "$key" '%s' "$value"
  WRITTEN_ENV+=("$key")
  printf '  %s✓ 저장 완료%s %s → %s\n' "$GREEN" "$RESET" "$key" "$ENV_FILE"
}

set_secret() {
  local name="$1" value="$2"
  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    if printf '%s' "$value" | gh secret set "$name" >/dev/null 2>&1; then
      WRITTEN_SECRET+=("$name")
      printf '  %s✓ 등록 완료%s GitHub 시크릿 %s\n' "$GREEN" "$RESET" "$name"
      return
    fi
  fi
  if command -v gt >/dev/null 2>&1 && gt repo view >/dev/null 2>&1; then
    if printf '%s' "$value" | gt secret set "$name" >/dev/null 2>&1; then
      WRITTEN_SECRET+=("$name")
      printf '  %s✓ 등록 완료%s Gitea/Forgejo 시크릿 %s\n' "$GREEN" "$RESET" "$name"
      return
    fi
  fi
  SKIPPED+=("CI 시크릿 $name (수동 설정 필요: gh secret set $name 또는 gt secret set $name)")
  warn "CI 시크릿 $name 건너뜀: CLI 인증 상태를 확인하고 나중에 수동으로 설정하세요"
}

set_var() {
  local name="$1" value="$2"
  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    if gh variable set "$name" --body "$value" >/dev/null 2>&1; then
      printf '  %s✓ 등록 완료%s GitHub 변수 %s\n' "$GREEN" "$RESET" "$name"
      return
    fi
  fi
  if command -v gt >/dev/null 2>&1 && gt repo view >/dev/null 2>&1; then
    if printf '%s' "$value" | gt variable set "$name" >/dev/null 2>&1; then
      printf '  %s✓ 등록 완료%s Gitea/Forgejo 변수 %s\n' "$GREEN" "$RESET" "$name"
      return
    fi
  fi
  SKIPPED+=("CI 변수 $name")
  warn "CI 변수 $name 건너뜀: CLI 인증 상태를 확인하고 나중에 수동으로 설정하세요"
}

finish() {
  _clear
  printf '\n%s%s  ✓ 설정 완료%s\n' "$BOLD" "$GREEN" "$RESET"
  (( ${#WRITTEN_ENV[@]} ))    && note "$ENV_FILE 저장 항목 (${#WRITTEN_ENV[@]}개): ${WRITTEN_ENV[*]}"
  (( ${#WRITTEN_SECRET[@]} )) && note "CI 시크릿 등록 항목 (${#WRITTEN_SECRET[@]}개): ${WRITTEN_SECRET[*]}"
  if (( ${#SKIPPED[@]} )); then
    printf '\n'; warn "수동으로 마무리해야 할 항목:"
    for s in "${SKIPPED[@]}"; do note "  - $s"; done
  fi
  printf '\n'
}

# ──────────────────────────────────────────────────────────────────────────
# STAGES: 이 아래 구간을 작성하세요. 사람의 수동 작업 하나당 stage() 하나씩 배치합니다.
# 아래 예시를 실제 단계들로 교체하고 TOTAL_STAGES를 단계 수에 맞추세요.
# 실행 중 편집으로 깨지지 않도록 모든 stage는 run_wizard 안에 두고 마지막 줄은 유지하세요.
# ──────────────────────────────────────────────────────────────────────────

run_wizard() {

TOTAL_STAGES=1

banner "Stripe 설정"

# ── 예시 스테이지: 실제 단계로 교체하세요 ─────────────────────────────────
stage "Stripe: API 키 발급"
say "로컬 개발 및 CI에서 사용할 Stripe 테스트 키를 가져와 저장합니다."
open_url "https://dashboard.stripe.com/test/apikeys"
step "API keys 페이지에서 Publishable key(pk_test_로 시작)를 복사하세요."
ask STRIPE_PUBLISHABLE_KEY "Publishable key 붙여넣기:"
step "Secret key 행에서 'Reveal test key'를 클릭한 뒤 복사하세요."
ask_secret STRIPE_SECRET_KEY "Secret key 붙여넣기:"
write_env STRIPE_PUBLISHABLE_KEY "$STRIPE_PUBLISHABLE_KEY"
write_env STRIPE_SECRET_KEY "$STRIPE_SECRET_KEY"
set_secret STRIPE_SECRET_KEY "$STRIPE_SECRET_KEY"   # CI에서 필요한 시크릿
# ──────────────────────────────────────────────────────────────────────────

finish
}

run_wizard "$@"; exit
