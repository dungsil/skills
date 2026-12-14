# 이슈 트래커: GitHub

이 저장소의 이슈와 스펙은 GitHub Issues에서 관리합니다. 모든 작업에 `gh` CLI를 사용하세요.

origin 원격이 연결되어 있지 않은 작업 공간에서는 `gh` 명령에 `-R <owner>/<repo>`로 대상 저장소를 명시하세요.

## 컨벤션

- **이슈 생성**: `gh issue create --title "..." --body "..."`. 여러 줄 본문은 heredoc이나 `--body-file`을 사용하세요.
- **이슈 조회**: `gh issue view <number> --json number,title,body,labels,comments`.
- **이슈 목록 조회**: 적절한 `--label`, `--state` 필터와 함께 `gh issue list --state open --json number,title,body,labels,comments --jq '[.[] | {number, title, body, labels: [.labels[].name], comments: [.comments[].body]}]'`를 실행하세요.
- **상위 이슈의 하위 이슈(sub-issue)로 연결**: `gh issue create --parent <parent> ...` 또는 생성 후 `gh issue edit <parent> --add-sub-issue <child>` (`gh` 2.94+). 구버전 `gh`에서는 `gh api --method POST repos/<owner>/<repo>/issues/<parent>/sub_issues -F sub_issue_id=<child-db-id>`(아래 **블로킹**과 동일한 숫자형 데이터베이스 ID 사용)를 실행하세요. 하위 이슈 기능을 사용할 수 없는 저장소라면 하위 이슈 본문 첫머리에 `Part of #<parent>`를 적으세요.
- **블로킹 (의존성)**: GitHub의 **네이티브 이슈 의존성**을 표준 표현으로 사용합니다. `gh issue create --blocked-by <n>,<n> ...` 또는 `gh issue edit <child> --add-blocked-by <blocker>` (`gh` 2.94+)로 연결하세요. 구버전 `gh`에서는 `gh api --method POST repos/<owner>/<repo>/issues/<child>/dependencies/blocked_by -F issue_id=<blocker-db-id>`를 사용합니다(여기서 `<blocker-db-id>`는 `#번호`나 `node_id`가 아니라 `gh api repos/<owner>/<repo>/issues/<n> --jq .id`로 조회한 숫자형 **데이터베이스 ID**입니다). 네이티브 의존성을 쓸 수 없는 환경에서는 하위 이슈 본문 첫머리에 `선행 이슈: #<n>, #<n>` 줄로 폴백하세요. 모든 블로커가 닫히면 티켓의 블로킹이 해제됩니다.
- **열린 블로커 수 확인**: `gh api repos/<owner>/<repo>/issues/<n> --jq .issue_dependencies_summary.blocked_by` (열린 블로커 수만 반환하며 `0`이면 바로 착수 가능). `gh issue view <n> --json blockedBy`는 닫힌 블로커도 함께 반환하므로 `--jq '[.blockedBy.nodes[] | select(.state == "OPEN")] | length'`로 필터링하세요.
- **이슈 댓글 작성**: `gh issue comment <number> --body "..."`. 이미지·동영상은 `--attach <파일>`로 첨부합니다(여러 파일은 플래그 반복).
- **라벨 추가 / 제거**: `gh issue edit <number> --add-label "..."` / `--remove-label "..."`. 이슈·PR에 라벨을 붙일 때(이슈 생성 시 `--label` 포함) 트래커에 아직 없는 라벨이면 먼저 `gh label create "..."`로 생성합니다.
- **담당자 지정 (할당)**: `gh issue edit <number> --add-assignee @me`.
- **이슈 닫기**: `gh issue comment <number> --body "..."`로 설명을 먼저 남긴 뒤 `gh issue close <number>`로 닫으세요. 이미 닫힌 이슈에 `gh issue close --comment`를 실행하면 댓글이 누락된 채 종료 코드 `0`으로 끝납니다.

저장소는 `git remote -v`에서 추론하며, 클론 내부에서 실행하면 `gh`가 자동으로 감지합니다.

이슈는 반드시 사용자의 대상 작업 저장소에만 등록하세요. 사용자가 직접 소유하고 작업 중인 경우가 아니라면 이 스킬의 출처 저장소인 `dungsil/skills`에 이슈를 등록하지 마세요. 포크(fork) 저장소에서는 `gh`의 기본 대상이 업스트림 원본 저장소로 잡힐 수 있으므로, 세션에서 첫 `gh issue create`를 실행하기 전에 `gh repo view --json nameWithOwner`로 대상을 확인하고 사용자의 저장소가 아니면 먼저 확인을 받으세요.

## 이슈 분류 표면으로서의 Pull Request

**PRs as a request surface: no.** _(외부 PR을 기능 요청으로 취급하는 저장소라면 `yes`로 변경하세요. `/triage` 스킬이 이 플래그를 읽습니다.)_

