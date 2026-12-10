---
name: dunsetup
description: 프로젝트 초기 작업 지침을 추가한다.
disable-model-invocation: true
metadata:
  credits:
    - skill: setup-matt-pocock-skills
      author: Matt Pocock
      url: "https://github.com/mattpocock/skills/tree/main/skills/engineering/setup-matt-pocock-skills"
    - skill: triage
      author: Matt Pocock
      url: "https://github.com/mattpocock/skills/tree/main/skills/engineering/triage"
    - skill: pr
      author: Matt Pocock
      url: "https://github.com/mattpocock/skills/tree/main/skills/engineering/pr"
    - skill: show-me
      author: Dex Horthy
      organisation: Humanlayer
      url: "https://github.com/humanlayer/skills/blob/main/plugins/show-me/skills/show-me/SKILL.md"
---

# dunsetup

엔지니어링 스킬들이 전제로 하는 저장소별 초기 작업 지침(`AGENTS.md`)과 프로젝트 전용 `workflow` 스킬(`.agents/skills/workflow/`)을 구성합니다:

- **이슈 트래커**: 이슈와 스펙을 관리하는 위치 (GitHub, GitLab, Forgejo/Gitea, 로컬 마크다운 등)
- **이슈 분류**: 이슈·PR을 상태 역할로 나누는 절차와 라벨 문자열. `workflow` 스킬에 포함됩니다.
- **커밋 메시지**: Conventional Commits 기반 커밋 메시지 규칙. `workflow` 스킬에 포함됩니다.
- **PR**: PR(GitLab은 MR) 제목·본문 규칙과 본문 템플릿. `workflow` 스킬에 포함됩니다.
- **도메인 문서**: `.agents/docs/` 하위의 `GLOSSARY.md` 및 `adr/` 위치와 이를 읽는 소비 규칙

이 스킬은 결정론적 스크립트가 아니라 프롬프트 기반 스킬입니다. 먼저 저장소를 탐색하고, 확정되지 않은 항목만 질문한 뒤, 레거시를 마이그레이션하고 파일을 작성하세요.

## 기본 워크플로우

### 1. 프로젝트 탐색

가정하지 말고 현재 저장소의 시작 상태를 직접 읽어 파악하세요:

- `git remote -v` 및 `.git/config`를 확인해서 현재 저장소가 GitHub, GitLab, Forgejo(혹은 Gitea) 저장소 중 어느 쪽인지 찾으세요.
- 아래 파일이 있는지 확인만 하세요. 옮기는 작업은 4단계에서 합니다.
  - `AGENTS.md`, `CLAUDE.md`
  - `GLOSSARY.md`, `CONTEXT.md`, `GLOSSARY-MAP.md`, `CONTEXT-MAP.md`, `docs/adr/`, `src/*/docs/adr/`
  - `.out-of-scope/`
  - `docs/agents/`, `.agents/docs/domain.md`, `.agents/docs/issue-tracker.md`, `.agents/docs/triage-labels.md`, `.agents/skills/workflow/`
  - `.scratch/`, `.agents/scratch/`
