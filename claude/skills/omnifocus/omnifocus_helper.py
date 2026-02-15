#!/usr/bin/env python3
"""
OmniFocus AppleScript Helper
OmniFocus를 Python에서 제어하기 위한 헬퍼 함수들
"""

import subprocess
from datetime import datetime, timedelta
from typing import Optional, List, Dict, Any


class OmniFocusHelper:
    """OmniFocus AppleScript 헬퍼 클래스"""
    
    @staticmethod
    def is_running() -> bool:
        """OmniFocus가 실행 중인지 확인"""
        script = '''
        tell application "System Events"
            (name of processes) contains "OmniFocus"
        end tell
        '''
        try:
            result = OmniFocusHelper._run_applescript(script)
            return result.strip().lower() == 'true'
        except:
            return False
    
    @staticmethod
    def _run_applescript(script: str) -> str:
        """AppleScript 실행"""
        process = subprocess.run(
            ['osascript', '-e', script],
            capture_output=True,
            text=True
        )
        if process.returncode != 0:
            raise Exception(f"AppleScript error: {process.stderr}")
        return process.stdout
    
    @staticmethod
    def _format_date(dt: datetime) -> str:
        """Python datetime을 AppleScript 날짜 형식으로 변환"""
        # 예: "Friday, February 14, 2026 at 5:00:00 PM"
        return dt.strftime('%A, %B %d, %Y at %I:%M:%S %p')
    
    @staticmethod
    def add_inbox_task(
        name: str,
        note: Optional[str] = None,
        due_date: Optional[datetime] = None,
        defer_date: Optional[datetime] = None,
        flagged: bool = False,
        estimated_minutes: Optional[int] = None,
        tags: Optional[List[str]] = None
    ) -> str:
        """Inbox에 작업 추가"""
        
        # 기본 속성
        properties = [f'name:"{name}"']
        
        if note:
            properties.append(f'note:"{note}"')
        if due_date:
            properties.append(f'due date:date "{OmniFocusHelper._format_date(due_date)}"')
        if defer_date:
            properties.append(f'defer date:date "{OmniFocusHelper._format_date(defer_date)}"')
        if flagged:
            properties.append('flagged:true')
        if estimated_minutes:
            properties.append(f'estimated minutes:{estimated_minutes}')
        
        props_str = ', '.join(properties)
        
        script = f'''
        tell application "OmniFocus"
            tell default document
                set newTask to make new inbox task with properties {{{props_str}}}
        '''
        
        # 태그 추가
        if tags:
            for tag in tags:
                script += f'''
                try
                    set theTag to first flattened tag whose name is "{tag}"
                on error
                    set theTag to make new tag with properties {{name:"{tag}"}}
                end try
                add theTag to tags of newTask
                '''
        
        script += '''
                return name of newTask
            end tell
        end tell
        '''
        
        return OmniFocusHelper._run_applescript(script).strip()
    
    @staticmethod
    def create_project(
        name: str,
        tasks: Optional[List[Dict[str, Any]]] = None
    ) -> str:
        """프로젝트 생성"""
        
        script = f'''
        tell application "OmniFocus"
            tell default document
                set newProject to make new project with properties {{name:"{name}"}}
        '''
        
        if tasks:
            script += '''
                tell newProject
            '''
            for task in tasks:
                task_name = task.get('name', '')
                task_note = task.get('note', '')
                estimate = task.get('estimated_minutes', 0)
                
                task_props = [f'name:"{task_name}"']
                if task_note:
                    task_props.append(f'note:"{task_note}"')
                if estimate:
                    task_props.append(f'estimated minutes:{estimate}')
                
                props_str = ', '.join(task_props)
                script += f'''
                    make new task with properties {{{props_str}}}
                '''
            
            script += '''
                end tell
            '''
        
        script += '''
                return name of newProject
            end tell
        end tell
        '''
        
        return OmniFocusHelper._run_applescript(script).strip()
    
    @staticmethod
    def get_task_stats() -> Dict[str, int]:
        """작업 통계 조회"""
        
        script = '''
        tell application "OmniFocus"
            tell default document
                set totalTasks to count of flattened tasks
                set completedTasks to count of (flattened tasks whose completed is true)
                set remainingTasks to count of (flattened tasks whose completed is false)
                set inboxCount to count of tasks of inbox
                set urgentCount to count of (flattened tasks whose flagged is true and completed is false)
                
                return totalTasks & "," & completedTasks & "," & remainingTasks & "," & inboxCount & "," & urgentCount
            end tell
        end tell
        '''
        
        result = OmniFocusHelper._run_applescript(script).strip()
        total, completed, remaining, inbox, urgent = map(int, result.split(','))
        
        return {
            'total': total,
            'completed': completed,
            'remaining': remaining,
            'inbox': inbox,
            'urgent': urgent
        }
    
    @staticmethod
    def get_today_tasks() -> List[str]:
        """오늘 마감 작업 목록"""
        
        script = '''
        tell application "OmniFocus"
            tell default document
                set today to current date
                set hours of today to 0
                set minutes of today to 0
                set seconds of today to 0
                set tomorrow to today + (1 * days)
                
                set todayTasks to flattened tasks whose (due date ≥ today) and (due date < tomorrow) and (completed is false)
                
                set taskNames to {}
                repeat with aTask in todayTasks
                    set end of taskNames to name of aTask
                end repeat
                
                set AppleScript's text item delimiters to "|"
                return taskNames as text
            end tell
        end tell
        '''
        
        result = OmniFocusHelper._run_applescript(script).strip()
        if not result:
            return []
        return result.split('|')


# === 안전 규칙 ===
# 다음 메서드들은 의도적으로 제공하지 않습니다:
# - delete_task(): 작업 삭제 금지
# - complete_task(): 작업 완료 상태 변경 금지
# - uncomplete_task(): 작업 미완료 상태 변경 금지
#
# 이러한 작업은 사용자가 OmniFocus 앱에서 직접 수행해야 합니다.


# 사용 예시
if __name__ == '__main__':
    helper = OmniFocusHelper()
    
    # OmniFocus 실행 확인
    if not helper.is_running():
        print("OmniFocus가 실행되지 않았습니다.")
        exit(1)
    
    # 작업 추가
    print("작업 추가 중...")
    task_name = helper.add_inbox_task(
        name="Python에서 추가한 테스트 작업",
        note="OmniFocusHelper를 사용한 작업 추가",
        due_date=datetime.now() + timedelta(days=7),
        estimated_minutes=60,
        flagged=True,
        tags=["Computer", "개발"]
    )
    print(f"추가됨: {task_name}")
    
    # 통계 조회
    print("\n작업 통계:")
    stats = helper.get_task_stats()
    print(f"- 총 작업: {stats['total']}")
    print(f"- 완료: {stats['completed']}")
    print(f"- 남은 작업: {stats['remaining']}")
    print(f"- Inbox: {stats['inbox']}")
    print(f"- 긴급: {stats['urgent']}")
    
    # 오늘 마감 작업
    print("\n오늘 마감 작업:")
    today_tasks = helper.get_today_tasks()
    for task in today_tasks:
        print(f"- {task}")
    
    print("\n⚠️  참고: 작업 삭제 및 완료 상태 변경은 OmniFocus 앱에서 직접 수행해주세요.")
