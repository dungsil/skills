---
name: workflow
description: >-
  이 저장소에서 에이전트가 수행하는 모든 작업의 지침이다.
  작업을 시작하기 전에 항상 읽고, 이슈 트래커, 이슈 분류, 커밋 메시지, PR, 도메인 문서(.agents/docs/) 소비 규칙을 따른다.
metadata:
  internal: true
---

# 프로젝트 워크플로

## 이슈 트래커

[이슈를 추적하는 위치 한 줄 요약]. 상세 규칙은 [references/issue-tracker.md](./references/issue-tracker.md) 참고.

## 이슈 라벨

이슈 분류 역할, 스펙 유형, 웨이파인더 유형의 트래커 라벨은 [references/issue-labels.md](./references/issue-labels.md)를 따른다.

## 이슈 분류

외부 제보 이슈와 PR을 상태 역할에 따라 분류·검증할 때는 `/triage` 스킬을 사용한다(수동 호출 전용; 라벨은 [references/issue-labels.md](./references/issue-labels.md) 참고).

## 커밋 메시지

- Conventional Commits 형식을 따릅니다: `<type>(<scope>): <subject>`
- 사용 가능한 `type`은 `feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `build`, `ci`, `chore`, `revert`입니다.
- `subject`는 한국어 평서문으로 작성하고, 80자 이내로 제한하며, 끝에 마침표를 찍지 않습니다.
- `scope`는 선택 사항입니다. 영문 소문자로 모듈이나 도메인 이름을 사용합니다(예: `auth`, `api`, `ui`).
- 커밋 제목에는 이슈 번호를 포함하지 않습니다.
- `body`에는 파일 목록이 아니라 변경이 필요한 이유(WHY)를 설명하고, 줄당 120자 이내로 줄바꿈합니다. `subject`만으로 충분히 설명된다면 생략할 수 있습니다.
- 호환성을 깨뜨리는 변경에는 `type` 뒤에 `!`를 추가하고(예: `feat!:`), `body`에 마이그레이션 방법을 설명합니다.
- `revert` 커밋은 `body`에 원본 커밋의 해시를 반드시 명시합니다.

## PR

- PR(GitLab은 MR) 제목은 [커밋 메시지](#커밋-메시지) 규칙을 따릅니다.
- PR 본문은 한국어로 작성하고 [references/pull-request.md](./references/pull-request.md)의 템플릿을 따릅니다.
- 리뷰 피드백을 반영해 푸시한 뒤에는 CI 통과 여부와 관계없이 바로 리뷰어에게 재리뷰를 요청합니다.

## 도메인 문서

엔지니어링 스킬이 코드베이스를 탐색할 때 이 저장소의 도메인 문서를 읽고 소비하는 규칙입니다.

### 단일 컨텍스트

탐색 전에 먼저 읽을 문서:

- **`.agents/docs/GLOSSARY.md`**
- **`.agents/docs/adr/`**: 작업하려는 영역과 관련된 ADR(아키텍처 의사결정 기록)을 읽으세요.

파일 구조:

```text
/
├── .agents/docs/
│   ├── GLOSSARY.md
│   └── adr/
│       ├── 0001-event-sourced-orders.md
│       └── 0002-postgres-for-write-model.md
└── src/
```

### 멀티 컨텍스트

탐색 전에 먼저 읽을 문서:

- **`.agents/docs/GLOSSARY-MAP.md`**: 컨텍스트별 `GLOSSARY.md` 경로를 가리킵니다. 작업 주제와 관련된 컨텍스트의 용어집을 각각 읽으세요.
- **`.agents/docs/adr/`**: 작업하려는 영역과 관련된 ADR(아키텍처 의사결정 기록)을 읽으세요. 컨텍스트별 의사결정이 담긴 `src/<context>/docs/adr/`도 함께 확인하세요.

파일 구조:

```text
/
├── .agents/docs/
│   ├── GLOSSARY-MAP.md
│   └── adr/                          ← 시스템 전반 의사결정
└── src/
    ├── ordering/
    │   ├── GLOSSARY.md
    │   └── docs/adr/                  ← 컨텍스트별 의사결정
    └── billing/
        ├── GLOSSARY.md
        └── docs/adr/
```

위 파일 중 존재하지 않는 항목이 있더라도 **조용히 다음 단계로 진행하세요**. 파일이 없다고 지적하거나 미리 만들자고 제안하지 마세요. 용어나 아키텍처 결정이 실제로 확정되는 시점에 `/domain-modeling` 스킬(`/grilling`, `/improve-codebase-architecture` 등을 통해 호출됨)이 지연 생성합니다.

### 용어집(Glossary)의 어휘 사용

산출물(이슈 제목, 리팩터링 제안, 가설, 테스트 이름 등)에서 도메인 개념을 지칭할 때는 `GLOSSARY.md`에 정의된 용어를 그대로 사용하세요. 용어집에서 명시적으로 지양하는 동의어로 임의 변형하지 마세요.

필요한 개념이 아직 용어집에 없다면 두 가지 중 하나의 신호입니다: 프로젝트에서 쓰지 않는 새로운 용어를 지어내고 있거나(재검토 필요), 실제 도메인 용어 정의에 공백이 있는 경우(`/domain-modeling` 대상으로 기록)입니다.

### ADR 충돌 명시

산출물이 기존 ADR과 상충한다면 조용히 무시하거나 덮어쓰지 말고 명시적으로 드러내세요:

> _ADR-0007(주문 이벤트 소싱)과 상충하지만, 다음과 같은 이유로 재검토할 가치가 있습니다…_
