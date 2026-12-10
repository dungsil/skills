#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
사용법: ./scripts/new-skill.sh <skill-name> [description] [--with-scripts] [--with-references] [--sync]
EOF
}

if [[ $# -lt 1 ]]; then
  usage
  exit 1
fi

NAME=""
DESCRIPTION="이 스킬이 수행하는 작업과 활성화 조건을 작성하세요."
WITH_SCRIPTS=0
WITH_REFERENCES=0
DO_SYNC=0

for arg in "$@"; do
  case "$arg" in
    -h|--help)
      usage
      exit 0
      ;;
    --with-scripts)
      WITH_SCRIPTS=1
      ;;
    --with-references)
      WITH_REFERENCES=1
      ;;
    --sync)
      DO_SYNC=1
      ;;
    -*)
      echo "오류: 알 수 없는 옵션입니다: $arg" >&2
      usage >&2
      exit 1
      ;;
    *)
      if [[ -z "$NAME" ]]; then
        NAME="$arg"
      else
        DESCRIPTION="$arg"
      fi
      ;;
  esac
done

if [[ ! "$NAME" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || [[ ${#NAME} -gt 64 ]]; then
  echo "오류: 잘못된 스킬 이름입니다 ('$NAME'). 영문 소문자, 숫자, 단일 하이픈만 사용할 수 있습니다 (최대 64자)." >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TEMPLATE_PATH="$REPO_ROOT/templates/skill/SKILL.md"
SKILL_DIR="$REPO_ROOT/skills/$NAME"
SKILL_MD="$SKILL_DIR/SKILL.md"

if [[ -e "$SKILL_DIR" ]]; then
  echo "오류: 이미 존재하는 스킬 디렉터리입니다: $SKILL_DIR" >&2
  exit 1
fi

TITLE="$(echo "$NAME" | awk -F'-' '{for(i=1;i<=NF;i++){$i=toupper(substr($i,1,1)) substr($i,2)}}1' OFS=' ')"

mkdir -p "$SKILL_DIR"
sed \
  -e "s|{{SKILL_NAME}}|$NAME|g" \
  -e "s|{{SKILL_DESCRIPTION}}|$DESCRIPTION|g" \
  -e "s|{{SKILL_TITLE}}|$TITLE|g" \
  "$TEMPLATE_PATH" > "$SKILL_MD"

[[ $WITH_SCRIPTS -eq 1 ]] && mkdir -p "$SKILL_DIR/scripts"
[[ $WITH_REFERENCES -eq 1 ]] && mkdir -p "$SKILL_DIR/references"

echo "[생성] $SKILL_MD"

if [[ $DO_SYNC -eq 1 ]]; then
  "$SCRIPT_DIR/sync-skills.sh"
else
  echo "안내: 로컬 에이전트에 바로 연결하려면 ./scripts/sync-skills.sh 를 실행하세요."
fi
