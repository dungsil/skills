# PR 본문

PR(또는 GitLab MR) 본문을 작성할 때 아래 템플릿을 사용하세요:

```markdown
## 요약 (Summary)

<다이어그램, diff 스케치, 또는 트리>

## 동작 증거 (Evidence)

- **Before:** <스크린샷 / 실행 출력 / 실패하던 테스트 실행 결과>
- **After:** <스크린샷 / 실행 출력 / 통과하는 테스트 실행 결과>

## 머지 위험도 (Merge Danger)

- **가역성 (Reversibility):** <가역적 또는 비가역적>
- **영향 범위 (Blast Radius):** <한 단어 또는 짧은 구절 요약>

<선택: 설명>

## Ref

<!-- 관련 이슈, PR/MR, 문서 등의 링크를 작성합니다. -->

<!-- 종료할 이슈마다 Closes #<이슈 번호>를 작성합니다. -->
```

## 섹션별 작성 지침

서두 인사말은 모두 생략하고 문장은 짧게 유지하세요. `.agents/docs/GLOSSARY.md`(존재하는 경우)의 프로젝트 도메인 언어를 사용합니다.

### 요약 (Summary)

변경의 핵심 요지를 가장 명확하게 드러내는 **가장 작은 시각 표현**을 고르세요.

- 로직이나 알고리즘은 의사 코드(pseudocode)로 표현:

```text
on(save)
  if content is unchanged
    return cached result
  write new content
  return fresh result
```

- 런타임 제어 흐름은 호출 트리(call tree)로 표현:

```text
submitForm
  createSession
    persistPrompt
    launchAgent
  navigateToSession
```

- UI 구조는 중요한 상태와 모듈 경계를 포함한 컴포넌트 트리로 표현:

```text
<SessionPage> (apps/example/src/routes/session.tsx)
  useSessionEvents()
  <SessionToolbar>
    <RunSkillButton> (packages/ui)
```

- 파일 책임 구조나 넓은 범위의 리팩터링은 얕은 파일 트리로 표현:

```text
src/
├── commands/       # 사용자 액션 파싱
├── sessions/       # 세션 상태 소유
└── transport/      # API 요청 전송
```

- 컴포넌트 상호작용, 제어 흐름, 데이터 흐름은 Mermaid로 표현:

```mermaid
sequenceDiagram
    participant User
    participant UI
    participant Daemon
    User->>UI: 명령 선택
    UI->>Daemon: 확장된 프롬프트 전송
    Daemon-->>UI: 결과 스트리밍
```

- 기존 구조 위에서 *무엇이 달라지는지*가 핵심일 때는 주제에 맞는 형태에 `diff` 표기를 결합하세요.

컴포넌트 변경:

```diff
 <SessionPage>
   useSessionEvents()
   <SessionToolbar>
+    <RunSkillButton />
   <SessionTimeline>
+    <SkillResultCard />
```

파일 레이아웃 변경:

```diff
 src/
 ├── commands/
+│   └── show-me.ts       # 슬래시 명령 확장
 ├── sessions/
-└── transport.ts
+└── transport/
+    ├── client.ts
+    └── stream.ts
```

호출 트리 변경:

```diff
 submitForm
   createSession
     persistPrompt
+    expandSkillMention
     launchAgent
-  navigateToSession
+  navigateToSession
+    subscribeToEvents
```

상태·제어 흐름 변경:

```diff
 on(save)
-  write content
+  if content is unchanged
+    return cached result
+  write new content
+  invalidate cache
```

- 대부분이 새로 작성된 코드이거나, 맥락을 생략하면 소유권·순서가 가려지거나, 그대로 복사해 쓸 수 있는 목표 형태가 필요할 때만 전체 코드 블록을 보여줍니다:

```ts
function expandSkill(command: string): string {
  const skillName = command.slice(1);
  return `use the ${skillName} skill`;
}
```

#### 배치 가이드

각 시각 자료는 그것을 뒷받침하는 짧은 설명 바로 옆에 배치하세요. 핵심 요점을 이해하는 데 꼭 필요한 호출, 파일, props, 상태, 경계만 남기고 나머지는 덜어냅니다. 하나만 써도 되고 서너 개를 조합해도 되지만 모든 형식을 다 나열해 리뷰어를 압도하지 마세요.

### 동작 증거 (Evidence)

변경이 실제로 작동한다는 구체적인 Before / After 증거를 제시합니다.

- **S등급**: 시각적 변경이고 환경이 갖춰져 있을 때의 **스크린샷**.
- **A등급**: **실행 기반 증거**(테스트 실행 결과, 콘솔 출력). 전에는 실패했고 이제는 통과하는 테스트나 실행 결과를 보여주세요. 실제 구현에 밀접한 세부까지 옮기지 말고, 바뀐 동작이 드러나는 수준으로만 적습니다. 출력에 테스트 환경의 시스템 정보(로컬 경로, 사용자명, 호스트명, 환경 변수 등)가 섞여 노출되지 않도록 주의하세요.

### 머지 위험도 (Merge Danger)

변경이 **가역적**인지 **비가역적**인지 명시하세요. 가역적 변경은 문제가 생겨도 적은 비용으로 롤백할 수 있어 위험이 낮습니다. 파괴적 스키마 마이그레이션, 외부 공개 계약 변경처럼 되돌리기 힘든 변경은 비가역적입니다.

**영향 범위(Blast Radius)** 는 이 PR이 영향을 미칠 수 있는 잠재적 범위입니다(레이아웃 시프트, 하위 소비자 호환성 파괴, 모바일 반응형 영향 등 가능한 파급 범위를 정직하게 짚으세요).
