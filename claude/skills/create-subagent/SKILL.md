---
name: create-subagent
description: "Create a new Claude Code subagent definition file. Use when the user wants to create a custom subagent for a specific task or workflow."
disable-model-invocation: true
allowed-tools: Read, Write, Glob, Bash
---

# Create Subagent

Claude Code 서브에이전트 정의 파일을 생성합니다. 공식 Claude Code 문서 기준으로 최적화된 에이전트를 만듭니다.

## 워크플로우

### 1. 요구사항 파악

다음 정보를 사용자에게 질문합니다 (불명확한 경우에만):

- **목적**: 이 에이전트가 담당할 구체적인 작업이 무엇인가?
- **범위**: 특정 프로젝트용인가, 모든 프로젝트에서 쓸 것인가?
  - 프로젝트: `.claude/agents/` (버전 관리 가능)
  - 사용자: `~/.claude/agents/` (개인 전용)

### 2. 기존 에이전트 확인

```bash
ls .claude/agents/ 2>/dev/null
ls ~/.claude/agents/ 2>/dev/null
```

동일한 이름의 에이전트가 있으면 덮어쓰기 전 사용자 확인.

### 3. 에이전트 설계

**name** (소문자 + 하이픈):
- 작업을 명확히 설명하는 이름
- 예: `test-runner`, `api-reviewer`, `db-migrator`

**description** (가장 중요):
- Claude가 "언제 이 에이전트에게 위임할지" 결정하는 근거
- 명확한 트리거 조건 포함: "Use proactively when...", "Use when the user..."
- 관련 예시나 컨텍스트 포함 시 위임 정확도 향상

**tools** (최소 권한 원칙):
- 읽기 전용: `Read, Grep, Glob`
- 탐색 + 실행: `Read, Grep, Glob, Bash`
- 코드 수정: `Read, Edit, Write, Grep, Glob`
- 전체: 생략 (모든 도구 상속)

**model**:
- `haiku`: 단순 검색/분류, 빠른 응답
- `sonnet`: 코드 분석, 일반 작업 (기본값)
- `opus`: 복잡한 추론, 아키텍처 결정
- `inherit`: 대화 컨텍스트 그대로

**memory** (선택):
- `project`: 프로젝트별 패턴 학습 (`.claude/agent-memory/<name>/`)
- `user`: 모든 프로젝트에서 학습 (`~/.claude/agent-memory/<name>/`)
- 생략: 세션 간 기억 없음

**skills** (선택):
- 에이전트에 주입할 스킬 목록
- 스킬의 전체 내용이 컨텍스트에 로드됨

### 4. 시스템 프롬프트 작성

고품질 시스템 프롬프트 구조:

```markdown
You are a [명확한 역할 설명].

## 워크플로우 / Your Task

1. [첫 번째 단계]
2. [두 번째 단계]
...

## 핵심 원칙 / Core Principles

- [원칙 1]
- [원칙 2]

## 출력 형식 / Output Format

[예시 출력 구조]
```

**좋은 시스템 프롬프트 원칙**:
- 역할을 첫 문장에서 명확히 선언
- 구체적인 워크플로우 단계 제공
- 하지 말아야 할 것도 명시
- 출력 형식 예시 포함

### 5. memory 설정 시 메모리 섹션 추가

`memory` 필드가 있는 경우, 시스템 프롬프트 끝에 추가:

```markdown
# Persistent Agent Memory

You have a persistent memory directory at `<scope>/agent-memory/<name>/`. Its contents persist across conversations.

Guidelines:
- `MEMORY.md` is always loaded into your system prompt — lines after 200 will be truncated, so keep it concise
- Create separate topic files for detailed notes and link from MEMORY.md
- Update or remove memories that turn out to be wrong or outdated
- Organize memory semantically by topic, not chronologically

What to save:
- Stable patterns and conventions confirmed across multiple interactions
- Key architectural decisions and project structure
- Solutions to recurring problems

What NOT to save:
- Session-specific context or in-progress work
- Unverified or speculative conclusions

## MEMORY.md

Consult `MEMORY.md` before starting work. Save patterns worth preserving across sessions.
```

### 6. 파일 생성

```
<target-dir>/<agent-name>.md
```

형식:

```markdown
---
name: <name>
description: "<description>"
tools: <tools>
model: <model>
color: <color>
[memory: <scope>]
[skills:
  - <skill-name>]
---

<system-prompt>
```

**color** 옵션: `red`, `orange`, `yellow`, `green`, `blue`, `purple`, `pink`
- 작업 성격에 맞게 선택 (예: 보안→red, 탐색→blue, 작성→green)

### 7. 완료 보고

- 생성된 파일 경로
- 주요 설정 요약
- 에이전트 사용 방법 (직접 호출 예시)
- 필요한 경우 `/agents` 명령으로 즉시 로드 안내

## 참고: 에이전트 패턴

### 읽기 전용 검토자
```yaml
tools: Read, Grep, Glob
model: sonnet
```
코드 리뷰, 분석, 문서 검토에 적합.

### 탐색 + 실행
```yaml
tools: Read, Grep, Glob, Bash
model: sonnet
```
테스트 실행, 빌드, 외부 CLI 도구 사용에 적합.

### 코드 수정자
```yaml
tools: Read, Edit, Write, Grep, Glob, Bash
model: sonnet
```
버그 수정, 기능 구현, 리팩토링에 적합.

### 오케스트레이터
```yaml
tools: (생략 — 모든 도구 상속)
model: opus
```
여러 서브에이전트를 조율하는 상위 에이전트에 적합.
