---
name: domain-modeling
description: 프로젝트의 도메인 모델을 구축하고 정교하게 다듬는다. 코드베이스 용어를 논의하거나 GLOSSARY.md를 작성·편집할 때, 또는 ADR을 기록·편집할 때 사용한다.
metadata:
  credits:
    - skill: domain-modeling
      author: Matt Pocock
      url: "https://github.com/mattpocock/skills/tree/main/skills/engineering/domain-modeling"
---

# 도메인 모델링 (Domain Modeling)

설계를 진행하면서 프로젝트의 도메인 모델을 능동적으로 구축하고 날카롭게 다듬으세요. 이 스킬은 용어에 이의를 제기하고, 엣지 케이스 시나리오를 만들어 검증하며, 용어와 의사결정이 구체화되는 즉시 용어집과 ADR에 기록하는 *능동적* 규율입니다. (단순히 어휘 참고를 위해 `GLOSSARY.md`를 *읽기만* 하는 것은 이 스킬이 아닙니다. 모델을 소비하는 것을 넘어 변경·구축할 때 사용하는 스킬입니다.)

## 문서 위치

용어집과 ADR의 위치, 단일/멀티 컨텍스트 구조는 프로젝트 `workflow` 스킬(`.agents/skills/workflow/SKILL.md`)의 도메인 문서 섹션을 따르세요. `workflow` 스킬이 없다면 단일 컨텍스트(`.agents/docs/GLOSSARY.md`, `.agents/docs/adr/`)로 기록합니다.

파일은 지연 생성(lazy creation)하세요. 실제로 기록할 내용이 생겼을 때만 만듭니다. 용어집이 없다면 첫 번째 용어가 확정될 때 생성하고, ADR 디렉터리가 없다면 첫 번째 ADR이 필요할 때 생성하세요.

## 세션 진행 중 규칙

### 용어집과 대조해 이의 제기하기

사용자가 `GLOSSARY.md`의 기존 정의와 충돌하는 의미로 용어를 사용하면 즉시 짚어내세요. 예: "용어집에서는 '취소(Cancellation)'를 X로 정의하고 있는데, 지금 말씀하신 맥락은 Y에 가깝습니다. 어느 쪽이 맞나요?"

### 모호한 언어 날카롭게 다듬기

사용자가 모호하거나 여러 의미가 겹친 단어를 쓰면 정확한 표준(canonical) 용어를 제안하세요. 예: "'계정(account)'이라고 하셨는데 고객(Customer)을 뜻하나요, 사용자(User)를 뜻하나요? 둘은 서로 다른 개념입니다."

### 구체적인 시나리오로 검증하기

도메인 개념 간 관계를 논의할 때는 구체적인 시나리오로 스트레스 테스트하세요. 엣지 케이스를 찌르는 시나리오를 제시해 개념 간 경계를 명확히 정의하도록 유도하세요.

### 코드와 교차 검증하기

사용자가 시스템의 동작 방식을 설명하면 실제 코드도 그와 일치하는지 확인하세요. 모순을 발견하면 수면 위로 끌어올리세요. 예: "현재 코드는 주문(Order) 전체만 취소하도록 되어 있는데, 방금 부분 취소가 가능하다고 하셨습니다. 어느 쪽이 맞나요?"

### `GLOSSARY.md` 즉시 갱신하기

용어가 확정되면 그 자리에서 바로 `GLOSSARY.md`를 갱신하세요. 나중에 몰아서 처리하지 말고 확정되는 즉시 기록합니다. 형식은 [GLOSSARY-FORMAT.md](./references/GLOSSARY-FORMAT.md)를 따르세요.

`GLOSSARY.md`에는 구현 세부사항이 전혀 들어가지 않아야 합니다. `GLOSSARY.md`를 스펙 문서, 메모장, 혹은 구현 결정 저장소처럼 취급하지 마세요. 오직 용어집 역할만 해야 합니다.

### ADR은 꼭 필요한 경우에만 제안하기

아래 세 가지 조건이 **모두** 참일 때만 ADR 작성을 제안하세요:

1. **되돌리기 어려움(Hard to reverse)**: 나중에 결정을 번복할 때 치러야 할 비용이 상당함
2. **맥락 없이는 의아함(Surprising without context)**: 미래의 독자가 코드를 보고 "왜 이렇게 짰지?"라고 의문을 가질 만함
3. **실제 트레이드오프의 결과(The result of a real trade-off)**: 실질적인 대안들이 있었고 특정한 이유로 하나를 선택함

셋 중 하나라도 해당하지 않으면 ADR을 생략하세요. 형식은 [ADR-FORMAT.md](./references/ADR-FORMAT.md)를 따르세요.
