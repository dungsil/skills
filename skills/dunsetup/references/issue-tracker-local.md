# 이슈 트래커: 로컬 마크다운

이 저장소의 이슈와 스펙은 `.agents/scratch/` 하위 마크다운 파일로 관리합니다.

## 컨벤션

- 기능(feature)당 디렉터리 하나: `.agents/scratch/<feature-slug>/`
- 스펙 파일: `.agents/scratch/<feature-slug>/spec.md`
- 구현 이슈는 단일 통합 파일이 아니라 티켓당 파일 하나로 `.agents/scratch/<feature-slug>/issues/<NN>-<slug>.md`에 `01`부터 번호를 매겨 작성합니다.
- 이슈 분류 상태는 각 이슈 파일 상단에 [issue-labels.md](./issue-labels.md) 이슈 분류 상태 표의 스킬 표준 이름을 접두사를 키로 한 줄로 기록합니다(예: `상태:검토필요` → `상태: 검토필요`, `작업:에이전트` → `작업: 에이전트`). 상태 역할은 하나만 가지므로 `상태:` 줄과 `작업:` 줄 중 하나만 둡니다. 그 행에 **현재 트래커의 라벨**이 있으면 `상태:` 줄에 그 문자열을 그대로 씁니다.
- 댓글과 대화 이력은 파일 하단 `## Comments` 제목 아래에 덧붙입니다.

## 스킬에서 "이슈 트래커에 게시(publish to the issue tracker)"라고 할 때

`.agents/scratch/<feature-slug>/` 아래에 새 파일을 생성합니다(디렉터리가 없으면 함께 생성).

## 스킬에서 "관련 티켓 조회(fetch the relevant ticket)"라고 할 때

참조된 경로의 파일을 읽습니다. 일반적으로 사용자가 파일 경로나 이슈 번호를 직접 전달합니다.

## Wayfinding 작업

`/wayfinder`에서 사용합니다. **맵(map)** 은 단일 파일이고, 각 티켓은 개별 **하위(child)** 파일입니다.

- **맵(Map)**: `.agents/scratch/<effort>/map.md` (`참고 사항` / `지금까지의 결정` / `구체화 전 항목` 본문).
- **하위 티켓(Child ticket)**: `.agents/scratch/<effort>/issues/NN-<slug>.md` (`01`부터 번호 부여, 본문에 질문 작성). `유형:` 줄에 [issue-labels.md](./issue-labels.md) 웨이파인더 표의 스킬 표준 이름에서 `유형:` 접두사를 뺀 값(예: `유형: 조사`)을, `상태:` 줄에 상태(`진행중`/`해결됨`)를 기록합니다.
- **블로킹(Blocking)**: 파일 상단 근처의 `선행 이슈: NN, NN` 줄로 표시합니다. 나열된 모든 파일이 `해결됨` 상태가 되면 블로킹이 해제됩니다.
- **프런티어(Frontier)**: `.agents/scratch/<effort>/issues/`에서 열려 있고 블로킹되지 않았으며 아직 클레임되지 않은 파일을 번호순으로 스캔해 첫 번째 파일을 선택합니다.
- **클레임(Claim)**: 작업을 시작하기 전에 `상태: 진행중`으로 설정하고 저장합니다.
- **해결(Resolve)**: `## 답변` 제목 아래에 답변을 덧붙이고 `상태: 해결됨`으로 변경한 뒤, `map.md`의 `지금까지의 결정`에 요약 및 링크를 추가합니다.
