# TaskPaper 형식 가이드

OmniFocus가 네이티브로 지원하는 TaskPaper 형식의 상세 레퍼런스입니다.

## 기본 구조

```
프로젝트 이름:
	- 작업 1 @태그(값)
	- 작업 2 @태그(값)
		- 하위 작업 2.1
		- 하위 작업 2.2
	- 작업 3
```

**규칙:**
- **프로젝트**: 끝에 콜론(`:`)
- **작업**: 하이픈(`-`)으로 시작
- **들여쓰기**: 탭 문자 사용 (공백 사용 금지)
- **태그**: `@태그명(값)` 형식

---

## OmniFocus 태그 (Metadata)

### @context (컨텍스트)

작업을 수행할 환경이나 도구:

```
- 이메일 답장 @context(Computer)
- 전화하기 @context(Phone)
- 마트 가기 @context(Errands)
- 코드 리뷰 @context(Development)
- 회의 준비 @context(Office)
```

**일반적인 컨텍스트:**
- `Computer`: 컴퓨터 작업
- `Phone`: 전화 통화
- `Office`: 사무실에서만 가능
- `Home`: 집에서만 가능
- `Errands`: 외출/심부름
- `Development`: 개발 작업
- `Meeting`: 회의 관련
- `Waiting`: 다른 사람 응답 대기

### @defer (시작일)

이 날짜 이후에만 작업 표시:

```
- 분기 보고서 작성 @defer(2026-03-01)
- 여행 계획 세우기 @defer(2026-02-15)
```

### @due (마감일)

```
- 세금 신고 @due(2026-04-15)
- 프로젝트 제안서 @due(2026-02-28)
```

### @flagged

중요하거나 긴급한 작업:

```
- 클라이언트 미팅 준비 @flagged
- 긴급 버그 수정 @flagged
```

### @parallel (병렬)

하위 작업을 순서 없이 동시 진행 가능:

```
프로젝트 준비: @parallel(true)
	- 자료 수집
	- 팀원 섭외
	- 예산 계획
```

### @autodone

하위 작업이 모두 완료되면 자동으로 완료 처리:

```
웹사이트 런칭: @autodone(true)
	- 디자인 완료
	- 개발 완료
	- 테스트 완료
```

### @repeat (반복)

```
- 주간 리뷰 @repeat-method(start-after-completion) @repeat-rule(FREQ=WEEKLY;INTERVAL=1)
- 월간 보고서 @repeat-method(fixed) @repeat-rule(FREQ=MONTHLY;INTERVAL=1)
- 매일 운동 @repeat-method(due-after-completion) @repeat-rule(FREQ=DAILY;INTERVAL=1)
```

**반복 방식:**
- `start-after-completion`: 완료 후 시작일 기준
- `due-after-completion`: 완료 후 마감일 기준
- `fixed`: 고정된 날짜 반복

**반복 규칙 (iCalendar 형식):**
- `FREQ=DAILY`: 매일
- `FREQ=WEEKLY`: 매주
- `FREQ=MONTHLY`: 매월
- `INTERVAL=n`: n일/주/월마다

### @estimate (예상 시간, 분 단위)

```
- 문서 작성 @estimate(120)
- 코드 리뷰 @estimate(30)
```

### @tags (사용자 정의 태그)

```
- API 문서 작성 @tags(documentation, api)
- 버그 수정 @tags(bug, urgent)
```

### @note (노트)

```
- 클라이언트 미팅 @note(안건: 프로젝트 진행 상황, Q1 목표)
```

---

## 계층 구조

```
프로젝트:
	하위 프로젝트:
		- 작업 1
		- 작업 2
			- 세부 작업 2.1
			- 세부 작업 2.2
	- 작업 3
```

**규칙:**
- 프로젝트 안에 프로젝트 중첩 가능
- 작업 안에 하위 작업 중첩 가능
- 탭으로 들여쓰기 (공백 사용 금지)

---

## TaskPaper 생성 패턴

### 패턴 1: 간단한 작업 목록

```
오늘 할 일:
	- 이메일 확인 @context(Computer) @defer(2026-02-08)
	- 회의 준비 @context(Office) @due(2026-02-08)
	- 보고서 작성 @context(Computer) @estimate(120)
```

### 패턴 2: 프로젝트 구조

