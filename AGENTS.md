# AGENTS.md

이 저장소(`dungsil/skills`)는 Claude Code, Codex, Antigravity, Cursor 등 여러 코딩 에이전트에서 공통으로 사용하는 개인용 **Agent Skills** 저장소입니다.

에이전트가 이 저장소에서 스킬을 추가·수정·삭제할 때는 아래 규칙을 따릅니다.

## 1. 디렉터리 구조

모든 스킬은 루트의 `skills/<skill-name>/` 아래에 위치합니다(`npx skills` 표준 레이아웃).

```text
skills/
└── <skill-name>/
    ├── SKILL.md          # 필수: YAML frontmatter + 핵심 실행 지침
    ├── scripts/          # 선택: 반복 실행되는 명령/유틸리티 스크립트
    ├── references/       # 선택: 필요할 때만 읽을 상세 문서·매뉴얼
    └── assets/           # 선택: 템플릿, 정적 리소스 파일
```

## 2. `SKILL.md` 작성 규칙

1. **파일 인코딩**: 반드시 **UTF-8 (BOM 없음)** 으로 저장합니다. (BOM이 들어가면 일부 에이전트의 YAML frontmatter 파서가 `---`를 인식하지 못합니다.)
2. **YAML Frontmatter 필수 필드**:
   ```yaml
   ---
   name: my-skill-name
   description: >-
     무엇을 하는 스킬인지, 그리고 어떤 사용자 요청/상황에서 활성화해야 하는지
     3인칭 또는 명확한 조건문으로 작성합니다.
   ---
   ```
   - `name`: 폴더명(`<skill-name>`)과 정확히 일치해야 하며, 소문자 영문·숫자·단일 하이픈(`^[a-z0-9]+(-[a-z0-9]+)*$`, 최대 64자)만 사용합니다.
   - `description`: 에이전트가 스킬 본문을 읽기 전에 **유일하게 항상 보는 필드**입니다. 트리거 키워드와 사용 시점("언제 쓰는지")을 구체적으로 적습니다.
3. **점진적 공개 (Progressive Disclosure)**:
   - `SKILL.md` 본문은 핵심 절차와 판단 기준 위주로 간결하게 유지합니다(권장 500줄 이하).
   - 방대한 API 스펙, 예시, 레퍼런스는 `references/` 하위 마크다운 파일로 분리하고 `SKILL.md`에서 상대 경로(`[상세 가이드](./references/guide.md)`)로 연결합니다.
   - 복잡한 셸 명령 시퀀스는 `scripts/` 하위 스크립트로 캡슐화합니다.
4. **요청된 내용만 작성 (임의 살 붙이기 금지)**:
   - `SKILL.md`에는 사용자가 명시적으로 지시한 목적·지침·규칙만 작성합니다.
   - 에이전트가 임의로 단계별 절차, 예시 템플릿, 체크리스트, 검증 항목 등을 지어내어 덧붙이지 않습니다.
5. **번역 용어**: 스킬 문서에서 `mock`은 `목업`, `mocking`은 `모킹`으로 옮깁니다. `목`은 쓰지 않습니다.

## 3. 작업 워크플로우 명령어

### 새 스킬 스캐폴딩
- **Windows (PowerShell)**:
  ```powershell
  .\scripts\new-skill.ps1 -Name "<skill-name>" -Description "<description>" -Sync
  ```
- **macOS / Linux (Bash)**:
  ```bash
  ./scripts/new-skill.sh "<skill-name>" "<description>" --sync
  ```
  옵션으로 `-WithScripts`(`--with-scripts`), `-WithReferences`(`--with-references`)를 추가할 수 있습니다.

### 로컬 에이전트 링크 동기화
스킬 폴더를 **새로 추가**, **이름 변경**, 또는 **삭제**한 뒤에는 동기화 스크립트를 실행해 로컬 글로벌 스킬 디렉터리(`~/.agents/skills`, `~/.claude/skills`, `~/.cursor/skills`, `~/.gemini/config/skills`)의 Junction/Symlink를 갱신합니다.
(이미 링크된 스킬의 내부 파일을 수정할 때는 재실행할 필요 없이 즉시 반영됩니다.)

- **Windows (PowerShell)**:
  ```powershell
  .\scripts\sync-skills.ps1           # 동기화 (추가 및 삭제된 스킬 링크 자동 정리)
  .\scripts\sync-skills.ps1 -DryRun   # 변경 예정 사항 미리보기
  .\scripts\sync-skills.ps1 -Clean    # 이 저장소가 만든 글로벌 링크 모두 해제
  ```
- **macOS / Linux (Bash)**:
  ```bash
  ./scripts/sync-skills.sh            # 동기화
  ./scripts/sync-skills.sh --dry-run  # 미리보기
  ./scripts/sync-skills.sh --clean    # 링크 모두 해제
  ```

### Claude Code 내장 스킬과의 이름 충돌
Claude Code에는 `code-review` 등 이 저장소의 스킬과 이름이 같은 내장 스킬이 있어, 같은 이름으로 호출하면 내장 스킬이 대신 실행될 수 있습니다. `~/.claude/settings.json`에 `"disableBundledSkills": true`를 설정해 내장 스킬을 끄면 각 이름이 이 저장소의 스킬 하나만 가리킵니다(다른 스킬이 이름으로 호출할 때 포함).

### 프런트매터 검사
`SKILL.md`를 추가·수정한 뒤에는 스킬 설치 도구(`npx skills`)와 같은 YAML 파서로 프런트매터를 검사합니다. 값에 `: `가 들어가거나 YAML 지시 문자로 시작하면 따옴표나 `>-` 블록으로 감싸세요.

```bash
npm install                 # 최초 1회
npm run check-frontmatter
```

## 4. 에이전트 작업 및 운영 원칙

- **작업 정책과 스킬 본문 구분**: 질문·대화를 통해 확인한 에이전트의 작업 방식이나 기본 정책을 사용자가 지시한 스킬 본문 내용과 혼동해 `SKILL.md`에 적어 넣지 않습니다. 스킬에 넣을 지침인지 불분명하면 추측하지 않고 먼저 질문합니다.
- **최소 질문 후 반영**: 코드·저장소에서 확인 가능한 사항은 먼저 탐색하고, 결정이 필요한 항목만 질문한 뒤 확인된 내용만 작성합니다.
- **지침 파일 관리**: 지침 문서는 `AGENTS.md` 단일 파일만 생성·갱신하며, `README.md` 등 요청하지 않은 파일을 임의로 만들지 않습니다. 기존 `AGENTS.md`나 `CLAUDE.md`가 있으면 기존 내용을 유지하며 병합합니다(기존 `CLAUDE.md` 본문은 `AGENTS.md`로 합친 뒤 `@AGENTS.md`로 정리).
- **한국어 로그**: 스크립트 출력 로그 및 작업 로그는 한국어로 작성합니다.
- **임의 커밋 금지**: 사용자가 명시적으로 요청하기 전에는 Git 스테이징·커밋을 수행하지 않습니다.

## 워크플로

이슈 트래커, 이슈 분류, 커밋 메시지, PR, 도메인 문서(`.agents/docs/`) 규칙은 `workflow` 스킬(`.agents/skills/workflow/SKILL.md`)을 참고하세요.