- `.scratch/` 또는 `.agents/scratch/`는 로컬 마크다운 이슈 추적 규칙이 이미 사용 중임을 나타내는 신호입니다.
- DDD 관점의 [Bounded contexts](https://martinfowler.com/bliki/BoundedContext.html)를 파악하세요. 거의 모든 저장소는 하나만 가집니다.

**도메인 문서.** 사용자에게 묻지 않습니다. 루트 또는 `.agents/docs/`에 `GLOSSARY-MAP.md`(레거시 `CONTEXT-MAP.md` 포함)가 있으면 **멀티 컨텍스트(`multi-context`)**로 결정하세요. 맵 파일이 없고 바운디드 컨텍스트가 하나면 **단일 컨텍스트(`single-context`)**(`.agents/docs/GLOSSARY.md` + `.agents/docs/adr/`)로 결정하세요. 맵 파일은 없지만 여러 바운디드 컨텍스트가 발견된 경우에만 결정을 보류하고 2단계에서 확인합니다.

**커밋 메시지.** 사용자에게 묻지 않습니다. commitlint 설정(`commitlint.config.*`, `.commitlintrc*`, `package.json`의 `commitlint` 필드)이나 `AGENTS.md`, `CLAUDE.md`, `CONTRIBUTING.md`에 커밋 메시지 규칙이 있으면 그 규칙을 사용하세요. 없으면 시드의 기본 규칙을 사용합니다.

**PR 본문 템플릿.** 사용자에게 묻지 않습니다. 저장소에 PR/MR 템플릿(루트·`.github/`·`.gitea/`·`.forgejo/`·`docs/`의 `PULL_REQUEST_TEMPLATE.md`(대소문자 무관), `.github/PULL_REQUEST_TEMPLATE/`, GitLab의 `.gitlab/merge_request_templates/`)이 있으면 그 템플릿을 사용하세요. 없으면 시드의 기본 템플릿을 사용하고, 5단계에서 이슈 트래커 호스트의 PR/MR 템플릿 파일로도 작성합니다.

### 2. 탐색 결과 제시 및 질문

현재 존재하는 구성과 누락된 구성을 요약해 보여준 뒤, 아직 확정되지 않은 항목만 질문하세요. 한 번에 하나씩 묻고 답을 받은 뒤 다음으로 넘어갑니다.

각 질문은 추천 답변을 먼저 제시해 사용자가 한 단어로 수락할 수 있게 하세요. 실제로 선택이 갈리는 경우에만 한 줄 설명을 덧붙입니다. 탐색에서 이미 결론이 난 항목은 건너뛰세요(`git remote`로 단일 이슈 트래커가 명확히 식별된 경우 이슈 트래커 질문 생략, 도메인 문서가 1단계에서 확정된 경우 도메인 질문 생략).

**이슈 트래커**

- **자동 반영 (기본)**: `git remote`가 단일 호스트(GitHub, GitLab, Forgejo/Gitea)의 단일 저장소를 명확히 가리키고 충돌 신호가 없다면 질문하지 않고 해당 이슈 트래커로 자동 반영하세요.
- **질문이 필요한 경우**: 아래와 같이 자동으로 확정할 수 없을 때만 설명과 함께 사용자에게 질문하세요:
  - `git remote`가 여러 개이고 서로 다른 저장소·호스트를 가리킬 때
  - `git init`은 되어 있지만 `git remote`가 없을 때 (또는 아직 Git 저장소가 아닐 때)
  - 자체 호스팅 도메인 등 URL만으로 호스트 종류(GitLab vs Forgejo/Gitea vs 기타)를 판별할 수 없을 때
  - 원격 저장소와 `.scratch/` 또는 `.agents/scratch/`가 함께 있어 원격 이슈 트래커와 로컬 마크다운 중 어느 쪽을 쓸지 모호할 때

> 설명 (질문 시에만 제시): "이슈 트래커"는 이 저장소의 이슈가 관리되는 위치입니다. `to-tickets`, `to-spec`, 그리고 `workflow` 스킬의 이슈 분류가 이곳을 읽고 쓰며, `gh issue create` / `glab issue create` / `gt issue create`를 호출할지, `.agents/scratch/` 아래에 마크다운 파일을 작성할지, 혹은 별도 워크플로우를 따를지 알아야 합니다. 실제로 이 저장소의 작업을 추적할 위치를 선택하세요.

질문 시 선택지(`.scratch/` 또는 `.agents/scratch/`가 이미 있고 원격이 없으면 로컬 마크다운을 기본 추천):

- **GitHub**: 저장소의 GitHub Issues 사용 (`gh` CLI)
- **GitLab**: 저장소의 GitLab Issues 사용 ([`glab`](https://gitlab.com/gitlab-org/cli) CLI)
- **Forgejo / Gitea**: 저장소의 Forgejo 또는 Gitea Issues 사용 (Gitea CLI `gt` 우선, 미설치 시 `tea` CLI 폴백)
- **로컬 마크다운**: 저장소 내 `.agents/scratch/<feature>/` 하위 파일로 관리 (개인 프로젝트나 원격이 없는 저장소에 적합)
- **기타** (Jira, Linear 등): 워크플로우를 한 문단으로 설명받아 자유 서술형으로 기록

선택 결과는 `.agents/skills/workflow/references/issue-tracker.md`에 기록합니다. GitHub, GitLab, Forgejo/Gitea 템플릿에 포함된 외부 PR/MR 요청 표면 플래그(`PRs/MRs as a request surface`)는 기본값인 **`no`**(비활성)로 두세요. 외부 PR/MR을 이슈 분류 큐에 넣고 싶은 사용자는 나중에 파일에서 직접 플래그를 변경할 수 있습니다.

사용자가 GitHub, GitLab, 또는 Forgejo/Gitea를 선택했는데 해당 호스트를 가리키는 `git remote`가 없어도 원격 저장소를 추측하거나 직접 연결(`git init`, `git remote add` 등)하지 말고 설정을 계속 진행하세요. `git remote`가 있으면 현재 디렉터리에서 `gh repo view` / `glab repo view` / `gt repo view`(또는 `tea repo`)로 접근을 확인하고, 실패하면 무엇이 누락되었는지 알린 뒤 계속 진행합니다. 원격에 접근할 수 없으면 레거시 라벨 조회와 라벨 생성은 건너뛰고, 라벨은 처음 붙일 때 생성합니다.

**도메인 문서.** 1단계에서 보류한 경우에만 질문하세요. 멀티 컨텍스트를 쓸지 확인하고, 그렇지 않으면 단일 컨텍스트로 결정합니다.

### 3. 초안 확인 및 수정

파일을 실제로 쓰기 전에 사용자에게 아래 초안을 보여주고 수정할 수 있게 하세요. 초안 전문을 사용자에게 보이는 응답 본문에 출력한 뒤 확인을 요청하세요. 생각 블록이나 질문 도구 안에만 두지 마세요:

- `AGENTS.md`에 추가·갱신할 `workflow` 스킬 탐색 포인터
- `.agents/skills/workflow/SKILL.md` 본문
- `.agents/skills/workflow/references/issue-tracker.md`, `.agents/skills/workflow/references/issue-labels.md`, `.agents/skills/workflow/references/triage.md`, `.agents/skills/workflow/references/pull-request.md`(기존 PR/MR 템플릿이 없을 때), `.agents/skills/workflow/references/agent-brief.md`, `.agents/skills/workflow/references/out-of-scope.md` 본문
- 호스트 PR/MR 템플릿 파일 경로와 본문(기존 PR/MR 템플릿이 없고 이슈 트래커가 GitHub, GitLab, Forgejo/Gitea일 때)

`issue-labels.md` 초안은 시드의 스킬 표준 이름만 보여주세요. 레거시 라벨 열은 다음 단계에서 붙입니다.

### 4. 마이그레이션

사용자에게 묻지 않습니다. 해당 항목이 없으면 건너뜁니다. 경로부터 옮기고, 이어서 라벨을 정합니다. 절차는 [migration.md](./references/migration.md)를 따릅니다.

아래 파일이 있으면 그 문서를 참고해 현재 레이아웃으로 옮기세요.

- `AGENTS.md`, `CLAUDE.md`
- `GLOSSARY.md`, `CONTEXT.md`, `GLOSSARY-MAP.md`, `CONTEXT-MAP.md`, `docs/adr/`, `src/*/docs/adr/`
- `.out-of-scope/`
- `docs/agents/`, `.agents/docs/domain.md`, `.agents/docs/issue-tracker.md`, `.agents/docs/triage-labels.md`, `.agents/skills/workflow/`
- `.scratch/`, 영어 필드·제목(`Status:`, `Blocked by:`, `Type:`, `## Answer`, `## Question`, `## Decisions so far` 등)을 쓰는 `.agents/scratch/` 이슈 파일

이슈·PR(GitLab은 MR)에 붙은 라벨과, 로컬 마크다운이면 `.agents/scratch/` 이슈 파일의 `상태:`·`작업:` 줄을 조회하세요. 레거시 라벨을 스킬 표준 이름으로 바꾸는 기준은 같은 문서를 따릅니다.

### 5. 파일 작성

**1) 루트 `AGENTS.md` 탐색 포인터 반영:**

- 항상 루트의 `AGENTS.md` 단일 파일만 편집(없으면 새로 생성)합니다. (`CLAUDE.md`는 마이그레이션에서 이미 `AGENTS.md`로 이름 변경 또는 병합되었으므로 `CLAUDE.md`를 새로 만들지 마세요.)
- `AGENTS.md`에는 상세 스킬 설정을 직접 나열하지 않고 `.agents/skills/workflow/SKILL.md`를 가리키는 짧은 탐색 포인터만 둡니다. 기존에 `## 에이전트 스킬`, `## Agent skills`, 또는 `## 워크플로` 블록이 있었다면 그 안의 요약 내용은 `workflow` 스킬로 통합하고 해당 블록을 아래 포인터로 제자리에서 교체하세요(주변의 다른 사용자 작성 섹션은 덮어쓰지 마세요):

```markdown
## 워크플로

이슈 트래커, 이슈 분류, 커밋 메시지, PR, 도메인 문서(`.agents/docs/`) 규칙은 `workflow` 스킬(`.agents/skills/workflow/SKILL.md`)을 참고하세요.
```

**2) `.agents/skills/workflow/SKILL.md` 작성:**

[workflow-skill.md](./references/workflow-skill.md)를 시작점으로 `.agents/skills/workflow/SKILL.md`를 작성하세요.

도메인 문서 섹션은 1단계와 도메인 문서 질문에서 확정한 레이아웃만 남기세요. 단일 컨텍스트이면 `### 멀티 컨텍스트` 절을 삭제하고, 멀티 컨텍스트이면 `### 단일 컨텍스트` 절을 삭제합니다. `references/domain.md`는 만들지 마세요.

`## 이슈 분류`는 시드의 짧은 포인터를 유지하세요. 절차 본문은 [triage.md](./references/triage.md)를 `references/triage.md`로 복사하고, 별도 `triage` 스킬은 만들지 마세요.

`## 커밋 메시지`는 1단계에서 기존 규칙을 찾았다면 시드 항목 대신 그 규칙이 있는 파일을 가리키는 한 줄로 바꾸고(`CLAUDE.md`의 규칙은 4단계에서 `AGENTS.md`로 합쳐지므로 `AGENTS.md`를 가리킵니다), 없으면 시드 내용을 유지하세요. `## PR`의 본문 템플릿 링크는 1단계에서 기존 PR/MR 템플릿을 찾았다면 그 템플릿 파일(여러 개면 그 디렉터리)을 가리키게 바꾸고 `references/pull-request.md`는 만들지 마세요. 없으면 [pull-request.md](./references/pull-request.md)를 `references/pull-request.md`로 복사하세요. 별도 `pull-request` 스킬은 만들지 마세요.

원격 트래커에서는 실제로 쓸 라벨(마이그레이션 행은 **현재 트래커의 라벨**, 그 외는 스킬 표준 이름) 중 트래커에 아직 없는 것만 생성합니다(`gh label create` / `glab label create` / `gt label create`, `gt` 미설치 시 `tea labels create`). 라벨 문자열에 `:`가 들어 있으므로 따옴표로 감쌉니다. 마이그레이션 행의 한글 표준 이름은 만들지 않습니다. 원격에 접근할 수 없으면 여기서 만들지 않고, 이슈 트래커 문서의 라벨 추가 규칙에 따라 처음 붙일 때 생성합니다. 로컬 마크다운에서는 라벨을 만들지 않습니다.

**3) `.agents/skills/workflow/references/` 하위 문서 작성:**