```
웹사이트 리뉴얼:
	디자인 단계:
		- 와이어프레임 작성 @context(Computer) @estimate(180)
		- 목업 디자인 @context(Computer) @estimate(240)
		- 디자인 승인 @context(Meeting)
	개발 단계:
		- 프론트엔드 개발 @context(Development) @estimate(960)
		- 백엔드 API 개발 @context(Development) @estimate(720)
		- 데이터베이스 마이그레이션 @context(Development) @estimate(240)
	테스트 단계:
		- 단위 테스트 작성 @context(Development) @estimate(180)
		- 통합 테스트 @context(Development) @estimate(120)
		- 사용자 테스트 @context(Office) @estimate(240)
	- 프로덕션 배포 @context(Development) @flagged
```

### 패턴 3: 반복 작업

```
정기 작업:
	- 주간 계획 세우기 @context(Computer) @defer(2026-02-10) @repeat-method(start-after-completion) @repeat-rule(FREQ=WEEKLY;BYDAY=MO)
	- 월간 리뷰 @context(Computer) @defer(2026-03-07) @repeat-method(fixed) @repeat-rule(FREQ=MONTHLY;BYDAY=1FR)
```

### 패턴 4: 컨텍스트별 분류

```
업무 작업:
	- API 문서 작성 @context(Development) @tags(documentation)
	- 버그 수정 @context(Development) @tags(bug) @flagged
	- 코드 리뷰 @context(Development) @estimate(60)
	- 클라이언트 전화 @context(Phone) @due(2026-02-08)
	- 파트너사 연락 @context(Phone)
```

### 패턴 5: 대기 작업

```
대기 중인 작업:
	- 디자인 팀 피드백 확인 @context(Waiting) @note(디자인 팀에 목업 전달 완료, 2026-02-05)
	- 법무팀 계약서 승인 확인 @context(Waiting) @note(법무팀에 계약서 제출, 2026-02-06)
```

---

## 자연어를 TaskPaper로 변환하기

### 변환 프로세스

1. **작업 식별**: 동사(하다, 만들다, 작성하다 등)로 시작하는 항목 찾기
2. **프로젝트 구조 파악**: 관련 작업들을 그룹화
3. **컨텍스트 추론**: 작업 특성에 맞는 컨텍스트 자동 할당
4. **날짜 추출**: "오늘", "내일", "다음 주" 등을 구체적 날짜로 변환
5. **우선순위 판단**: "긴급", "중요" 등의 키워드로 @flagged 결정
6. **예상 시간 계산**: 작업 복잡도에 따라 @estimate 설정

### 변환 예시

**입력:**
```
다음 주까지 분기 보고서를 작성해야 해.
먼저 데이터 수집하고, 차트 만들고,
최종 리뷰 받아야 해. 긴급한 작업이야.
```

**출력:**
```
분기 보고서 작성:
	- 데이터 수집 @context(Computer) @estimate(180) @defer(2026-02-08)
	- 차트 및 그래프 작성 @context(Computer) @estimate(120)
	- 초안 작성 @context(Computer) @estimate(240)
	- 최종 리뷰 요청 @context(Office) @due(2026-02-14) @flagged
```

분석:
- "다음 주까지" → `@due(2026-02-14)`
- "긴급한" → `@flagged`
- 각 작업에 적절한 컨텍스트와 예상 시간 할당

---

## OmniFocus로 가져오기

### 방법 1: 파일로 저장 후 import

1. TaskPaper 형식을 `.taskpaper` 파일로 저장
2. OmniFocus에서 `File > Import` 선택
3. `.taskpaper` 파일 선택

### 방법 2: 클립보드 복사 후 붙여넣기

1. TaskPaper 텍스트를 클립보드에 복사
2. OmniFocus에서 원하는 위치 선택 (Inbox 또는 프로젝트)
3. `Cmd+V`로 붙여넣기

### 방법 3: Quick Entry 사용

1. OmniFocus Quick Entry 열기 (`Cmd+Opt+Space`)
2. TaskPaper 텍스트 붙여넣기
3. Enter로 작업 생성

### 파일명 규칙

```
project-tasks.taskpaper
weekly-review.taskpaper
daily-tasks-2026-02-08.taskpaper
```

파일은 사용자가 쉽게 접근할 수 있는 위치에 저장합니다.
