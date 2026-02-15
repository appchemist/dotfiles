---
name: commit
description: "Analyze staged changes and generate a commit message following behavioral/structural change conventions. Use when the user wants to commit code."
disable-model-invocation: true
allowed-tools: Bash, Read
---

# Commit Message Generator

staged 변경사항을 분석하여 프로젝트의 커밋 컨벤션에 맞는 커밋 메시지를 생성합니다.

## 워크플로우

1. **변경사항 파악**
   - `git diff --staged`로 staged 변경사항 확인
   - staged가 없으면 사용자에게 알리고 `git diff`(unstaged)를 보여줄지 묻기

2. **변경 유형 분류**
   - **behavioral change**: 새로운 로직, 기능 추가, 버그 수정, 테스트 추가
   - **structural change**: 이름 변경, 메서드/클래스 추출, 코드 이동, 포맷 정리

3. **혼합 변경 감지**
   - behavioral + structural이 함께 있으면 커밋 분리를 권장
   - 어떻게 분리할지 구체적으로 안내

4. **커밋 메시지 생성**
   ```
   behavioral change: <무엇을, 왜>
   structural change: <무엇을>
   ```

5. **사용자 확인 후 커밋**
   - 메시지를 먼저 보여주고 확인받은 후 `git commit` 실행

## 커밋 규칙

- 모든 테스트가 통과한 상태여야 함
- 모든 linter 경고가 해결된 상태여야 함
- behavioral과 structural 변경은 별도 커밋으로 분리
- 작고 자주 커밋하는 것을 선호
