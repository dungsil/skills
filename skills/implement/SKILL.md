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

사용자가 티켓 참조를 전달했다면 이슈 트래커에서 해당 티켓(및 연결된 상위 스펙)을 조회하고, 시작하기 전에 티켓 제목을 명시하세요. 참조가 모호하면 먼저 질문합니다.

입력받은 이슈가 스펙(원격 트래커는 `유형:스펙` 라벨이 붙은 이슈 — `.agents/skills/workflow/references/issue-labels.md` 해당 행에 **현재 트래커의 라벨**이 있으면 그 문자열 — 로컬 마크다운은 `.agents/scratch/<feature-slug>/spec.md`)이면 아래 절차 대신 [스펙 구현](./references/spec.md)을 따르세요. 스펙에 연결된 하위 티켓이 아직 없다면 구현을 시작하지 말고 `/to-tickets`로 티켓을 먼저 만들라고 안내합니다.

이슈 트래커의 티켓이라면 구현을 시작하기 전에 `workflow` 스킬의 트래커 규칙에 따라 해당 티켓의 담당자를 자신(`@me`)으로 지정하세요.

가능한 모든 곳에서 사전에 합의된 이음새(seam)를 기준으로 `Skill` 도구로 `"tdd"`를 호출해 테스트 주도로 구현하세요.

작업 중 타입체크와 개별 테스트 파일을 수시로 실행하고, 구현이 끝나면 전체 테스트 스위트를 한 번 실행해 검증하세요.

완료되면 현재 브랜치에 작업 내용을 커밋하고, 커밋 메시지 footer에 `Closes #<티켓 번호>`와 연결된 상위 스펙·관련 이슈의 `Relates to #<이슈 번호>`를 적으세요.

그다음 `Skill` 도구로 `"code-review"`를 호출해 변경분을 리뷰하고, 발견된 수정 사항을 반영해 위에 추가 커밋하세요.
