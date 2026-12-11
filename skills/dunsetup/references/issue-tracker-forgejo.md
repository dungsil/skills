# 이슈 트래커: Forgejo / Gitea

이 저장소의 이슈와 스펙은 Forgejo(또는 Gitea) Issues에서 관리합니다. 작업 시 Gitea CLI(`gt`)를 우선 사용하고, `gt`가 설치되어 있지 않은 환경에서는 `tea` CLI로 폴백하세요.

## 컨벤션 (`gt` 우선)

- **이슈 생성**: `gt issue create --title "..." --body "..."`. 여러 줄 본문은 heredoc이나 `--body-file -`를 사용하세요.
- **이슈 조회**: `gt issue view <number> --json number,title,body,labels,comments` (또는 읽기용 출력으로 `gt issue view <number> --comments`).
- **이슈 목록 조회**: 적절한 `--label`, `--state` 필터와 함께 `gt issue list --state open --json number,title,body,labels,comments --jq '[.[] | {number, title, body, labels: [.labels[].name], comments}]'`를 실행하세요.
- **상위-하위 이슈 연결**: 상위 이슈 본문의 체크리스트(`- [ ] #<child>`)에 하위 이슈를 추가하고, 하위 이슈 본문 첫머리에 `Part of #<parent>`를 적으세요.
- **블로킹 (의존성)**: Forgejo/Gitea의 **네이티브 이슈 의존성**을 표준 표현으로 사용합니다. `gt issue create --blocked-by <n> ...` 또는 `gt issue edit <child> --add-blocked-by <blocker>`로 블로커를 등록하세요(해제는 `--remove-blocked-by`). 인스턴스에서 의존성 기능이 비활성화되어 있다면 하위 이슈 본문 첫머리에 `선행 이슈: #<n>, #<n>` 줄로 폴백하세요. 모든 블로커가 닫히면 티켓의 블로킹이 해제됩니다.
- **열린 블로커 수 확인**: `gt issue view <n> --json blocked_by --jq '[.blocked_by[] | select(.state == "open")] | length'` (`0`이면 바로 착수 가능).
- **이슈 댓글 작성**: `gt issue comment <number> --body "..."`. 파일은 `--attachment <파일>`로 첨부합니다(여러 파일은 플래그 반복).
- **라벨 추가 / 제거**: `gt issue edit <number> --add-label "..."` / `--remove-label "..."`. 이슈·PR에 라벨을 붙일 때(이슈 생성 시 `--label` 포함) 트래커에 아직 없는 라벨이면 먼저 `gt label create "..."`로 생성합니다.
- **담당자 지정 (할당)**: `gt issue edit <number> --add-assignee @me`.
- **이슈 닫기**: `gt issue comment <number> --body "..."`로 설명을 남긴 뒤 `gt issue close <number>`를 실행하세요(열린 이슈에서는 `gt issue close <number> --comment "..."`도 가능).

저장소는 `git remote -v`에서 추론하며, 클론 내부에서 실행하면 `gt`가 자동으로 감지합니다. 세션에서 첫 이슈를 생성하기 전에 `gt repo view --json full_name`으로 대상 저장소가 맞는지 확인하고, 사용자의 작업 대상이 아닌 `dungsil/skills` 저장소에는 이슈를 등록하지 마세요.

### `tea` CLI 폴백 (`gt` 미설치 시)

- **이슈 생성**: `tea issues create --title "..." --description "..."`
- **이슈 조회 / 목록**: `tea issues <number> --comments`, `tea issues ls --state open -o json`
- **댓글 / 라벨 / 닫기**: `tea comment <number> "..."`, `tea issues edit <number> --add-labels "..."`, `tea issues close <number>`
- **라벨 생성**: 트래커에 아직 없는 라벨을 붙이기 전에 `tea labels create --name "..." --color "#428BCA"`로 생성합니다(`tea`는 `--color`를 생략하면 실패합니다).

## 이슈 분류 표면으로서의 Pull Request

