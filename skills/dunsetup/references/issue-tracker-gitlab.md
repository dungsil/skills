# 이슈 트래커: GitLab

이 저장소의 이슈와 스펙은 GitLab Issues에서 관리합니다. 모든 작업에 [`glab`](https://gitlab.com/gitlab-org/cli) CLI를 사용하세요.

## 컨벤션

- **이슈 생성**: `glab issue create --title "..." --description "..."`. 여러 줄 설명은 heredoc을 사용하세요. 에디터를 열려면 `--description -`를 전달합니다.
- **이슈 조회**: `glab issue view <number> --comments`. 기계 판독용 출력은 `-F json`을 사용하세요.
- **이슈 목록 조회**: 적절한 `--label` 필터와 함께 `glab issue list -O json`을 실행하세요.
- **상위 이슈의 하위 항목(태스크) 생성·연결**: GitLab에서 상위 이슈(스펙, 웨이파인더 맵 등)의 하위 항목으로 들어가는 항목은 일반 이슈(`issue`)가 아니라 **태스크(`task`)** 로 생성해 하위 항목(Child items)으로 등록합니다.
  - 생성과 동시에 연결: `glab work-items create --type task --title "..." --description "..." --parent <parent>` (여러 줄 설명은 `--description-file -`로 표준 입력 전달, 생성된 `iid` 확인은 `-F json`). 이미 생성된 태스크를 연결할 때는 `glab work-items update <child> --parent <parent>`를 실행합니다.
  - 라벨·조회·수정·닫기: `glab work-items create`는 `--label` 플래그를 받지 않으므로 생성 후 `glab issue update <task-iid> --label "..."`로 라벨을 붙입니다. 태스크도 프로젝트 내 이슈 번호 공간(`#<iid>`)을 공유하므로 조회·댓글·라벨·담당자 지정·닫기는 `glab issue view`/`note`/`update`/`close`를 그대로 사용합니다.
  - 구버전 `glab` 폴백(`glab work-items` 또는 `--parent` 미지원 시): `glab api graphql`로 `namespace(fullPath: ...)`에서 `workItemTypes(name: TASK) { nodes { id } }`와 상위 이슈 `workItem(iid: "<parent>") { id }`를 조회한 뒤, `workItemCreate` 뮤테이션(`namespacePath`, `workItemTypeId`, `title`, `descriptionWidget: { description }`, `hierarchyWidget: { parentId }`)으로 태스크를 생성해 연결합니다(기존 태스크 연결은 `workItemUpdate`의 `hierarchyWidget: { parentId }`).
  - 태스크/워크 아이템 계층을 지원하지 않는 구버전 GitLab 인스턴스에서만 설명 첫머리에 `Part of #<parent>`를 적고 `glab issue create --linked-issues <parent> --link-type relates_to`로 폴백합니다.
- **하위 항목 조회**: `glab api graphql -F fullPath=:fullpath -f iid="<parent>" -f query='query($fullPath: ID!, $iid: String!) { project(fullPath: $fullPath) { workItem(iid: $iid) { widgets { ... on WorkItemWidgetHierarchy { children { nodes { iid title state workItemType { name } widgets { ... on WorkItemWidgetLabels { labels { nodes { title } } } ... on WorkItemWidgetAssignees { assignees { nodes { username } } } ... on WorkItemWidgetLinkedItems { linkedItems { nodes { linkType workItem { iid state } } } } } } } } } } } }'`로 상위 이슈에 등록된 하위 태스크를 조회합니다.
- **블로킹 (의존성)**: GitLab의 **네이티브 블로킹 링크**를 표준 표현으로 사용합니다. 노트에서 `/blocked_by #<n>` 퀵 액션을 게시해 추가하세요(`glab issue note <child> --message "/blocked_by #<blocker>"`). 네이티브 블로킹 링크는 유료 티어 기능이므로 무료 티어나 미지원 환경에서는 설명 첫머리에 `선행 이슈: #<n>, #<n>` 줄로 폴백하세요. 모든 블로커가 닫히면 티켓의 블로킹이 해제됩니다.
- **이슈 댓글 작성**: `glab issue note <number> --message "..."`. GitLab에서는 댓글을 "note"라고 부릅니다. 파일은 `--attach <파일>`로 첨부합니다(여러 파일은 플래그 반복).
- **라벨 추가 / 제거**: `glab issue update <number> --label "..."` / `--unlabel "..."`. 여러 라벨은 쉼표로 구분하거나 플래그를 반복해 지정합니다. 이슈·MR에 라벨을 붙일 때(이슈 생성 시 `--label` 포함) 트래커에 아직 없는 라벨이면 먼저 `glab label create --name "..."`로 생성합니다.
- **담당자 지정 (할당)**: `glab issue update <number> --assignee @me`.
- **이슈 닫기**: `glab issue close <number>`. `glab issue close`는 종료 댓글 옵션을 받지 않으므로, 먼저 `glab issue note <number> --message "..."`로 설명을 남긴 뒤 닫으세요.
- **머지 리퀘스트(Merge Request)**: GitLab에서는 PR을 "merge request(MR)"라고 부릅니다. `gh pr ...`에서 `pr` 대신 `mr`을, `comment`/`--body` 대신 `note`/`--message`를 쓰는 형태로 `glab mr create`, `glab mr view`, `glab mr note` 등을 사용하세요.

저장소는 `git remote -v`에서 추론하며, 클론 내부에서 실행하면 `glab`이 자동으로 감지합니다.

## 이슈 분류 표면으로서의 Merge Request

**MRs as a request surface: no.** _(외부 머지 리퀘스트를 기능 요청으로 취급하는 저장소라면 `yes`로 변경하세요. `/triage` 스킬이 이 플래그를 읽습니다.)_

`yes`로 설정된 경우 MR도 이슈와 동일한 라벨·상태 흐름을 따르며 `glab mr` 명령을 사용합니다:

- **MR 조회**: `glab mr view <number> --comments`, 변경분 확인은 `glab mr diff <number>`.
- **이슈 분류 대상 외부 MR 목록**: `glab mr list -O json`을 실행한 뒤 작성자가 프로젝트 멤버/소유자가 아닌 외부 기여자의 MR만 필터링합니다.
- **댓글 / 라벨 / 닫기**: `glab mr note`, `glab mr update --label`/`--unlabel`, `glab mr close`.

GitHub와 달리 GitLab은 이슈(`#42`)와 MR(`!42`)의 번호 공간이 분리되어 있습니다.

## 위키 게시 (Wiki)

`research` 스킬 등에서 관련 이슈가 없을 때 저장소 위키에 문서를 게시하는 절차입니다:

1. `glab api --method POST projects/:id/wikis -f title="<주제-slug>" -f content="<본문>"`(기존 페이지 갱신은 `--method PUT projects/:id/wikis/<slug>`)로 위키 페이지를 생성·갱신합니다. 본문이 길거나 파일 기반 편집이 필요하면 시스템 임시 디렉터리(`mktemp -d`)에 `<repo-url>.wiki.git`을 클론해 `<주제-slug>.md`를 커밋·푸시한 뒤 임시 디렉터리를 삭제합니다.
2. 위키가 비활성화되어 있거나 API·푸시에 실패하면 브랜치에 커밋하지 말고 새 GitLab 이슈를 생성해 조사 결과를 게시하고 그 URL을 알립니다.

## 스킬에서 "이슈 트래커에 게시(publish to the issue tracker)"라고 할 때

GitLab 이슈를 생성합니다.

## 스킬에서 "관련 티켓 조회(fetch the relevant ticket)"라고 할 때

`glab issue view <number> --comments`를 실행합니다.

## Wayfinding 작업

`/wayfinder`에서 사용합니다. **맵(map)** 은 단일 이슈이고, 각 티켓은 그 **하위 항목(태스크)** 입니다.

- **맵(Map)**: [issue-labels.md](./issue-labels.md)의 `유형:지도`가 붙은 단일 이슈로, `참고 사항` / `지금까지의 결정` / `구체화 전 항목` 본문을 담습니다. `glab issue create --label`에 그 라벨을 지정합니다. (네이티브 에픽을 지원하는 GitLab 티어에서는 에픽을 맵으로 쓸 수도 있으나, 라벨이 붙은 이슈는 모든 환경에서 동작합니다.)
- **하위 티켓(Child ticket)**: 위의 **상위 이슈의 하위 항목(태스크) 생성·연결** 규칙에 따라 이슈가 아닌 **태스크(`task`)** 로 생성해 맵의 하위 항목으로 등록합니다(`glab work-items create --type task --parent <map> ...` 실행 후 `glab issue update <n> --label "..."`로 유형별 라벨 부착). 유형별 라벨은 [issue-labels.md](./issue-labels.md)의 `유형:조사`, `유형:프로토타입`, `유형:논의`, `유형:작업`을 사용하며, 클레임되면 작업자에게 할당됩니다.
- **블로킹(Blocking)**: 위의 **블로킹** 규칙을 따릅니다.
- **프런티어 조회(Frontier query)**: 위의 **하위 항목 조회**로 맵의 하위 태스크를 조회해 [issue-labels.md](./issue-labels.md)의 `유형:조사`, `유형:프로토타입`, `유형:논의`, `유형:작업`이 붙은 열린(`OPEN`) 항목을 추린 뒤, 열린 블로커(`WorkItemWidgetLinkedItems`의 `blocked_by`/`is_blocked_by` 대상이나 `glab api projects/:id/issues/<child-iid>/links`의 `is_blocked_by` 대상이 열려 있거나 `선행 이슈` 줄(레거시 `Blocked by` 줄 포함)의 항목이 열려 있는 경우) 또는 담당자가 있는 항목을 제외하고 맵 순서상 첫 번째 항목을 선택합니다. 워크 아이템 계층을 지원하지 않는 환경에서는 `glab api projects/:id/issues/<map>/links`로 폴백합니다.
- **클레임(Claim)**: 세션의 첫 쓰기 작업으로 `glab issue update <n> --assignee @me`를 실행합니다.
- **해결(Resolve)**: `glab issue note <n> --message "<answer>"`로 답변을 남기고 `glab issue close <n>`으로 닫은 뒤, 맵 이슈의 `지금까지의 결정`에 요약 및 링크를 추가합니다.