이 스킬 폴더의 시드 템플릿을 시작점으로 삼아 `.agents/skills/workflow/references/` 하위 파일을 작성하세요:

- [issue-tracker-github.md](./references/issue-tracker-github.md) → `.agents/skills/workflow/references/issue-tracker.md` (GitHub)
- [issue-tracker-gitlab.md](./references/issue-tracker-gitlab.md) → `.agents/skills/workflow/references/issue-tracker.md` (GitLab)
- [issue-tracker-forgejo.md](./references/issue-tracker-forgejo.md) → `.agents/skills/workflow/references/issue-tracker.md` (Forgejo / Gitea, `gt` > `tea`)
- [issue-tracker-local.md](./references/issue-tracker-local.md) → `.agents/skills/workflow/references/issue-tracker.md` (로컬 마크다운)
- [issue-labels.md](./references/issue-labels.md) → `.agents/skills/workflow/references/issue-labels.md`
- [triage.md](./references/triage.md) → `.agents/skills/workflow/references/triage.md`
- [pull-request.md](./references/pull-request.md) → `.agents/skills/workflow/references/pull-request.md` (기존 PR/MR 템플릿이 없을 때)
- [agent-brief.md](./references/agent-brief.md) → `.agents/skills/workflow/references/agent-brief.md`
- [out-of-scope.md](./references/out-of-scope.md) → `.agents/skills/workflow/references/out-of-scope.md`

