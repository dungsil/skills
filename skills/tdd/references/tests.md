# 좋은 테스트와 나쁜 테스트 (Good and Bad Tests)

## 좋은 테스트

**통합 스타일**: 내부 부품의 목업(mock)이 아니라 실제 공개 인터페이스를 통해 테스트합니다.

```typescript
// GOOD: 관찰 가능한 동작을 테스트
test("유효한 장바구니로 결제할 수 있다", async () => {
  const cart = createCart();
  cart.add(product);
  const result = await checkout(cart, paymentMethod);
  expect(result.status).toBe("confirmed");
});
```

특징:

- 사용자/호출자가 실제로 관심 있는 동작을 검증함
- 공개 인터페이스만 사용함
- 내부 리팩터링 후에도 깨지지 않고 살아남음
- 어떻게(HOW)가 아니라 무엇(WHAT)을 기술함
- 테스트당 하나의 논리적 단언에 집중함

## 나쁜 테스트

**구현 세부사항 테스트**: 내부 구조에 강하게 결합되어 있습니다.

```typescript
// BAD: 내부 구현 호출 여부를 테스트
test("checkout은 paymentService.process를 호출한다", async () => {
  const mockPayment = jest.mock(paymentService);
  await checkout(cart, payment);
  expect(mockPayment.process).toHaveBeenCalledWith(cart.total);
});
```

위험 신호:

- 내부 협력 객체 모킹
- private 메서드 직접 테스트
- 내부 함수 호출 횟수·순서 단언
- 외부 동작 변화 없는 리팩터링에 테스트가 깨짐
- 테스트 이름이 WHAT이 아니라 HOW를 설명함
- 인터페이스를 거치지 않고 뒷길로 상태를 조회해 검증함

```typescript
// BAD: 인터페이스를 우회해 DB를 직접 조회
test("createUser는 DB에 사용자를 저장한다", async () => {
  await createUser({ name: "Alice" });
  const row = await db.query("SELECT * FROM users WHERE name = ?", ["Alice"]);
  expect(row).toBeDefined();
});

// GOOD: 공개 인터페이스를 통해 검증
test("createUser로 생성한 사용자를 다시 조회할 수 있다", async () => {
  const user = await createUser({ name: "Alice" });
  const retrieved = await getUser(user.id);
  expect(retrieved.name).toBe("Alice");
});
```

**동어반복 테스트 (Tautological tests)**: 기댓값이 구현 로직을 그대로 복제해 계산하므로 구조상 무조건 통과합니다.

```typescript
// BAD: 프로덕션 코드와 같은 방식으로 기댓값을 재계산
test("calculateTotal은 항목 금액을 합산한다", () => {
  const items = [{ price: 10 }, { price: 5 }];
  const expected = items.reduce((sum, i) => sum + i.price, 0);
  expect(calculateTotal(items)).toBe(expected);
});

// GOOD: 독립적으로 검증된 리터럴 기댓값 사용
test("calculateTotal은 항목 금액을 합산한다", () => {
  expect(calculateTotal([{ price: 10 }, { price: 5 }])).toBe(15);
});
```
