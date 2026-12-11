---
name: handoff
description: 현재 대화를 다른 에이전트가 이어받을 수 있는 인계(handoff) 문서로 압축한다.
argument-hint: "다음 세션에서 무엇을 할 예정인가요?"
disable-model-invocation: true
metadata:
  credits:
    - skill: handoff
      author: Matt Pocock
      url: "https://github.com/mattpocock/skills/tree/main/skills/productivity/handoff"
---

새 에이전트가 작업을 이어갈 수 있도록 현재 대화를 요약한 인계 문서를 작성하세요. 문서는 현재 작업 공간이 아니라 사용자 OS의 임시 디렉터리(`$TMPDIR`, 없으면 `/tmp`, Windows는 `%TEMP%`)에 저장합니다.

문서 첫머리에 작성 날짜와 시각을 적고, 모든 내용이 작성 시점에는 사실이었지만 이후 바뀌었을 수 있다고 다음 에이전트에게 알리세요. 브랜치, PR, 이슈 등 상태에 따라 움직이기 전에는 반드시 현재 상태를 다시 확인하게 합니다.

문서에 **추천 스킬(suggested skills)** 섹션을 넣어 다음 에이전트가 로드해야 할 스킬을 적으세요.

다른 산출물(스펙, 계획, ADR, 이슈, 커밋, diff)에 이미 기록된 내용은 중복해 옮기지 말고 경로나 URL로 참조하세요.

API 키, 비밀번호, 개인 식별 정보 같은 민감한 정보는 지우세요.

사용자가 인자를 전달했다면 다음 세션이 집중할 작업에 대한 설명으로 보고 그에 맞춰 문서를 구성하세요.
