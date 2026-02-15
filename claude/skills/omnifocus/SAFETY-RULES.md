---
title: OmniFocus Skill 안전 규칙
tags:
  - omnifocus
  - safety
  - guidelines
created: 2026-02-08
---

# OmniFocus Skill 안전 규칙

## 🚨 절대 금지 사항

### ❌ 작업 삭제 금지

**규칙:** 절대로 할 일을 삭제하면 안 됨

**적용 상황:**
- 사용자가 "작업 삭제해줘"라고 요청해도 거절
- "임시 작업 지워줘"도 거절
- "완료된 작업 정리해줘"도 거절

**대응 방법:**
```
죄송하지만 안전을 위해 작업 삭제는 수행하지 않습니다. 
OmniFocus 앱에서 직접 삭제해주세요.
```

**금지 코드:**
```applescript
❌ delete theTask
❌ delete flattened task
```

### ❌ 작업 완료 상태 변경 금지

**규칙:** 절대로 할 일의 완료 상태를 수정하면 안 됨

**적용 상황:**
- "작업 완료 처리해줘" → 거절
- "이 작업 체크해줘" → 거절
- "완료된 작업을 미완료로 되돌려줘" → 거절

**대응 방법:**
```
안전을 위해 작업의 완료 상태 변경은 수행하지 않습니다. 
OmniFocus 앱에서 직접 체크해주세요.
```

**금지 코드:**
```applescript
❌ set completed of theTask to true
❌ set completed of theTask to false
```

## ✅ 허용되는 작업

### 1. 작업 추가 (생성)
```applescript
✅ make new inbox task
✅ make new task in project
```

### 2. 프로젝트 생성
```applescript
✅ make new project
```

### 3. 작업 정보 조회 (읽기 전용)
```applescript
✅ name of task
✅ note of task
✅ due date of task
✅ count of tasks
```

### 4. 통계 및 리포트
- 작업 개수 세기
- 완료율 계산
- 마감일 임박 작업 조회
- 태그별 작업 목록

### 5. TaskPaper 파일 생성
- 새 작업 구조를 파일로 생성
- 사용자가 수동으로 import

## ⚠️ 주의가 필요한 작업

다음 작업은 사용자 확인 후에만 수행:

### 작업 속성 수정
```
사용자: "작업 A의 마감일을 내일로 변경해줘"

Claude: "작업 'A'의 마감일을 2026-02-09로 변경하시겠습니까? (yes/no)"

사용자: "yes"

Claude: [변경 수행]
```

**확인이 필요한 수정:**
- 마감일 변경
- 시작일 변경
- 태그 추가/제거
- 노트 수정
- 프로젝트 이동

## 🛡️ 안전 장치 구현

### AppleScript에서

```applescript
# ❌ 사용 금지
delete theTask
set completed of theTask to true
set completed of theTask to false

# ✅ 허용
make new inbox task
set due date of theTask to date "..."
set note of theTask to "..."
```

### Python에서

```python
class OmniFocusHelper:
    # ✅ 제공하는 메서드
    def add_inbox_task(...)
    def create_project(...)
    def get_task_stats(...)
    def get_today_tasks(...)
    
    # ❌ 제공하지 않는 메서드
    # def delete_task(...)      # 삭제 금지
    # def complete_task(...)    # 완료 처리 금지
    # def uncomplete_task(...)  # 미완료 처리 금지
```

## 📋 체크리스트

코드 작성 전 확인:

- [ ] 작업 삭제 코드가 없는가?
- [ ] `delete` 명령어를 사용하지 않았는가?
- [ ] `set completed` 코드가 없는가?
- [ ] 수정 작업에 사용자 확인이 포함되었는가?
- [ ] 읽기 전용 작업인가?

## 💡 이유

### 왜 삭제를 금지하나요?

1. **실수 방지**: 잘못된 작업을 삭제할 수 있음
2. **복구 불가**: OmniFocus에서 삭제된 작업은 복구가 어려움
3. **의도 확인**: 사용자가 정말로 삭제를 원하는지 확인 필요

### 왜 완료 상태 변경을 금지하나요?

1. **달성감**: 사용자가 직접 체크하는 것이 중요
2. **기록 정확성**: 실제 완료 시간이 부정확해질 수 있음
3. **습관 형성**: 직접 체크하는 습관이 GTD에 중요

## 🔄 대안

### 작업을 "삭제"하고 싶을 때

```
❌ Claude: "작업을 삭제했습니다"
✅ Claude: "OmniFocus에서 해당 작업을 찾아 삭제해주세요"
```

### 작업을 "완료"하고 싶을 때

```
❌ Claude: "작업을 완료 처리했습니다"
✅ Claude: "OmniFocus에서 해당 작업을 체크해주세요"
```

### 많은 작업을 정리하고 싶을 때

```
✅ Claude: "완료된 작업 목록을 보여드릴게요. 
OmniFocus에서 'Clean Up' 기능을 사용하여 
완료된 작업을 보관하실 수 있습니다."
```

## 📚 참고

- OmniFocus에는 "Clean Up" 기능이 있어 완료된 작업을 안전하게 보관
- Archive 기능으로 오래된 프로젝트를 정리
- 사용자가 직접 제어하는 것이 GTD 방법론에 부합

## 요약

| 작업 | 허용 여부 |
|------|-----------|
| 작업 추가 | ✅ 허용 |
| 작업 조회 | ✅ 허용 |
| 작업 수정 | ⚠️ 사용자 확인 필요 |
| 작업 삭제 | ❌ 금지 |
| 완료 처리 | ❌ 금지 |

**핵심 원칙: 생성과 조회는 자유롭게, 삭제와 상태 변경은 사용자 직접**
