---
name: omnifocus
description: OmniFocus 할 일 관리 최적화. AppleScript로 직접 읽기/쓰기, TaskPaper 형식 변환, 프로젝트 구조 자동 생성, 작업 검토 리포트 생성. GTD(Getting Things Done) 방법론 기반.
---

# OmniFocus Skill

OmniFocus 할 일 관리를 최적화하는 skill입니다. AppleScript로 OmniFocus를 직접 제어하거나 TaskPaper 형식을 사용하여 자연어를 구조화된 작업으로 변환하고, GTD 방법론에 맞춰 프로젝트를 관리합니다.

## 언제 이 Skill을 사용하나요?

**작업 생성:**
- 자연어 설명을 OmniFocus 작업으로 직접 추가
- 프로젝트와 하위 작업 구조 자동 생성
- 반복 작업 설정

**작업 읽기:**
- OmniFocus에서 현재 작업 목록 가져오기
- 프로젝트 구조 분석
- 특정 컨텍스트/태그의 작업 검색

**작업 관리:**
- 프로젝트 검토 리포트 생성
- 작업 우선순위 정리

**워크플로우:**
- 다른 도구(GitHub, 이메일)에서 작업 가져오기
- 회의록이나 메모를 작업 목록으로 변환

---

## 🚨 중요: 절대 금지 사항

다음 작업은 **어떤 상황에서도 절대 수행하지 않습니다**:

### ❌ 작업 삭제 금지
- **절대 할 일을 삭제하면 안 됨**
- 사용자가 명시적으로 "삭제해줘"라고 요청해도 거절
- 대신 사용자에게 OmniFocus 앱에서 직접 삭제하도록 안내

**거절 메시지 예시:**
```
죄송하지만 안전을 위해 작업 삭제는 수행하지 않습니다.
OmniFocus 앱에서 직접 삭제해주세요.
```

### ❌ 작업 상태 수정 금지
- **절대 할 일의 완료 상태를 변경하면 안 됨**
- `completed` 속성을 `true`로 설정 금지
- 작업을 완료 처리하거나 미완료로 되돌리는 것 금지
- 사용자가 "작업 완료 처리해줘"라고 요청해도 거절

**거절 메시지 예시:**
```
안전을 위해 작업의 완료 상태 변경은 수행하지 않습니다.
OmniFocus 앱에서 직접 체크해주세요.
```

### ✅ 허용되는 작업

- ✅ 새 작업 추가 (Inbox 또는 프로젝트)
- ✅ 새 프로젝트 생성
- ✅ 작업 정보 조회 (읽기 전용)
- ✅ 작업 속성 조회 (이름, 노트, 태그, 날짜 등)
- ✅ 통계 및 리포트 생성
- ✅ TaskPaper 파일 생성

### ⚠️ 주의가 필요한 작업

다음 작업은 사용자 확인 후에만 수행:
- ⚠️ 작업 속성 수정 (날짜, 태그, 노트 등)
- ⚠️ 프로젝트 이름 변경
- ⚠️ 태그 추가/제거

**확인 메시지 예시:**
```
"작업 A의 마감일을 2026-02-15로 변경하시겠습니까? (yes/no)"
```

### 🛡️ 안전 장치

코드에서 다음을 절대 사용하지 않습니다:

**AppleScript 금지 명령:**
```applescript
❌ delete theTask                    # 작업 삭제
❌ set completed of theTask to true  # 완료 처리
❌ set completed of theTask to false # 미완료 처리
```

---

## 핵심 원칙

### 두 가지 접근 방식

**A. AppleScript 직접 제어 (권장)**
- OmniFocus 앱이 실행 중일 때 사용
- 실시간으로 작업 읽기/쓰기 가능
- macOS 환경에서만 가능

**B. TaskPaper 형식**
- OmniFocus가 실행 중이 아닐 때
- 파일 기반 작업 생성, 크로스 플랫폼 호환

**사용 우선순위:**
1. macOS + OmniFocus 실행 중 → AppleScript 사용
2. macOS + OmniFocus 미실행 또는 비-macOS → TaskPaper 사용

### 실행 방식 결정 로직

```bash
# macOS 여부 확인
if [[ "$(uname)" == "Darwin" ]]; then
    # OmniFocus 실행 여부 확인
    if osascript -e 'tell application "System Events" to (name of processes) contains "OmniFocus"' 2>/dev/null; then
        USE_APPLESCRIPT=true
    else
        USE_TASKPAPER=true
    fi
else
    USE_TASKPAPER=true
fi
```

| 작업 유형 | AppleScript 가능 시 | 불가능 시 |
|---------|------------------|---------|
| 읽기 | AppleScript 사용 | 사용자에게 export 요청 |
| 쓰기 | AppleScript 사용 (즉시 반영) | TaskPaper 파일 생성 |
| 분석/리포트 | AppleScript로 데이터 수집 | 업로드된 TaskPaper 분석 |

AppleScript를 사용할 수 없을 때는 사용자에게 명확히 알립니다:
```
"OmniFocus가 실행되지 않았거나 macOS 환경이 아닙니다.
TaskPaper 파일을 생성했으니 OmniFocus에서 import 해주세요."
```

---

## 추가 참고 자료

- AppleScript 제어 상세 코드 → [applescript.md](applescript.md)
- TaskPaper 형식 가이드 → [taskpaper.md](taskpaper.md)
- 도구 연동, 모범 사례, 리포트 예시 → [examples.md](examples.md)

---

## 체크리스트

**TaskPaper 생성 시:**
- [ ] 프로젝트는 콜론(`:`)으로 끝남
- [ ] 작업은 하이픈(`-`)으로 시작
- [ ] 들여쓰기는 탭 문자 사용 (공백 금지)
- [ ] 모든 작업에 `@context` 태그 포함
- [ ] 날짜는 `YYYY-MM-DD` 형식

**안전 규칙 확인:**
- [ ] 작업 삭제 코드가 없음 (delete 명령 사용 금지)
- [ ] 작업 완료 상태 변경 코드가 없음 (set completed 금지)
- [ ] 수정 작업은 사용자 확인 요청 포함
