# 이슈 트래커: Forgejo / Gitea

Forgejo(또는 Gitea) Issues를 사용하며 `gt` CLI를 우선하고 미설치 시 `tea`로 폴백합니다.

## 기본 명령 (`gt` 우선)

- 생성: `gt issue create --title "..." --body "..."` (여러 줄은 heredoc 또는 `--body-file -`)
- 조회·목록: `gt issue view <n> --json number,title,body,labels,comments` / `gt issue list --state open --json number,title,body,labels,comments --jq '[.[] | {number, title, body, labels: [.labels[].name], comments}]'`
- 상위-하위 연결: 상위 본문 체크리스트 `- [ ] #<child>`, 하위 첫머리 `Part of #<parent>`
- 블로킹: `gt issue create --blocked-by <n>` / `gt issue edit <child> --add-blocked-by <blocker>` (해제 `--remove-blocked-by`; 미지원 인스턴스는 첫머리 `선행 이슈: #<n>`). 열린 블로커 수: `gt issue view <n> --json blocked_by --jq '[.blocked_by[] | select(.state == "open")] | length'`
- 댓글·라벨·담당·닫기: `gt issue comment <n> --body "..." [--attachment <file>]`, `gt issue edit <n> --add-label "..."`/`--remove-label "..."` (없는 라벨은 `gt label create "..."` 선행), `gt issue edit <n> --add-assignee @me`, `gt issue comment <n> --body "..."` 후 `gt issue close <n>` (열린 이슈는 `--comment` 가능)
- 세션 첫 이슈 생성 전 `gt repo view --json full_name`으로 대상 저장소를 확인합니다(`dungsil/skills`에 등록 금지).
- `tea` 폴백: `tea issues create --title "..." --description "..."`, `tea issues <n> --comments`, `tea issues ls --state open -o json`, `tea comment <n> "..."`, `tea issues edit <n> --add-labels "..."`, `tea issues close <n>`, `tea labels create --name "..." --color "#428BCA"` (`--color` 필수).

## 이슈 분류 표면으로서의 Pull Request

**PRs as a request surface: no.** _(외부 PR을 기능 요청으로 취급하면 `yes`로 변경; `/triage`가 참조. `yes`일 때는 `gt pr view`/`diff`/`comment`/`edit`/`close` 및 `gt api --paginate 'repos/{owner}/{repo}/pulls?state=open'`으로 외부 PR 필터링. `#n` 공유 번호 공간이므로 `gt pr view n` 후 실패 시 `gt issue view n` 확인.)_

## PR 리뷰 스레드 답글

인라인 리뷰 지적은 일반 PR 코멘트로 몰아 달지 말고 원 스레드에 답합니다(요약 리뷰만 일반 PR 코멘트):

1. 조회: `gt pr review comments <pr> --json id,path,line,old_line,review_id`
2. 1순위: `gt pr review reply <pr> <comment-id> --body-file <file>`
3. 폴백(Forgejo 17 / `gitea-1.22` HTTP 405): `POST /api/v1/repos/{owner}/{repo}/pulls/{pr}/reviews/{review_id}/comments`에 `{ "path", "new_position": <line> (또는 old_position), "body" }` 전송. 새 리뷰(`gt pr review --comments-file`) 생성 금지.
4. 확인: 1번 재실행으로 `review_id`와 `path:line` 일치 확인.

### 리뷰 반영 흐름 (중간 확인 없이 끝까지)

1. 지적별 반영(가능하면 재현 테스트 선행) → 관련 빌드·테스트 통과 → 커밋.
2. `git ls-remote origin refs/heads/<branch>`로 head 변동 확인(움직였으면 푸시 중단 후 보고) → 일반 푸시(force push 금지).
3. 지적마다 원 스레드 답글 작성 → `gt pr review request <pr> --reviewer <리뷰어>` 후 `gt pr view <pr> --json reviewers` 확인 → 사용자에게 일괄 보고.
4. 스레드 resolve는 API 미지원이므로 생략, 승인이어도 자동 병합 금지, 동의 불가 항목은 스레드에 이유만 답하고 진행(방향 자체가 모호할 때만 1개 질문).

## 위키 게시 및 웨이파인더

- **위키**: `git remote get-url origin`의 `.git` 제거 후 `.wiki.git`을 `mktemp -d`에 클론해 `<주제-slug>.md` 커밋·푸시 후 삭제. 실패 시 브랜치 커밋 대신 새 이슈로 게시.
- **웨이파인더**: 맵은 `유형:지도` 단일 이슈(`참고 사항`/`지금까지의 결정`/`구체화 전 항목`), 하위 티켓은 체크리스트 + `Part of #<map>` + `유형:조사|프로토타입|논의|작업`. 프런티어는 담당자 없음(`--no-assignee`) + 열린 블로커 `0`인 첫 하위 티켓. 첫 쓰기로 `gt issue edit <n> --add-assignee @me`, 해결 시 댓글+종료 후 맵의 `지금까지의 결정` 갱신.
