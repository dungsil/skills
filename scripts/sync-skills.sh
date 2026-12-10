#!/usr/bin/env bash
set -euo pipefail

DRY_RUN=0
CLEAN=0
ALL_AGENTS=0

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --clean) CLEAN=1 ;;
    --all-agents) ALL_AGENTS=1 ;;
    -h|--help)
      echo "사용법: ./scripts/sync-skills.sh [--dry-run] [--clean] [--all-agents]"
      exit 0
      ;;
    *)
      echo "오류: 알 수 없는 옵션입니다: $arg" >&2
      exit 1
      ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
REPO_SKILLS_DIR="$REPO_ROOT/skills"

echo "저장소 스킬 경로: $REPO_SKILLS_DIR"

declare -a REPO_SKILLS=()
if [[ $CLEAN -eq 0 ]]; then
  for dir in "$REPO_SKILLS_DIR"/*/; do
    [[ -d "$dir" ]] || continue
    skill_name="$(basename "$dir")"
    [[ "$skill_name" == .* ]] && continue
    if [[ -f "$dir/SKILL.md" ]]; then
      REPO_SKILLS+=("$skill_name")
    else
      echo "경고: 'skills/$skill_name' 건너뜀 (SKILL.md 파일이 없습니다)" >&2
    fi
  done
fi

if [[ $CLEAN -eq 1 ]]; then
  echo "실행 모드: 정리(CLEAN) - 이 저장소에서 연결한 링크를 모두 해제합니다."
elif [[ $DRY_RUN -eq 1 ]]; then
  echo "실행 모드: 미리보기(DRY-RUN) - 실제 파일 시스템을 변경하지 않습니다."
else
  echo "감지된 저장소 스킬: ${#REPO_SKILLS[@]}개"
fi

is_active_skill() {
  local needle="$1"
  for s in "${REPO_SKILLS[@]:-}"; do
    [[ "$s" == "$needle" ]] && return 0
  done
  return 1
}

sync_target() {
  local label="$1"
  local parent_dir="$2"
  local target_dir="$3"
  local always="$4"

  if [[ "$always" != "1" && $ALL_AGENTS -eq 0 && ! -d "$parent_dir" ]]; then
    return 0
  fi

  echo ""
  echo "==> $label: $target_dir"

  if [[ ! -d "$target_dir" ]]; then
    if [[ $CLEAN -eq 1 ]]; then
      echo "  [없음] 대상 디렉터리가 존재하지 않습니다."
      return 0
    fi
    if [[ $DRY_RUN -eq 1 ]]; then
      echo "  [미리보기] 디렉터리 생성 예정: $target_dir"
    else
      mkdir -p "$target_dir"
      echo "  [폴더생성] $target_dir"
    fi
  fi

  if [[ -d "$target_dir" ]]; then
    for entry in "$target_dir"/*; do
      [[ -L "$entry" ]] || continue
      link_target="$(readlink "$entry")"
      case "$link_target" in
        "$REPO_SKILLS_DIR"/*)
          entry_name="$(basename "$entry")"
          if [[ $CLEAN -eq 1 ]] || ! is_active_skill "$entry_name"; then
            if [[ $DRY_RUN -eq 1 ]]; then
              echo "  [미리보기] 링크 해제 예정: $entry_name -> $link_target"
            else
              rm "$entry"
              echo "  [링크해제] $entry_name"
            fi
          fi
          ;;
      esac
    done
  fi

  [[ $CLEAN -eq 1 ]] && return 0

  for skill_name in "${REPO_SKILLS[@]:-}"; do
    src="$REPO_SKILLS_DIR/$skill_name"
    dest="$target_dir/$skill_name"

    if [[ ! -e "$dest" && ! -L "$dest" ]]; then
      if [[ $DRY_RUN -eq 1 ]]; then
        echo "  [미리보기] 링크 생성 예정: $skill_name -> $src"
      else
        ln -s "$src" "$dest"
        echo "  [링크생성] $skill_name -> $src"
      fi
    elif [[ -L "$dest" ]]; then
      existing_target="$(readlink "$dest")"
      if [[ "$existing_target" == "$src" ]]; then
        echo "  [유지] $skill_name (이미 연결됨)"
      elif [[ "$existing_target" == "$REPO_SKILLS_DIR"/* ]]; then
        if [[ $DRY_RUN -eq 1 ]]; then
          echo "  [미리보기] 링크 재설정 예정: $skill_name -> $src"
        else
          rm "$dest"
          ln -s "$src" "$dest"
          echo "  [재연결] $skill_name -> $src"
        fi
      else
        echo "  [건너뜀] $skill_name: 외부 경로($existing_target)에 연결된 스킬입니다."
      fi
    else
      echo "  [건너뜀] $skill_name: 일반 폴더/파일이 이미 존재하여 덮어쓰지 않습니다."
    fi
  done
}

sync_target "공통 에이전트 허브 (Codex / Orca / npx skills)" "$HOME/.agents" "$HOME/.agents/skills" "1"
sync_target "Claude Code" "$HOME/.claude" "$HOME/.claude/skills" "0"
sync_target "Cursor" "$HOME/.cursor" "$HOME/.cursor/skills" "0"
sync_target "Antigravity" "$HOME/.gemini" "$HOME/.gemini/config/skills" "0"

echo ""
echo "동기화 완료."