`yes`로 설정된 경우 PR도 이슈와 동일한 라벨·상태 흐름을 따르며 `gh pr` 명령을 사용합니다:

- **PR 조회**: `gh pr view <number>`, 그다음 `gh pr view <number> --comments`(비-TTY 환경에서 `--comments`는 본문 없이 댓글만 출력함), 변경분 확인은 `gh pr diff <number>`.
- **이슈 분류 대상 외부 PR 목록**: `gh api --paginate 'repos/{owner}/{repo}/pulls?state=open' --jq '.[] | select(.author_association | IN("OWNER","MEMBER","COLLABORATOR") | not) | {number, title, author: .user.login, author_association, labels: [.labels[].name]}'`.
- **댓글 / 라벨 / 닫기**: `gh pr comment`, `gh pr edit --add-label`/`--remove-label`, `gh pr close`.

GitHub는 이슈와 PR이 번호 공간을 공유하므로 `#42`만 주어지면 둘 중 하나일 수 있습니다. `gh pr view 42`로 먼저 확인하고 실패하면 `gh issue view 42`로 폴백하세요.

## PR 리뷰에 답하기

인라인 리뷰 지적에는 **그 지적의 스레드에 답글로** 답합니다. 여러 지적의 답을 `gh pr comment`나 이슈 코멘트 API(`repos/{owner}/{repo}/issues/<n>/comments`) 하나로 몰아 달지 마세요. 스레드는 답이 없는 채 남아 미해결로 보이고, 리뷰어는 어느 답이 어느 지적에 대한 것인지 직접 맞춰 봐야 합니다. 답할 방법을 모르면 짐작으로 일반 코멘트를 달지 말고 아래 순서대로 확인하세요.

1. **스레드 찾기**: `gh api --paginate repos/{owner}/{repo}/pulls/<pr>/comments --jq '.[] | select(.in_reply_to_id == null) | {id, path, line, original_line, body}'`
   - 루트 코멘트(`in_reply_to_id == null`)의 `id`를 사용합니다. 답글에 대한 답글은 지원되지 않습니다.
2. **답글**: `gh api --method POST repos/{owner}/{repo}/pulls/<pr>/comments/<comment-id>/replies -F body=@<file>` (짧은 평문은 `-f body="..."`)
   - **하지 말 것**: `gh pr review --comment`나 `in_reply_to` 없이 새 리뷰 코멘트를 만드는 방법. 같은 줄이어도 원 스레드에 답이 달리지 않고 새 스레드나 일반 코멘트가 생깁니다. GraphQL `addPullRequestReviewThreadReply`는 pending 리뷰에 붙어 제출 전까지 보이지 않을 수 있으므로 REST 답글 엔드포인트를 우선합니다.
3. **확인**: `gh api --paginate repos/{owner}/{repo}/pulls/<pr>/comments --jq '.[] | select(.in_reply_to_id == <comment-id>) | {id, path, line, in_reply_to_id}'`로 답글의 `in_reply_to_id`가 원 코멘트 `id`와 일치하는지 봅니다.
4. **스레드 해결(resolve)**: 반영을 마친 스레드는 GraphQL로 해결합니다(REST 코멘트 `id`와 일치하는 `comments.nodes[].databaseId`를 가진 스레드의 `id`(`PRRT_...`)를 사용하며, 코멘트 `node_id`(`PRRC_...`)가 아님에 주의).
   - 스레드 ID 조회: `gh api graphql --paginate -f query='query($owner: String!, $repo: String!, $pr: Int!, $endCursor: String) { repository(owner: $owner, name: $repo) { pullRequest(number: $pr) { reviewThreads(first: 100, after: $endCursor) { nodes { id isResolved comments(first: 100) { nodes { databaseId } } } pageInfo { hasNextPage endCursor } } } } }' -f owner="{owner}" -f repo="{repo}" -F pr=<pr>`
   - 해결: `gh api graphql -f threadId="<thread-id>" -f query='mutation($threadId: ID!) { resolveReviewThread(input: {threadId: $threadId}) { thread { isResolved } } }'` (`isResolved: true` 확인)

리뷰 본문(인라인이 아닌 요약)에 대한 답이나 전체 요약만 일반 PR 코멘트로 답니다.

### 리뷰 반영 흐름 (사용자 확인 없이 끝까지)

변경 요청 리뷰를 받으면 아래 단계를 **중간에 사용자 확인을 받지 않고** 이어서 진행합니다. 사용자는 단계마다 확인하지 않고, 끝난 뒤 결과 전체를 한 번 확인합니다. 단계 사이에 "진행할까요?"라고 묻지 마세요.

