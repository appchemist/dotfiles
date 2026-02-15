# AppleScript 직접 제어

OmniFocus를 AppleScript로 제어하는 상세 코드 레퍼런스입니다.

## OmniFocus 실행 확인

```applescript
tell application "System Events"
    set isRunning to (name of processes) contains "OmniFocus"
end tell
```

---

## 작업 읽기

### 모든 작업 가져오기

```applescript
tell application "OmniFocus"
    tell default document
        set allTasks to flattened tasks
        repeat with aTask in allTasks
            set taskName to name of aTask
            set taskNote to note of aTask
        end repeat
    end tell
end tell
```

### Inbox 작업 가져오기

```applescript
tell application "OmniFocus"
    tell default document
        set inboxTasks to tasks of inbox
        repeat with aTask in inboxTasks
            name of aTask
            note of aTask
        end repeat
    end tell
end tell
```

### 특정 프로젝트 작업 가져오기

```applescript
tell application "OmniFocus"
    tell default document
        set theProject to first flattened project whose name is "웹사이트 리뉴얼"
        set projectTasks to tasks of theProject
        repeat with aTask in projectTasks
            name of aTask
        end repeat
    end tell
end tell
```

### 오늘 마감 작업 가져오기

```applescript
tell application "OmniFocus"
    tell default document
        set today to current date
        set todayTasks to flattened tasks whose due date is today
        repeat with aTask in todayTasks
            name of aTask
            due date of aTask
        end repeat
    end tell
end tell
```

### 특정 태그의 작업 가져오기

```applescript
tell application "OmniFocus"
    tell default document
        set theTag to first flattened tag whose name is "긴급"
        set taggedTasks to tasks of theTag
        repeat with aTask in taggedTasks
            name of aTask
        end repeat
    end tell
end tell
```

---

## 작업 생성

### 간단한 작업 추가 (Inbox)

```applescript
tell application "OmniFocus"
    tell default document
        set newTask to make new inbox task with properties {name:"이메일 답장"}
        set note of newTask to "클라이언트 A에게 프로젝트 진행 상황 전달"
    end tell
end tell
```

### 속성이 있는 작업 추가

```applescript
tell application "OmniFocus"
    tell default document
        set newTask to make new inbox task with properties ¬
            {name:"분기 보고서 작성", ¬
            note:"Q4 2025 실적 정리", ¬
            due date:date "Friday, February 14, 2026 at 5:00:00 PM", ¬
            defer date:date "Monday, February 10, 2026 at 9:00:00 AM", ¬
            flagged:true, ¬
            estimated minutes:180}
    end tell
end tell
```

### 프로젝트에 작업 추가

```applescript
tell application "OmniFocus"
    tell default document
        try
            set theProject to first flattened project whose name is "웹사이트 리뉴얼"
        on error
            set theProject to make new project with properties {name:"웹사이트 리뉴얼"}
        end try

        tell theProject
            make new task with properties {name:"디자인 시안 작성"}
            make new task with properties {name:"프론트엔드 개발"}
        end tell
    end tell
end tell
```

### 태그 할당

```applescript
tell application "OmniFocus"
    tell default document
        set newTask to make new inbox task with properties {name:"코드 리뷰"}

        try
            set devTag to first flattened tag whose name is "개발"
        on error
            set devTag to make new tag with properties {name:"개발"}
        end try

        add devTag to tags of newTask
    end tell
end tell
```

### 하위 작업이 있는 프로젝트 생성

```applescript
tell application "OmniFocus"
    tell default document
        set newProject to make new project with properties {name:"모바일 앱 개발"}

        tell newProject
            set task1 to make new task with properties {name:"요구사항 분석"}
            set task2 to make new task with properties {name:"UI 디자인"}
            set task3 to make new task with properties {name:"개발"}

            tell task3
                make new task with properties {name:"프론트엔드"}
                make new task with properties {name:"백엔드"}
            end tell
        end tell
    end tell
end tell
```

---

## 작업 업데이트 (사용자 확인 필요)

```applescript
tell application "OmniFocus"
    tell default document
        set theTask to first flattened task whose name is "보고서 작성"
        set due date of theTask to date "Friday, February 14, 2026 at 5:00:00 PM"
        set flagged of theTask to true
        set estimated minutes of theTask to 240
        set note of theTask to "업데이트된 노트 내용"
    end tell
end tell
```

---

## 반복 작업 설정

```applescript
tell application "OmniFocus"
    tell default document
        set newTask to make new inbox task with properties {name:"주간 리뷰"}
        tell newTask
            set repetition rule to "FREQ=WEEKLY;BYDAY=MO"
            set defer date to date "Monday, February 10, 2026 at 9:00:00 AM"
        end tell
    end tell
end tell
```

