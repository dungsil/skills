# 이슈 트래커: GitLab

GitLab Issues를 사용하며 `glab` CLI로 작업합니다(GitLab에서는 댓글을 note, PR을 MR로 표기).

## 기본 명령

- 생성·조회·목록: `glab issue create --title "..." --description "..."`, `glab issue view <n> --comments` (`-F json`), `glab issue list -O json`
- 하위 항목(태스크) 연결: 상위 이슈(스펙·웨이파인더 맵)의 하위는 일반 이슈가 아니라 **태스크(`task`)**로 생성합니다: `glab work-items create --type task --title "..." --description "..." --parent <parent>` (`--description-file -`, `-F json`; 기존 태스크는 `glab work-items update <child> --parent <parent>`). `--label` 미지원이므로 생성 후 `glab issue update <iid> --label "..."`로 부착. 구버전은 GraphQL `workItemCreate`/`workItemUpdate`의 `hierarchyWidget: { parentId }`, 계층 미지원 인스턴스만 `Part of #<parent>` + `--linked-issues <parent> --link-type relates_to`.
- 하위 항목 조회: `glab api graphql -F fullPath=:fullpath -f iid="<parent>"`로 `WorkItemWidgetHierarchy { children { nodes { iid title state workItemType { name } widgets { ... on WorkItemWidgetLabels ... WorkItemWidgetAssignees ... WorkItemWidgetLinkedItems } } } }` 조회.
- 블로킹: `glab issue note <child> --message "/blocked_by #<blocker>"` (유료 티어 기능; 미지원 시 설명 첫머리 `선행 이슈: #<n>`).
- 댓글·라벨·담당·닫기: `glab issue note <n> --message "..." [--attach <file>]`, `glab issue update <n> --label "..."`/`--unlabel "..."` (없는 라벨은 `glab label create --name "..."` 선행), `glab issue update <n> --assignee @me`. `glab issue close <n>`은 댓글 옵션이 없으므로 반드시 `note` 후 닫기.
- 세션 첫 이슈 생성 전 대상 저장소를 확인합니다(`dungsil/skills`에 등록 금지).

## 이슈 분류 표면으로서의 Merge Request

**MRs as a request surface: no.** _(외부 MR을 기능 요청으로 취급하면 `yes`로 변경; `/triage`가 참조. `yes`일 때는 `glab mr view`/`diff`/`note create --resolvable=false`/`update`/`close` 및 `glab mr list -O json`에서 외부 기여자 MR 필터링. GitLab은 이슈 `#n`과 MR `!n`의 번호 공간이 분리됨.)_

## MR 리뷰 스레드 답글

인라인 리뷰 지적은 일반 MR 노트로 몰아 달지 말고 원 스레드(discussion)에 답합니다(요약 리뷰만 일반 MR 노트: `glab mr note create <mr> --resolvable=false -m "..."`):

1. 조회: `glab api --paginate projects/:id/merge_requests/<mr>/discussions | jq '.[] | select(.individual_note == false) | {discussion_id: .id, path: .notes[0].position.new_path, line: .notes[0].position.new_line, old_line: .notes[0].position.old_line, body: .notes[0].body}'`
2. 1순위: `glab mr note create <mr> --reply <discussion-id> -m "..."`
3. 폴백·파일 본문: `glab api --method POST projects/:id/merge_requests/<mr>/discussions/<discussion-id>/notes -F body=@<file>` (`--reply` 없는 `glab mr note create`나 `.../notes` 직접 전송 금지).
4. 확인·해결: 해당 `discussion_id`에 답글 추가 확인 후 `glab api --method PUT projects/:id/merge_requests/<mr>/discussions/<discussion-id> -f resolved=true` (또는 `glab mr note resolve <mr> <discussion-id>`).

### 리뷰 반영 흐름 (중간 확인 없이 끝까지)

1. 지적별 반영(가능하면 재현 테스트 선행) → 관련 빌드·테스트 통과 → 커밋.
2. `git ls-remote origin refs/heads/<branch>`로 head 변동 확인(움직였으면 푸시 중단 후 보고) → 일반 푸시(force push 금지).
3. 지적마다 원 스레드 답글·해결 → `glab mr note create <mr> --resolvable=false --message "/request_review @<리뷰어>"` (`--resolvable=false`로 일반 노트 게시, 기본값은 해결 대상 스레드; `glab mr update --reviewer`는 재요청 미트리거; 퀵 액션 미지원 시 GraphQL `mergeRequestReviewerRereview`) 후 GraphQL `reviewers { nodes { username mergeRequestInteraction { reviewState } } }`에서 `UNREVIEWED` 확인 → 사용자에게 일괄 보고.
4. 승인이어도 자동 병합 금지, 동의 불가 항목은 스레드에 이유만 답하고 미해결 상태로 진행(방향 자체가 모호할 때만 1개 질문).

## 위키 게시 및 웨이파인더

- **위키**: `glab api --method POST projects/:id/wikis -f title="<주제-slug>" -f content="<본문>"` (갱신은 `PUT .../wikis/<slug>`; 길면 `<repo-url>.wiki.git`을 `mktemp -d`에 클론해 커밋·푸시 후 삭제). 실패 시 브랜치 커밋 대신 새 이슈로 게시.
- **웨이파인더**: 맵은 `유형:지도` 단일 이슈(`참고 사항`/`지금까지의 결정`/`구체화 전 항목`), 하위 티켓은 **태스크(`task`)**로 생성·연결 + `유형:조사|프로토타입|논의|작업`. 프런티어는 하위 항목 중 `OPEN` + 담당자 없음 + 열린 블로커 없음(`WorkItemWidgetLinkedItems`·`links`·`선행 이슈` 확인)인 첫 항목. 첫 쓰기로 `--assignee @me`, 해결 시 `note`+`close` 후 맵의 `지금까지의 결정` 갱신.
