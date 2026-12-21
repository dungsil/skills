# 모킹 기준 (When to Mock)

오직 **시스템 외부 경계**에서만 모킹하세요:

- 외부 서드파티 API (결제, 이메일 등)
- 데이터베이스 (경우에 따라 — 가능하면 테스트용 DB/인메모리 대역 선호)
- 시간 / 난수
- 파일 시스템 (경우에 따라)

모킹하지 말아야 할 대상:

- 직접 작성한 자체 클래스·모듈
- 내부 협력 객체(internal collaborators)
- 우리가 직접 제어하는 모든 코드

## 모킹하기 좋은 설계

시스템 외부 경계에서는 모킹하기 쉬운 인터페이스를 설계하세요:

**1. 의존성 주입 사용**

외부 의존성을 내부에서 직접 생성하지 말고 외부에서 전달받으세요:

```typescript
// 모킹 용이함
function processPayment(order, paymentClient) {
  return paymentClient.charge(order.total);
}

// 모킹 어려움
function processPayment(order) {
  const client = new StripeClient(process.env.STRIPE_KEY);
  return client.charge(order.total);
}
```

**2. 범용 페처(generic fetcher) 대신 SDK 스타일 인터페이스 선호**

조건 분기가 필요한 범용 함수 하나보다 외부 작업별로 명확히 분리된 함수를 두세요:

```typescript
// GOOD: 각 함수를 독립적으로 모킹 가능
const api = {
  getUser: (id) => fetch(`/users/${id}`),
  getOrders: (userId) => fetch(`/users/${userId}/orders`),
  createOrder: (data) => fetch('/orders', { method: 'POST', body: data }),
};

// BAD: 목업(mock) 내부에 엔드포인트 분기 로직이 들어가야 함
const api = {
  fetch: (endpoint, options) => fetch(endpoint, options),
};
```

SDK 스타일의 이점:
- 각 목업이 하나의 명확한 데이터 형태만 반환함
- 테스트 셋업에 조건문 분기가 사라짐
- 테스트가 어떤 외부 엔드포인트를 사용하는지 한눈에 드러남
- 엔드포인트별 타입 안전성 확보
