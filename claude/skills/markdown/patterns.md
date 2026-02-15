# 문서 작성 패턴 및 분석 가이드

## 문서 작성 패턴

### 기술 문서 (API 문서)

```markdown
---
title: API 문서
tags:
  - api
  - documentation
  - backend
created: 2024-01-15
---

# API 문서

## 개요

간단한 설명

## 엔드포인트

### GET /api/users

사용자 목록 조회

**요청:**
```http
GET /api/users?page=1&limit=10
```

**응답:**
```json
{
  "users": [...],
  "total": 100
}
```

**에러:**
- `400`: 잘못된 요청
- `500`: 서버 에러

## 관련 문서

- [[인증 가이드]]
- [[데이터 모델]]
```

### 개인 노트 (학습 노트)

```markdown
---
title: 학습 노트 - Python 데코레이터
tags:
  - python
  - learning
created: 2024-01-15
---

# Python 데코레이터

## 핵심 개념

데코레이터는 함수를 감싸는 함수입니다.

```python
def my_decorator(func):
    def wrapper():
        print("Before")
        func()
        print("After")
    return wrapper

@my_decorator
def say_hello():
    print("Hello!")
```

## 활용 예시

- 로깅
- 성능 측정
- 권한 검사

## 참고

- [[Python 고급 기능]]
- [[함수형 프로그래밍]]

#python/advanced
```

### 프로젝트 문서

```markdown
---
title: 프로젝트명
tags:
  - project
  - backend
status: in-progress
created: 2024-01-01
updated: 2024-01-15
---

# 프로젝트명

## 프로젝트 개요

> [!info] 프로젝트 정보
> - 시작일: 2024-01-01
> - 예상 종료: 2024-03-31

## 목표

- [ ] 목표 1
- [ ] 목표 2
- [x] 완료된 목표

## 아키텍처

```mermaid
flowchart LR
    A[Frontend] --> B[API Gateway]
    B --> C[Backend Service]
    C --> D[Database]
```

## 관련 문서

- [[요구사항 분석]]
- [[API 설계]]

#project/active
```

---

## Markdown 파일 읽기 및 분석

### 1. 구조 파악

파일을 읽을 때 확인할 항목:
- 프론트매터 추출
- 헤더 계층 분석
- 섹션 구분
- 링크 및 백링크 파악

### 2. 추출 가능한 정보

- 프론트매터 메타데이터 (제목, 태그, 날짜 등)
- 헤더 목록 및 계층
- 코드 블록 (언어별 분류)
- 링크 (위키링크, 외부 링크)
- 태그 목록
- 체크리스트 상태
- Callout 블록

### 3. 요약 생성

**요약 출력 형식:**
```markdown
## 문서 요약

**제목:** Python 데코레이터
**태그:** #python, #learning
**작성일:** 2024-01-15

**주요 내용:**
- 데코레이터 기본 개념
- 활용 예시 (로깅, 성능 측정)
- 코드 예제 3개

**관련 문서:**
- [[Python 고급 기능]]
- [[함수형 프로그래밍]]
```

### 4. 백링크 및 그래프 구조 분석

```mermaid
graph LR
    A[현재 문서] --> B[참조 문서 1]
    A --> C[참조 문서 2]
    D[백링크 문서 1] --> A
    E[백링크 문서 2] --> A
```

---

## 추가 도구 및 팁

### Obsidian 플러그인 활용

- **Templater**: 템플릿 자동화
- **Dataview**: 메타데이터 쿼리
- **Calendar**: 일일 노트
- **Graph View**: 관계 시각화
- **Excalidraw**: 다이어그램 그리기

### 파일 네이밍 규칙

```
✅ 좋은 파일명:
- Python-Decorators.md
- 2024-01-15-Daily-Note.md
- API-Design-Guidelines.md

❌ 피할 파일명:
- file (1).md  # 공백, 괄호
- 한글 띄어쓰기.md  # 공백
- special@chars#.md  # 특수문자
```

### 폴더 구조 예시 (PARA)

```
vault/
├── 00-Inbox/           # 임시 노트
├── 01-Projects/        # 프로젝트
├── 02-Areas/           # 주제별 영역
├── 03-Resources/       # 참고 자료
├── 04-Archive/         # 보관
└── Templates/          # 템플릿
```
