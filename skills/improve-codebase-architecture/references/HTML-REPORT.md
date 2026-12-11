# HTML 리포트 형식

아키텍처 리뷰는 OS 임시 디렉터리에 단일 자체 완결형 HTML 파일로 렌더링합니다. Tailwind와 Mermaid 모두 CDN에서 불러옵니다. 그래프 형태의 다이어그램은 Mermaid가 안정적으로 처리하고, 편집 디자인 성격의 시각화(질량 다이어그램, 계층 단면도)는 직접 구성한 `<div>`와 인라인 SVG가 담당합니다. Mermaid 하나에만 의존하면 천편일률적으로 보이므로 두 방식을 적절히 섞어 쓰세요.

## 기본 스캐폴드

```html
<!doctype html>
<html lang="ko">
  <head>
    <meta charset="utf-8" />
    <title>{{저장소 이름}} 아키텍처 리뷰</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script type="module">
      import mermaid from "https://cdn.jsdelivr.net/npm/mermaid@11/dist/mermaid.esm.min.mjs";
      mermaid.initialize({ startOnLoad: true, theme: "neutral", securityLevel: "loose" });
    </script>
    <style>
      /* Tailwind만으로 깔끔하게 표현하기 어려운 점선 이음새, 누수 화살표 등 */
      .seam { stroke-dasharray: 4 4; }
      .leak { stroke: #dc2626; }
      .deep { background: linear-gradient(135deg, #0f172a, #1e293b); }
    </style>
  </head>
  <body class="bg-stone-50 text-slate-900 font-sans">
    <main class="max-w-5xl mx-auto px-6 py-12 space-y-12">
      <header>...</header>
      <section id="candidates" class="space-y-10">...</section>
      <section id="top-recommendation">...</section>
    </main>
  </body>
</html>
```

## 헤더

저장소 이름, 날짜, 그리고 간결한 범례(실선 박스 = 모듈, 점선 = 이음새, 빨간 화살표 = 누수, 굵은 어두운 박스 = 깊은 모듈)만 배치합니다. 서론 문단 없이 곧바로 후보 카드로 들어가세요.

## 후보 카드 (Candidate card)

다이어그램이 중심을 잡아야 합니다. 문장은 군더더기 없이 간결하게 쓰고, `codebase-design` 스킬의 어휘를 그대로 사용하세요.

각 후보는 하나의 `<article>`로 구성합니다:

- **제목**: 심화 내용을 짧게 명명 (예: "Order 접수 파이프라인 통합").
- **배지 행**: 추천 강도(`Strong` = emerald, `Worth exploring` = amber, `Speculative` = slate) + 의존성 분류 태그(`in-process`, `local-substitutable`, `ports & adapters`, `mock`).
- **관련 파일**: 고정폭 글꼴 목록 (`font-mono text-sm`).
- **Before / After 다이어그램**: 카드의 핵심. 좌우 2단 배치(아래 패턴 참고).
- **문제점**: 한 문장. 무엇이 마찰을 일으키는지.
- **해결책**: 한 문장. 무엇이 달라지는지.
- **기대 효과 (Wins)**: 짧은 불릿 목록 (예: "단일 인터페이스로 테스트 집중", "가격 계산 로직 누수 차단", "얕은 래퍼 4개 제거").
- **ADR 콜아웃** (해당 시): 앰버 톤 박스 안에 한 줄로 표시.

장황한 설명 문단은 넣지 마세요. 다이어그램을 이해하는 데 한 문단의 부연 설명이 필요하다면 다이어그램을 다시 그리세요.

## 다이어그램 패턴

후보의 성격에 맞는 패턴을 골라 다양하게 조합하세요. 모든 카드가 똑같은 다이어그램 형태여서는 안 됩니다.

### Mermaid 그래프 (의존성 및 호출 흐름의 기본 도구)

"X가 Y를 부르고 Y가 Z를 부르며 얽혀 있는 구조"를 보여줄 때는 Mermaid `flowchart` 또는 `graph`를 사용하세요. Tailwind 스타일 카드 안에 감싸 이질감이 없게 만들고, `classDef`로 누수(leak) 엣지는 빨간색, 깊은 모듈은 어두운 톤으로 강조하세요. "Before: 왕복 6회 → After: 1회" 같은 흐름에는 시퀀스 다이어그램이 적합합니다.

