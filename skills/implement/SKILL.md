---
name: implement
description: 스펙이나 티켓을 바탕으로 작업을 구현한다. 입력받은 이슈가 스펙이면 연결된 티켓 묶음 전체를 단일 통합 브랜치에서 태스크 그래프로 병렬 구현한다.
disable-model-invocation: true
metadata:
  credits:
    - skill: implement
      author: Matt Pocock
      url: "https://github.com/mattpocock/skills/tree/main/skills/engineering/implement"
    - skill: implement-spec
      author: Matt Pocock
      url: "https://github.com/mattpocock/skills/tree/main/skills/engineering/implement-spec"
---

사용자가 지정한 스펙 또는 티켓에 기술된 작업을 구현하세요.

이슈를 조회하거나 코드베이스를 탐색하기 전에 대상 프로젝트의 로컬 `/workflow` 스킬을 읽으세요. 프로젝트 루트의 `.agents/skills/workflow/SKILL.md`와 작업에 필요한 참조 문서를 확인하세요. 단일 티켓과 스펙 구현 모두에서 이슈 트래커·라벨, 도메인 문서, 커밋, PR/MR 규칙을 적용하세요. 티켓을 조회해야 하거나 스펙을 구현해야 하는데 트래커 설정이 없다면 사용자에게 `/dunsetup`으로 설정을 먼저 마치도록 안내하세요.

사용자가 티켓 참조를 전달했다면 이슈 트래커에서 해당 티켓(및 연결된 상위 스펙)을 조회하고, 시작하기 전에 티켓 제목을 명시하세요. 참조가 모호하면 먼저 질문합니다.

입력받은 이슈가 스펙이면 [스펙 구현](./references/spec.md)으로 진행하세요. 원격 이슈는 로컬 워크플로에서 `유형:스펙`에 대응하는 라벨로 판별하고, 로컬 마크다운은 워크플로에 정의된 스펙 파일 경로로 판별하세요. 스펙에 연결된 하위 티켓이 아직 없다면 구현을 시작하지 말고 `/to-tickets`로 티켓을 먼저 만들라고 안내합니다.

단일 티켓을 구현할 때는 시작하기 전에 로컬 워크플로의 트래커 규칙에 따라 자신을 담당자로 지정하거나 착수 상태를 기록하세요.

사전에 합의된 이음새(seam)를 기준으로 가능한 곳마다 `/tdd` 스킬을 사용해 구현하세요.

작업 중 타입체크와 개별 테스트 파일을 수시로 실행하고, 구현이 끝나면 전체 테스트 스위트를 한 번 실행해 검증하세요.

완료되면 로컬 워크플로의 커밋 규칙에 따라 현재 브랜치에 작업 내용을 커밋하세요. 티켓 종료와 상위 스펙·관련 이슈 연결에는 로컬 워크플로가 정한 방식을 적용하세요. 커밋 메시지에서 해당 이슈를 참조하는 트래커라면 푸터에 종료 및 관련 이슈 참조를 적으세요(예: `Closes #<티켓 번호>`, `Relates to #<이슈 번호>`).

그다음 `/code-review` 스킬로 이번 세션에서 만든 모든 커밋을 리뷰하고, 발견된 수정 사항을 반영해 같은 커밋 규칙에 따라 추가 커밋하세요.