**PRs as a request surface: no.** _(외부 PR을 기능 요청으로 취급하는 저장소라면 `yes`로 변경하세요. `/triage` 스킬이 이 플래그를 읽습니다.)_

`yes`로 설정된 경우 PR도 이슈와 동일한 라벨·상태 흐름을 따르며 `gt pr` 명령(미설치 시 `tea pulls`)을 사용합니다:

- **PR 조회**: `gt pr view <number> --comments`, 변경분 확인은 `gt pr diff <number>`.
- **이슈 분류 대상 외부 PR 목록**: `gt api --paginate 'repos/{owner}/{repo}/pulls?state=open'`으로 열린 PR을 조회한 뒤 저장소 소유자·협업자가 아닌 외부 기여자의 PR만 추립니다.
- **댓글 / 라벨 / 닫기**: `gt pr comment`, `gt pr edit --add-label`/`--remove-label`, `gt pr close`.

Forgejo/Gitea는 GitHub처럼 이슈와 PR이 번호 공간을 공유하므로 `#42`만 주어지면 `gt pr view 42`로 먼저 확인하고 실패하면 `gt issue view 42`로 폴백하세요.

## 위키 게시 (Wiki)

`research` 스킬 등에서 관련 이슈가 없을 때 저장소 위키에 문서를 게시하는 절차입니다:

1. `git remote get-url origin`으로 얻은 저장소 URL(`.git` 제거) 뒤에 `.wiki.git`을 붙여 시스템 임시 디렉터리(`mktemp -d`)에 클론합니다.
2. 임시 디렉터리에서 `<주제-slug>.md` 파일을 작성·갱신한 뒤 커밋·푸시하고 임시 디렉터리를 삭제합니다.
3. 위키가 비활성화되어 있거나 클론·푸시에 실패하면 브랜치에 커밋하지 말고 새 Forgejo/Gitea 이슈를 생성해 조사 결과를 게시하고 그 URL을 알립니다.

## 스킬에서 "이슈 트래커에 게시(publish to the issue tracker)"라고 할 때

Forgejo/Gitea 이슈를 생성합니다.

## 스킬에서 "관련 티켓 조회(fetch the relevant ticket)"라고 할 때

위의 **이슈 조회** 방식으로 읽습니다.

## Wayfinding 작업

`/wayfinder`에서 사용합니다. **맵(map)** 은 단일 이슈이고, 각 티켓은 그 **하위(child)** 이슈입니다.

- **맵(Map)**: [issue-labels.md](./issue-labels.md)의 `유형:지도`가 붙은 단일 이슈로, `참고 사항` / `지금까지의 결정` / `구체화 전 항목` 본문을 담습니다. `gt issue create --label`에 그 라벨을 지정합니다.
- **하위 티켓(Child ticket)**: 맵 본문의 체크리스트에 추가하고 본문 첫머리에 `Part of #<map>`을 적은 이슈입니다. 유형별 라벨은 [issue-labels.md](./issue-labels.md)의 `유형:조사`, `유형:프로토타입`, `유형:논의`, `유형:작업`을 사용하며, 클레임되면 작업자에게 할당됩니다.
- **블로킹(Blocking)**: 위의 **블로킹** 규칙(`gt issue create --blocked-by` / `gt issue edit --add-blocked-by`)을 따릅니다.
- **프런티어 조회(Frontier query)**: 맵의 체크리스트에 연결된 열린 하위 티켓 중 담당자가 없고(`--no-assignee`) 열린 블로커가 `0`인(`gt issue view <n> --json blocked_by`) 항목을 맵 순서대로 확인해 첫 번째 항목을 선택합니다.
- **클레임(Claim)**: 세션의 첫 쓰기 작업으로 `gt issue edit <n> --add-assignee @me`를 실행합니다.
- **해결(Resolve)**: `gt issue comment <n> --body "<answer>"`로 답변을 남기고 `gt issue close <n>`으로 닫은 뒤, 맵 이슈의 `지금까지의 결정`에 요약 및 링크를 추가합니다.
