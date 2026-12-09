#!/usr/bin/env bash
# 사람 개입(Human-in-the-loop) 재현 루프 템플릿.
# 이 파일을 복사해 아래 단계들을 편집한 뒤 실행하세요.
# 에이전트가 스크립트를 구동하고, 사용자는 터미널 안내에 따라 조작합니다.
#
# 사용법:
#   bash hitl-loop.template.sh
#
# 헬퍼 함수 2종:
#   step "<안내문>"               → 조작 안내 출력 후 Enter 대기
#   capture VAR "<질문>"          → 질문 출력 후 사용자 응답을 VAR에 저장
#
# 종료 시 캡처된 값들을 에이전트가 파싱할 수 있도록 KEY=VALUE 형식으로 출력합니다.
# 로그인 등 비밀 입력은 capture하지 말고 step으로 사용자에게 맡기세요.

set -euo pipefail

step() {
  printf '\n>>> %s\n' "$1"
  read -r -p "    [완료 후 Enter] " _
}

capture() {
  local var="$1" question="$2" answer
  printf '\n>>> %s\n' "$question"
  read -r -p "    > " answer
  printf -v "$var" '%s' "$answer"
}

# --- 아래 구간을 편집하세요 ------------------------------------------------

step "브라우저에서 http://localhost:3000 을 열고 로그인하세요."

capture ERRORED "'내보내기(Export)' 버튼을 클릭하세요. 에러가 발생했나요? (y/n)"

capture ERROR_MSG "표시된 에러 메시지를 붙여넣어 주세요 (없으면 'none'):"

# --- 위 구간을 편집하세요 --------------------------------------------------

printf '\n--- Captured ---\n'
printf 'ERRORED=%s\n' "$ERRORED"
printf 'ERROR_MSG=%s\n' "$ERROR_MSG"