---

## AppleScript 사용 패턴

### 패턴 1: 자연어를 직접 작업으로 추가

```applescript
tell application "OmniFocus"
    tell default document
        try
            set computerTag to first flattened tag whose name is "Computer"
        on error
            set computerTag to make new tag with properties {name:"Computer"}
        end try

        try
            set meetingTag to first flattened tag whose name is "Meeting"
        on error
            set meetingTag to make new tag with properties {name:"Meeting"}
        end try

        set task1 to make new inbox task with properties ¬
            {name:"이메일 확인", estimated minutes:30}
        add computerTag to tags of task1

        set task2 to make new inbox task with properties ¬
            {name:"팀 미팅 준비", ¬
            due date:date "Friday, February 8, 2026 at 2:00:00 PM"}
        add meetingTag to tags of task2

        set task3 to make new inbox task with properties ¬
            {name:"보고서 작성", estimated minutes:180}
        add computerTag to tags of task3
    end tell
end tell
```

### 패턴 2: 프로젝트 구조 생성

```applescript
tell application "OmniFocus"
    tell default document
        set mainProject to make new project with properties {name:"웹사이트 리뉴얼"}

        tell mainProject
            set designTask to make new task with properties {name:"디자인 단계"}
            tell designTask
                make new task with properties {name:"와이어프레임 작성", estimated minutes:180}
                make new task with properties {name:"디자인 시안 제작", estimated minutes:480}
            end tell

            set devTask to make new task with properties {name:"개발 단계"}
            tell devTask
                make new task with properties {name:"프론트엔드 개발", estimated minutes:960}
                make new task with properties {name:"백엔드 개발", estimated minutes:720}
            end tell

            set testTask to make new task with properties {name:"테스트 단계"}
            tell testTask
                make new task with properties {name:"단위 테스트", estimated minutes:180}
                make new task with properties {name:"통합 테스트", estimated minutes:120}
            end tell
        end tell
    end tell
end tell
```

### 패턴 3: 현재 작업 분석 및 통계 수집

```applescript
tell application "OmniFocus"
    tell default document
        set totalTasks to count of flattened tasks
        set completedTasks to count of (flattened tasks whose completed is true)
        set remainingTasks to count of (flattened tasks whose completed is false)

        set today to current date
        set todayTasks to flattened tasks whose due date is today and completed is false
        set urgentTasks to flattened tasks whose flagged is true and completed is false

        return {totalTasks:totalTasks, ¬
                completedTasks:completedTasks, ¬
                remainingTasks:remainingTasks, ¬
                todayTasks:todayTasks, ¬
                urgentTasks:urgentTasks}
    end tell
end tell
```

### 패턴 4: GitHub 이슈를 OmniFocus에 추가

```applescript
tell application "OmniFocus"
    tell default document
        try
            set githubProject to first flattened project whose name is "GitHub Issues"
        on error
            set githubProject to make new project with properties {name:"GitHub Issues"}
        end try

        tell githubProject
            set issueTask to make new task with properties ¬
                {name:"API 성능 개선", ¬
                note:"응답 시간 500ms 이하로 단축\n캐싱 적용\n쿼리 최적화"}

            tell issueTask
                make new task with properties {name:"캐싱 레이어 추가", estimated minutes:180}
                make new task with properties {name:"쿼리 최적화", estimated minutes:120}
            end tell
        end tell
    end tell
end tell
```

---

## Bash Tool로 AppleScript 실행

```bash
osascript <<EOF
tell application "OmniFocus"
    tell default document
        make new inbox task with properties {name:"새 작업"}
    end tell
end tell
EOF
```

## Python으로 AppleScript 실행

```python
import subprocess

def run_applescript(script):
    """AppleScript 실행"""
    process = subprocess.run(
        ['osascript', '-e', script],
        capture_output=True,
        text=True
    )
    return process.stdout.strip()

script = '''
tell application "OmniFocus"
    tell default document
        count of flattened tasks
    end tell
end tell
'''

result = run_applescript(script)
print(f"Total tasks: {result}")
```

## 날짜 처리

AppleScript의 날짜 형식은 까다로우므로 주의가 필요합니다:

```python
from datetime import datetime, timedelta

def format_applescript_date(dt):
    """Python datetime을 AppleScript 날짜 형식으로 변환"""
    # 예: "Friday, February 14, 2026 at 5:00:00 PM"
    return dt.strftime('%A, %B %d, %Y at %I:%M:%S %p')

due_date = datetime.now() + timedelta(days=7)
due_date_str = format_applescript_date(due_date)

script = f'''
tell application "OmniFocus"
    tell default document
        make new inbox task with properties {{name:"작업", due date:date "{due_date_str}"}}
    end tell
end tell
'''
```