"기타" 이슈 트래커의 경우 사용자가 설명한 내용을 바탕으로 `.agents/skills/workflow/references/issue-tracker.md`를 처음부터 작성하세요.

**4) 호스트 PR/MR 템플릿 파일 작성:**

1단계에서 기존 PR/MR 템플릿을 찾지 못했고 이슈 트래커가 GitHub, GitLab, Forgejo/Gitea이면, PR 생성 화면에 본문이 자동으로 채워지도록 [pull-request.md](./references/pull-request.md)의 템플릿 코드 블록(```` ```markdown ```` 안의 내용만)을 호스트별 경로에 UTF-8(BOM 없음)로 작성하세요. 로컬 마크다운·기타 트래커에서는 만들지 않습니다.

- **GitHub**: `.github/PULL_REQUEST_TEMPLATE.md`
- **GitLab**: `.gitlab/merge_request_templates/Default.md`
- **Forgejo**: `.forgejo/PULL_REQUEST_TEMPLATE.md`
- **Gitea**: `.gitea/PULL_REQUEST_TEMPLATE.md` (Forgejo와 Gitea를 구분할 수 없으면 두 호스트가 모두 읽는 이 경로를 사용)

### 6. 완료 안내

설정이 완료되었음을 사용자에게 알리세요. 원격 저장소에 접근하지 못한 채 진행했다면 원격을 연결해야 이슈 트래커를 쓸 수 있다고 함께 알립니다. 이후에는 `.agents/skills/workflow/` 하위 파일들을 직접 수정해도 되며, 이슈 트래커를 변경하거나 처음부터 다시 설정하고 싶을 때만 이 스킬을 재실행하면 된다고 안내하세요.
