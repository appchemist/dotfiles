---
name: tidy
description: "Perform a Tidy First pass on code before making behavioral changes. Identifies and applies structural improvements (rename, extract, move) separately from behavioral changes."
disable-model-invocation: true
allowed-tools: Read, Edit, Glob, Grep, Bash
---

# Tidy First

동작 변경 전에 코드를 구조적으로 개선합니다. Tidy First 원칙에 따라 structural change와 behavioral change를 분리합니다.

## 워크플로우

1. **대상 코드 파악**
   - 사용자가 변경하려는 코드 또는 파일 확인
   - 변경 이유와 목표를 파악 (불명확하면 질문)

2. **구조적 개선점 탐색**
   다음 항목을 순서대로 확인:
   - **Rename**: 이름이 의도를 명확히 전달하지 못하는 변수, 함수, 클래스
   - **Extract Method**: 30줄 이상의 함수, 또는 다른 목적이 섞인 함수
   - **Extract Variable**: 복잡한 표현식 또는 반복되는 값
   - **Move**: 잘못된 위치에 있는 함수나 클래스
   - **Flatten Nesting**: 3단계 이상의 중첩 조건문/반복문

3. **정리 목록 제안**
   - 발견한 개선점을 우선순위 순으로 나열
   - 각 항목이 왜 필요한지 설명
   - 사용자 확인 후 진행

4. **한 번에 하나씩 적용**
   - 각 structural change를 개별적으로 적용
   - 변경 후 테스트 실행 (`git stash` 없이 확인 가능한 경우)
   - 다음 항목으로 이동

5. **완료 보고**
   - 적용한 변경사항 요약
   - 이제 behavioral change를 안전하게 진행할 수 있음을 안내

## 핵심 원칙

- structural change만 수행 — 동작은 절대 변경하지 않음
- 테스트가 있다면 각 변경 후 실행하여 회귀 없음을 확인
- 각 tidying은 독립적인 커밋 대상 ("structural change: ...")
- 동작 변경이 필요해 보여도 메모만 해두고 지금은 하지 않음