```html
<div class="rounded-lg border border-slate-200 bg-white p-4">
  <pre class="mermaid">
    flowchart LR
      A[OrderHandler] --> B[OrderValidator]
      B --> C[OrderRepo]
      C -.leak.-> D[PricingClient]
      classDef leak stroke:#dc2626,stroke-width:2px;
      class C,D leak
  </pre>
</div>
```

### 직접 구성한 박스 & 화살표 (Mermaid 레이아웃이 의도와 맞지 않을 때)

모듈은 테두리와 라벨이 있는 `<div>`로, 화살표는 `relative` 컨테이너 위에 절대 위치로 얹은 인라인 SVG `<line>`/`<path>`로 그립니다. "After" 다이어그램에서 두꺼운 테두리의 깊은 모듈 하나 안에 내부 요소들이 흐릿하게 감춰진 무게감을 표현할 때 효과적입니다.

### 계층 단면도 (Cross-section — 겹겹이 쌓인 얕은 계층 표현에 적합)

가로 띠(`h-12 border-l-4`)를 쌓아 호출이 통과하는 계층을 보여줍니다. Before: 별일 없이 전달만 하는 얇은 띠 6개. After: 통합된 책임을 가진 두꺼운 띠 1개.

### 질량 다이어그램 (Mass diagram — "구현만큼 넓은 인터페이스" 표현에 적합)

모듈마다 직사각형 두 개(인터페이스 표면적 vs 구현 크기)를 그립니다. Before: 인터페이스 사각형이 구현 사각형만큼 높음(얕음). After: 인터페이스 사각형은 낮고 구현 사각형은 높음(깊음).

### 호출 그래프 축약 (Call-graph collapse)

Before: 중첩 박스로 표현된 함수 호출 트리. After: 하나의 박스로 축약되고, 이제 내부 구현이 된 기존 호출들은 박스 안쪽에 흐릿하게 표시.

## 스타일 가이드

- 기업용 대시보드 느낌이 아니라 여백이 넉넉한 에디토리얼 스타일로 구성하세요(제목에 `font-serif` 선택 가능).
- 색상은 절제하세요: 강조색 하나(emerald 또는 indigo) + 누수용 빨간색 + 경고용 앰버색.
- 스크롤 없이 좌우 Before/After를 한눈에 비교할 수 있도록 다이어그램 높이는 약 320px 내외로 유지하세요.
- 다이어그램 내부 모듈 라벨에는 `text-xs uppercase tracking-wider`를 적용해 일반 UI 버튼이 아니라 도면처럼 읽히게 하세요.
- 스크립트는 Tailwind CDN과 Mermaid ESM 임포트만 사용합니다. 그 외에는 별도 앱 코드 없는 정적 HTML로 유지하세요.

## 최우선 추천 섹션

조금 더 큰 카드 하나로 구성합니다. 후보 이름, 추천 이유 한 문장, 해당 카드로 이동하는 앵커 링크만 넣으세요.

## 문체와 어휘

간결하고 명확한 한국어로 쓰되, 아키텍처 명사와 동사는 반드시 `codebase-design` 스킬의 어휘를 따르세요.

**정확히 사용할 용어:** 모듈(`module`), 인터페이스(`interface`), 구현(`implementation`), 깊이(`depth`), 깊은(`deep`), 얕은(`shallow`), 이음새(`seam`), 어댑터(`adapter`), 레버리지(`leverage`), 지역성(`locality`).

**대체 금지:** 컴포넌트·서비스·유닛(모듈 대신 사용 금지) · API·시그니처(인터페이스 대신 사용 금지) · 경계(이음새 대신 사용 금지) · 계층(`layer`)·래퍼(`wrapper`)(모듈을 뜻할 때 모듈 대신 사용 금지).

**기대 효과 불릿**도 용어집 개념으로 이점을 명시하세요: *"지역성: 버그가 한 모듈 안에 집중됨"*, *"레버리지: 단일 인터페이스로 N개 호출 지점 지원"*, *"인터페이스 축소 및 얕은 래퍼 흡수"*. 단순히 *"유지보수 용이"* 나 *"더 깔끔한 코드"* 같은 모호한 말은 쓰지 마세요.

완곡어법이나 서두("주목할 만한 점은…")를 빼고, 불릿으로 줄일 수 있는 문장은 불릿으로 만들고, 뺄 수 있는 불릿은 과감히 빼세요. `codebase-design` 용어집에 없는 새 용어를 지어내기 전에 기존 용어부터 먼저 찾으세요.
