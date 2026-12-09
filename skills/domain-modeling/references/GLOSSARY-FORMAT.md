# GLOSSARY.md 형식

## 구조

```md
# {컨텍스트 이름}

{이 컨텍스트가 무엇이며 왜 존재하는지 1~2문장으로 설명.}

## 용어 (Language)

**Order**:
{용어에 대한 1~2문장 정의}
_지양(Avoid)_: Purchase, transaction

**Invoice**:
배송 완료 후 **Customer**에게 발송하는 **Order** 대금 결제 요청.
_지양(Avoid)_: Bill, payment request

**Customer**:
**Order**를 생성하는 개인 또는 조직.
_지양(Avoid)_: Client, buyer, account
```

## 작성 규칙

- **단호하게 표준을 정하세요.** 같은 개념을 가리키는 단어가 여러 개라면 가장 적합한 하나를 고르고 나머지는 `_지양(Avoid)_`에 나열하세요.
- **정의를 간결하게 유지하세요.** 최대 1~2문장으로, 그것이 무엇을 하는지(what it does)가 아니라 **무엇인지(what it IS)** 를 정의하세요.
- **정의 안에서 다른 용어집 용어를 언급할 때는 굵게(`**Order**`) 표시하세요.** 문장 자체로 두 용어 사이의 관계가 드러나게 적습니다.
- **이 프로젝트 컨텍스트에 고유한 도메인 용어만 포함하세요.** 프로젝트에서 많이 쓰더라도 일반적인 프로그래밍 개념(타임아웃, 에러 타입, 유틸리티 패턴 등)은 넣지 않습니다. 추가하기 전에 "이 컨텍스트 고유의 개념인가, 일반 프로그래밍 개념인가?"를 자문하고 전자만 기록하세요.
- **자연스러운 묶음이 생기면 소제목으로 그룹화하세요.** 하나의 응집된 영역이라면 평면 목록도 충분합니다.

## 멀티 컨텍스트 맵

단일/멀티 컨텍스트 중 어느 구조를 쓰는지와 각 파일의 위치는 프로젝트 `workflow` 스킬의 도메인 문서 섹션을 따릅니다.

멀티 컨텍스트라면 `GLOSSARY-MAP.md`에 각 컨텍스트와 위치, 상호 관계를 나열합니다:

```md
# Glossary Map

## Contexts

- [Ordering](../../src/ordering/GLOSSARY.md): 고객 주문 접수 및 추적
- [Billing](../../src/billing/GLOSSARY.md): 청구서 발행 및 결제 처리
- [Fulfillment](../../src/fulfillment/GLOSSARY.md): 물류 피킹 및 배송 관리

## Relationships

- **Ordering → Fulfillment**: Ordering이 `OrderPlaced` 이벤트를 발행하면 Fulfillment가 소비해 피킹 시작
- **Fulfillment → Billing**: Fulfillment가 `ShipmentDispatched` 이벤트를 발행하면 Billing이 소비해 청구서 발행
- **Ordering ↔ Billing**: `CustomerId` 및 `Money` 공유 타입 사용
```

멀티 컨텍스트일 때는 현재 주제가 어느 컨텍스트에 해당하는지 추론하고, 모호하면 사용자에게 질문하세요.
