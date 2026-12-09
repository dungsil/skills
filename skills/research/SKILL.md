---
name: research
description: 신뢰도 높은 1차 출처(primary sources)를 바탕으로 질문을 조사하고 결과를 관련 이슈 댓글이나 위키에 기록한다. 사용자가 주제 조사, 공식 문서·API 사실 수집, 또는 읽기 작업을 백그라운드 에이전트에 위임하고자 할 때 사용한다.
metadata:
  credits:
    - skill: research
      author: Matt Pocock
      url: "https://github.com/mattpocock/skills/tree/main/skills/engineering/research"
---

조사가 진행되는 동안 현재 작업을 계속 이어갈 수 있도록 새 컨텍스트 윈도우를 가진 **백그라운드 에이전트(서브에이전트)** 를 띄워 조사를 수행하세요.

백그라운드 에이전트의 임무:

1. 2차 요약글이 아니라 **1차 출처(공식 문서, 원본 소스 코드, 명세서, 퍼스트파티 API)** 를 직접 조사해 질문의 답을 찾습니다. 모든 주장을 그 사실을 직접 소유한 원출처까지 추적해 확인하세요.
2. 조사 결과를 단일 마크다운 문서로 정리하며, 각 사실과 주장마다 출처를 명확히 인용합니다.
3. 결과는 브랜치에 커밋하지 않습니다. 프로젝트 `workflow` 스킬의 이슈 트래커가 원격 트래커라면 관련 이슈가 있을 때 그 이슈의 댓글로, 없으면 트래커 위키에 게시합니다. 로컬 마크다운 트래커라면 해당 스펙 디렉터리의 `.agents/scratch/<feature-slug>/research/<주제-slug>.md`에 저장합니다. 어디에 남겼는지 알립니다.
