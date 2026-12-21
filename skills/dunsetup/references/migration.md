# 기존 스킬 마이그레이션

사용자에게 묻지 않습니다. 해당 항목이 없으면 건너뜁니다. 경로부터 옮긴 뒤 라벨을 정합니다.

## 경로

Git 추적 중이면 `git mv`, 미추적이면 디렉터리 이동으로 옮깁니다.

- `CLAUDE.md`만 있다면 `AGENTS.md`로 이름을 바꿉니다. 두 파일이 모두 있다면 `AGENTS.md` 하나로 병합합니다. 둘 중 하나라도 심볼릭 링크면 먼저 대상을 확인해, 두 이름이 같은 실제 파일을 가리키면 이름 변경·병합 없이 그대로 둡니다. 링크를 거쳐 쓸 때는 `SKILL.md` 5단계의 링크 편집 규칙을 따릅니다.
- 루트의 `GLOSSARY.md`, `CONTEXT.md`, `GLOSSARY-MAP.md`, `CONTEXT-MAP.md`, `docs/adr/`는 `.agents/docs/` 아래로 옮깁니다(`docs/adr/` → `.agents/docs/adr/`, 레거시 `CONTEXT.md`·`CONTEXT-MAP.md`는 각각 `.agents/docs/GLOSSARY.md`·`.agents/docs/GLOSSARY-MAP.md`로 개명). `CONTEXT.md`는 도메인 용어집일 때만 옮기고, 다른 용도(예: `CLAUDE.md`·`AGENTS.md`가 가리키는 에이전트 컨텍스트 파일)이면 제자리에 둡니다. 멀티 컨텍스트용 `src/*/docs/adr/`도 확인합니다.
- 루트의 `.out-of-scope/`는 `.agents/docs/out-of-scope/`로 옮깁니다.
- `docs/agents/` 또는 `.agents/docs/{domain,issue-tracker,triage-labels}.md`, `.agents/skills/workflow/`가 있으면 이전 경로의 `issue-tracker.md`는 `.agents/skills/workflow/references/` 아래로 이관합니다. `triage-labels.md`는 이관하지 않고 제거합니다. `issue-labels.md`는 아래 라벨 절의 결과로 새로 작성합니다. `domain.md`(또는 `.agents/skills/workflow/references/domain.md`)는 별도 파일로 두지 않고 `.agents/skills/workflow/SKILL.md`의 도메인 문서 섹션으로 통합한 뒤 제거합니다. 레거시 `CONTEXT` 참조가 있으면 `GLOSSARY`로 갱신합니다.
- `.agents/skills/workflow/references/`에 과거 통합 구조의 `triage.md`, `agent-brief.md`(`AGENT-BRIEF.md`), `out-of-scope.md`(`OUT-OF-SCOPE.md`)가 남아 있으면 제거합니다(`triage`는 독립 스킬로 분리됨).
- 루트의 `.scratch/`는 `.agents/scratch/`로 옮깁니다.
- `.agents/scratch/` 이슈 파일의 `Status:` 줄은 `상태:`로, `Blocked by:` 줄은 `선행 이슈:`로, `Type:` 줄은 `유형:`으로, `## Answer` 제목은 `## 답변`으로 바꿉니다. 값 `None (can start immediately)`는 `없음(즉시 시작 가능)`으로, 웨이파인더 티켓의 상태 값 `claimed`는 `진행중`으로, `resolved`는 `해결됨`으로 바꿉니다. 상태 값이 접두사가 붙은 스킬 표준 이름이면 그 접두사를 키로 옮깁니다(예: `상태: 작업:에이전트` → `작업: 에이전트`). 웨이파인더 맵(`map.md`)의 `## Destination`, `## Notes`, `## Decisions so far`, `## Not yet specified`, `## Out of scope` 제목은 각각 `## 목적지 (Destination)`, `## 참고 사항 (Notes)`, `## 지금까지의 결정 (Decisions so far)`, `## 구체화 전 항목 (Not yet specified)`, `## 범위 외 항목 (Out of scope)`으로, 웨이파인더 티켓의 `## Question` 제목은 `## 질문 (Question)`으로 바꿉니다.