1. 지적 하나하나를 반영합니다(가능하면 재현 테스트를 먼저 씁니다).
2. 관련 빌드·테스트를 모두 실행해 통과를 확인합니다.
3. 커밋합니다.
4. PR head를 다시 확인합니다(`git ls-remote origin refs/heads/<branch>`). 리뷰를 받은 head에서 움직였으면 푸시하지 말고 사용자에게 알립니다.
5. 푸시합니다(force push 금지).
6. 지적마다 원 스레드에 답글을 달고 반영을 마친 스레드는 해결(resolve)합니다(위 1~4번 절차). 무엇을 바꿨는지, 어떤 테스트로 확인했는지, 못 한 것이 있으면 그 사실을 적습니다.
7. 리뷰를 다시 요청합니다: `gh pr edit <pr> --add-reviewer <리뷰어>`. 그다음 `gh pr view <pr> --json reviewRequests`로 요청이 들어갔는지 확인합니다.
8. 사용자에게 한 번에 보고합니다. 반영 내용, 테스트 결과, 커밋, 답글 링크, 재요청 여부를 담습니다.

이 흐름에서 하지 않는 것:

- 리뷰가 승인이어도 병합하지 않습니다.
- 지적에 동의하지 않거나 반영할 수 없으면 그 스레드에 이유를 답하고 해결하지 않은 채 넘어갑니다. 반영 방향 자체가 모호할 때만 멈추고 사용자에게 한 가지를 묻습니다.

## 위키 게시 (Wiki)

`research` 스킬 등에서 관련 이슈가 없을 때 저장소 위키에 문서를 게시하는 절차입니다:

1. `gh repo view --json hasWikiEnabled,url --jq '{wiki: .hasWikiEnabled, url: .url}'`로 위키 활성화 여부와 저장소 URL을 확인합니다.
2. 위키가 활성화되어 있으면 시스템 임시 디렉터리(`mktemp -d`)에 `<url>.wiki.git`을 클론하고 `<주제-slug>.md` 파일을 작성·갱신한 뒤 커밋·푸시하고 임시 디렉터리를 삭제합니다. (위키가 비어 있어 첫 클론이 실패하면 GitHub 웹에서 첫 위키 페이지를 한 번 초기화해야 합니다.)
3. 위키가 비활성화되어 있거나 위키 푸시에 실패하면 브랜치에 커밋하지 말고 새 GitHub 이슈를 생성해 조사 결과를 게시하고 그 URL을 알립니다.

## 스킬에서 "이슈 트래커에 게시(publish to the issue tracker)"라고 할 때

GitHub 이슈를 생성합니다.

## 스킬에서 "관련 티켓 조회(fetch the relevant ticket)"라고 할 때

위의 **이슈 조회** 방식으로 읽습니다.

## Wayfinding 작업

`/wayfinder`에서 사용합니다. **맵(map)** 은 단일 이슈이고, 각 티켓은 그 **하위(child)** 이슈입니다.

- **맵(Map)**: [issue-labels.md](./issue-labels.md)의 `유형:지도`가 붙은 단일 이슈로, `참고 사항` / `지금까지의 결정` / `구체화 전 항목` 본문을 담습니다. `gh issue create --label`에 그 라벨을 지정합니다.
- **하위 티켓(Child ticket)**: GitHub 하위 이슈로 맵에 연결된 이슈입니다(**상위 이슈의 하위 이슈로 연결** 참고). 하위 이슈 기능이 비활성화된 곳에서는 맵 본문의 체크리스트에 추가하고 하위 이슈 본문 첫머리에 `Part of #<map>`을 적습니다. 유형별 라벨은 [issue-labels.md](./issue-labels.md)의 `유형:조사`, `유형:프로토타입`, `유형:논의`, `유형:작업`을 사용하며, 클레임되면 작업자에게 할당됩니다.
- **블로킹(Blocking)**: 위의 **블로킹** 규칙을 따릅니다.
- **프런티어 조회(Frontier query)**: 맵의 열린 하위 이슈 중 담당자가 없고 열린 블로커가 없는 항목을 맵 순서대로 나열해 첫 번째 항목을 선택합니다. `gh api --paginate repos/{owner}/{repo}/issues/<map>/sub_issues --jq '.[] | select(.state == "open" and (.assignees | length) == 0 and .issue_dependencies_summary.blocked_by == 0) | "#\(.number) \(.title)"'`. 하위 이슈 기능이 없다면 맵의 체크리스트에서 읽되, 담당자가 있거나 `선행 이슈` 줄(레거시 `Blocked by` 줄 포함)에 열린 이슈가 있는 항목은 제외합니다.
- **클레임(Claim)**: 세션의 첫 쓰기 작업으로 `gh issue edit <n> --add-assignee @me`를 실행합니다.
- **해결(Resolve)**: `gh issue comment <n> --body "<answer>"`로 답변을 남기고 `gh issue close <n>`으로 닫은 뒤, 맵 이슈의 `지금까지의 결정`에 요약 및 링크를 추가합니다.
