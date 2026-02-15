# 예시, 모범 사례, 리포트

## AppleScript vs TaskPaper 비교

| 기능 | AppleScript | TaskPaper |
|------|-------------|-----------|
| OmniFocus 실행 필요 | 필수 | 불필요 |
| 실시간 데이터 읽기 | ✅ 가능 | ❌ 불가능 |
| 작업 직접 추가 | ✅ 즉시 추가 | ⚠️ 수동 import 필요 |
| 복잡한 쿼리 | ✅ 가능 | ❌ 불가능 |
| 플랫폼 | macOS만 | 크로스 플랫폼 |
| 백업/버전관리 | ⚠️ 어려움 | ✅ 쉬움 |
| 사용 난이도 | 중급 | 초급 |

**언제 무엇을 쓸까:**

| 시나리오 | 권장 방식 |
|---------|---------|
| 실시간 작업 현황 확인 | AppleScript |
| 작업 즉시 추가/수정 | AppleScript |
| 특정 태그/마감일 쿼리 | AppleScript |
| 일괄 작업 생성 | TaskPaper |
| 템플릿 기반 프로젝트 | TaskPaper |
| 비-macOS 환경 | TaskPaper |

---

## 다른 도구와의 연동

### GitHub 이슈 → OmniFocus 작업

**입력:**
```json
{
  "title": "API 엔드포인트 추가",
  "body": "사용자 프로필 조회 API 필요\n- GET /api/users/:id\n- 인증 필요",
  "labels": ["enhancement", "backend"],
  "milestone": "v2.0"
}
```

**TaskPaper 출력:**
```
GitHub Issues - v2.0:
	- API 엔드포인트 추가 @context(Development) @tags(enhancement, backend)
		- GET /api/users/:id 구현 @estimate(120)
		- 인증 미들웨어 추가 @estimate(60)
		- API 문서 업데이트 @estimate(30)
		- 테스트 코드 작성 @estimate(90)
```

### 이메일 → OmniFocus 작업

**입력:**
```
제목: 프로젝트 킥오프 미팅 준비
내용:
다음 주 화요일 프로젝트 킥오프 미팅이 있습니다.
- 프레젠테이션 자료 준비
- 참석자 명단 확인
- 회의실 예약
```

**TaskPaper 출력:**
```
프로젝트 킥오프 미팅 준비:
	- 프레젠테이션 자료 작성 @context(Computer) @estimate(180) @defer(2026-02-08)
	- 참석자 명단 확인 @context(Computer) @estimate(15)
	- 회의실 예약 @context(Office) @estimate(10)
	- 미팅 진행 @context(Meeting) @due(2026-02-11) @flagged
```

### 회의록 → OmniFocus 작업

**입력:**
```
2026-02-08 팀 회의
참석자: Alice, Bob, Charlie

액션 아이템:
- Alice: 디자인 시안 3개 준비 (2/10까지)
- Bob: 데이터베이스 스키마 리뷰
- Charlie: 고객 피드백 정리
- 모두: 다음 주 수요일 리뷰 미팅
```

**TaskPaper 출력:**
```
2026-02-08 팀 회의 후속 작업:
	- 디자인 시안 3개 준비 @context(Computer) @due(2026-02-10) @note(담당: Alice)
	- 데이터베이스 스키마 리뷰 @context(Development) @note(담당: Bob)
	- 고객 피드백 정리 @context(Computer) @note(담당: Charlie)
	- 리뷰 미팅 참석 @context(Meeting) @due(2026-02-12) @flagged
```

---

## 프로젝트 검토 리포트

AppleScript로 데이터를 수집한 후 다음 형식으로 Markdown 리포트를 생성합니다:

```markdown
# OmniFocus 프로젝트 검토 리포트
작성일: 2026-02-08

## 📊 전체 요약

- 총 프로젝트: X개
- 총 작업: Y개
- 완료된 작업: Z개
- 진행률: P%

## 🔥 긴급/중요 작업 (Flagged)

1. 작업명 (@context, @due)
2. 작업명 (@context, @due)

## ⏰ 이번 주 마감 작업

1. 작업명 (@due: 2026-02-10)
2. 작업명 (@due: 2026-02-12)

## 📂 프로젝트별 현황

### 프로젝트 A
- 진행 중: 3개
- 완료: 2개
- 다음 액션: 작업명

## ⏸️ 대기 중인 작업 (@context(Waiting))

1. 작업명 - 대기 이유
```

**리포트 생성 트리거:**
- "OmniFocus 검토해줘"
- "프로젝트 현황 보여줘"
- "이번 주 할 일 정리해줘"
- "작업 우선순위 알려줘"

---

## 모범 사례

### ✅ 좋은 패턴

**명확하고 실행 가능한 작업 이름:**
```
✅ 클라이언트에게 프로젝트 진행 상황 이메일 보내기
❌ 클라이언트 관리
```

**적절한 컨텍스트 사용:**
```
✅ - 코드 리뷰 @context(Development)
✅ - 회의실 예약 @context(Office)
❌ - 작업 처리 @context(General)
```

**프로젝트는 결과, 작업은 행동:**
```
✅ 프로젝트: 웹사이트 리뉴얼
   작업: 디자인 시안 작성
❌ 프로젝트: 디자인하기
   작업: 웹사이트
```

**날짜 사용:**
```
✅ @defer(2026-02-10) @due(2026-02-15)  # 시작일과 마감일 모두 설정
❌ @defer(2026-02-15) @due(2026-02-10)  # 시작일이 마감일보다 늦음
```

### ❌ 안티패턴

```
❌ - 확인하기          # 애매한 작업 이름
❌ - 처리
❌ - 전체 프로젝트 완료 @estimate(9999)  # 너무 큰 작업
❌ - 보고서 작성        # @context 없음

❌ 프로젝트:
    - 작업  # 공백으로 들여쓰기 (탭 사용해야 함)
```

---

## 예시 워크플로우

### 워크플로우 1: 일일 작업 계획

**사용자:** "오늘 할 일을 OmniFocus에 정리해줘."

1. 자연어 분석
2. 컨텍스트 자동 할당
3. AppleScript로 직접 추가 또는 TaskPaper 파일 생성
4. 결과 요약 보고

### 워크플로우 2: 프로젝트 구조 생성

**사용자:** "모바일 앱 개발 프로젝트를 만들어줘."

1. 프로젝트 계층 구조 생성
2. 각 단계별 일반적인 작업 추가
3. 적절한 태그와 예상 시간 설정
4. AppleScript 실행 또는 TaskPaper 파일 생성

### 워크플로우 3: 주간 검토

**사용자:** "이번 주 OmniFocus 작업 검토해줘."

1. AppleScript로 데이터 수집 (또는 사용자가 export 파일 업로드)
2. 진행 상황, 마감일, 우선순위 분석
3. Markdown 리포트 생성
