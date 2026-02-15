---
name: plan
description: "Create a plan.md for TDD implementation. Use when the user wants to plan a feature or set of tests to implement."
disable-model-invocation: true
allowed-tools: Read, Write, Glob
---

# TDD Plan Generator

구현할 기능을 분석하여 `tdd-cycle-executor`가 사용할 `plan.md`를 생성합니다.

## 워크플로우

1. **기존 plan.md 확인**
   - 프로젝트 루트에 `plan.md`가 있으면 읽어서 현재 진행 상황 파악
   - 없으면 새로 생성

2. **구현 범위 파악**
   - 사용자가 구현할 기능/요구사항을 확인
   - 불명확한 부분은 질문하여 명확히 함 (추정하지 않음)

3. **기존 코드 탐색**
   - 관련 파일, 인터페이스, 테스트 패턴 파악
   - 프로젝트의 테스트 네이밍 컨벤션 확인

4. **테스트 목록 작성**
   - 가장 단순한 케이스부터 복잡한 케이스 순으로 정렬
   - 각 테스트는 하나의 명확한 동작을 검증
   - 엣지 케이스(빈 입력, 경계값, 오류 상황) 포함

5. **plan.md 생성/업데이트**

## plan.md 형식

```markdown
# <기능명> 구현 계획

## 목표
<구현하려는 기능의 간략한 설명>

## 테스트 목록

- [ ] <가장 단순한 케이스: 예) 빈 입력 처리>
- [ ] <기본 동작: 예) 단일 요소 처리>
- [ ] <일반 케이스: 예) 여러 요소 처리>
- [ ] <경계값: 예) 최대/최소 입력>
- [ ] <오류 케이스: 예) 잘못된 입력 처리>
- [ ] <엣지 케이스: 예) 중복, null 등>
```

## 주의사항

- 한 번에 구현할 수 있는 단위로 테스트를 작게 쪼갤 것
- YAGNI: 현재 요구사항에 필요한 테스트만 작성
- 테스트 순서는 Red → Green이 자연스럽게 흐르도록 구성