## 라벨

라벨 이름을 추천받거나 입력받지 마세요. 이슈 트래커는 앞 단계에서 이미 정해져 있습니다.

이슈 분류 라벨은 항상 결정합니다. 웨이파인더 라벨은 이슈에 라벨을 붙이는 트래커에서만 결정합니다. 로컬 마크다운은 웨이파인더 라벨을 만들지 않고, 티켓 `유형:` 줄에 스킬 표준 이름에서 `유형:` 접두사를 뺀 값을 기록합니다.

각 행은 따로 결정합니다. 기존 이슈와 PR(GitLab은 MR)에 **붙어 있는** 라벨만 봅니다. 트래커에 정의만 되어 있고 이슈·PR에 한 번도 붙지 않은 라벨은 사용 중이 아닙니다. 로컬 마크다운의 이슈 분류 라벨은 `.agents/scratch/` 이슈 파일의 `상태:`·`작업:` 값을 같은 기준으로 봅니다.

- 레거시 라벨이 기존 이슈 또는 PR에 하나라도 붙어 있으면 그 문자열을 마이그레이션 대상으로 기록합니다.
- 붙어 있지 않으면 스킬 표준 이름(한글 라벨)을 그대로 씁니다.
- 표에 없는 라벨을 이 역할에 대응시켜 추론하지 않습니다.

조회:

- GitHub: `gh api --paginate 'repos/{owner}/{repo}/issues?state=all&per_page=100' --jq '.[].labels[].name'` (PR이 포함됩니다)
- GitLab: `glab api --paginate "projects/:id/issues?state=all&per_page=100"`와 `glab api --paginate "projects/:id/merge_requests?state=all&per_page=100"`의 `labels`
- Forgejo/Gitea: `gt api --paginate 'repos/{owner}/{repo}/issues?state=all&per_page=100'` (`gt`가 없으면 이슈 트래커 문서의 `tea` 조회로 열린 항목과 닫힌 항목을 모두 읽습니다). 이 목록은 PR을 포함합니다
- 기타 트래커: 이슈·PR에 붙은 라벨을 조회할 수 있으면 같은 기준으로 결정하고, 조회할 수 없으면 스킬 표준 이름을 사용합니다
- 원격 저장소에 접근할 수 없으면 조회를 건너뛰고 스킬 표준 이름을 사용합니다

이슈 분류 (레거시 라벨 → 스킬 표준 이름):

| 레거시 라벨 | 스킬 표준 이름 |
| --- | --- |
| `bug` | `유형:버그` |
| `enhancement` | `유형:개선` |
| `needs-triage` | `상태:검토필요` |
| `needs-info` | `상태:정보필요` |
| `ready-for-agent` | `작업:에이전트` |
| `ready-for-human` | `작업:사람` |
| `wontfix` | `상태:진행안함` |

웨이파인더 (원격 트래커, 레거시 라벨 → 스킬 표준 이름):

| 레거시 라벨 | 스킬 표준 이름 |
| --- | --- |
| `wayfinder:map` | `유형:지도` |
| `wayfinder:grilling` | `유형:논의` |
| `wayfinder:research` | `유형:조사` |
| `wayfinder:prototype` | `유형:프로토타입` |
| `wayfinder:task` | `유형:작업` |

레거시 라벨이 붙은 행이 하나라도 있으면 프로젝트에 작성할 [issue-labels.md](./issue-labels.md)에 **현재 트래커의 라벨** 열을 추가하고 그 행에만 레거시 문자열을 적습니다. 이때 서두에, 그 칸에 문자열이 있는 행은 그 문자열을 쓰고 빈 칸은 스킬 표준 이름을 쓴다고 적습니다. 그런 행이 없으면 이 열을 넣지 않습니다. 스킬 표준 이름은 시드의 한글 라벨 그대로 둡니다. 이슈 트래커 문서에는 라벨 문자열을 다시 적지 않습니다.
