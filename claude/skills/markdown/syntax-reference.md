# Markdown 문법 레퍼런스

Obsidian에서 사용하는 Markdown 문법 상세 가이드입니다.

## 프론트매터 (YAML Front Matter)

모든 문서는 프론트매터로 시작합니다:

```yaml
---
title: 문서 제목
tags:
  - tag1
  - tag2
created: 2024-01-15
updated: 2024-01-20
aliases:
  - 별칭1
  - 별칭2
---
```

**규칙:**
- `title`: 명시적 제목 (선택)
- `tags`: 계층적 태그 가능 (`#project/backend`)
- `created`, `updated`: ISO 날짜 형식
- `aliases`: 다른 이름으로 참조 가능

---

## 헤더 구조

```markdown
# H1 - 문서 메인 제목 (문서당 1개만)

## H2 - 주요 섹션

### H3 - 하위 섹션

#### H4 - 세부 항목
```

**규칙:**
- H1은 문서당 1개만 (보통 파일명과 동일)
- 계층 건너뛰지 않기 (H2 → H4 금지)
- 헤더 앞뒤로 빈 줄 추가

---

## 리스트

**순서 없는 리스트:**
```markdown
- 항목 1
- 항목 2
  - 하위 항목 2.1
  - 하위 항목 2.2
```

**순서 있는 리스트:**
```markdown
1. 첫 번째
2. 두 번째
   1. 하위 항목
```

**체크리스트:**
```markdown
- [ ] 할 일 1
- [x] 완료된 일
```

---

## 링크

**외부 링크:**
```markdown
[링크 텍스트](https://example.com)
```

**Obsidian 위키링크 (내부 링크):**
```markdown
[[파일명]]
[[파일명|표시 텍스트]]
[[폴더/파일명]]
[[파일명#헤더]]
[[파일명#^블록-id]]
```

**규칙:**
- 내부 문서 연결은 **반드시 위키링크** 사용
- 외부 링크는 표준 Markdown 링크
- 파일명에 `.md` 확장자 포함 금지

---

## 코드 블록

**인라인 코드:**
```markdown
`variable_name`, `function()`, `npm install`
```

**코드 블록 (언어 지정 필수):**
````markdown
```python
def hello_world():
    print("Hello, World!")
```
````

**지원 언어:** `python`, `java`, `go`, `javascript`, `typescript`, `bash`, `yaml`, `json`, `markdown`

---

## Mermaid 다이어그램

Obsidian은 Mermaid를 네이티브 지원합니다.

**플로우차트:**
````markdown
```mermaid
flowchart TD
    A[시작] --> B{조건}
    B -->|Yes| C[처리 1]
    B -->|No| D[처리 2]
    C --> E[종료]
    D --> E
```
````

**시퀀스 다이어그램:**
````markdown
```mermaid
sequenceDiagram
    participant A as Alice
    participant B as Bob
    A->>B: Hello Bob!
    B->>A: Hi Alice!
```
````

**클래스 다이어그램:**
````markdown
```mermaid
classDiagram
    class Animal {
        +String name
        +makeSound()
    }
    class Dog {
        +bark()
    }
    Animal <|-- Dog
```
````

**간트 차트:**
````markdown
```mermaid
gantt
    title 프로젝트 일정
    dateFormat YYYY-MM-DD
    section 설계
    요구사항 분석    :a1, 2024-01-01, 7d
    설계            :a2, after a1, 10d
```
````

---

## 표

```markdown
| 헤더1 | 헤더2 | 헤더3 |
|-------|-------|-------|
| 데이터1 | 데이터2 | 데이터3 |

| 왼쪽 정렬 | 중앙 정렬 | 오른쪽 정렬 |
|:---------|:--------:|-----------:|
| 데이터    | 데이터    | 데이터      |
```

---

## 강조 및 기타

```markdown
**굵게**
*기울임*
***굵고 기울임***
~~취소선~~
==하이라이트== (Obsidian 전용)

> 인용문

---
(구분선)

본문[^1]에 각주 추가

[^1]: 각주 내용

![대체 텍스트](이미지경로.png)
![[로컬이미지.png]]
![[이미지.png|300]]  # 너비 지정
```

---

## Obsidian 특화 기능

### 태그

```markdown
#태그
#프로젝트/백엔드
#프로젝트/백엔드/api
```

계층 구조 가능 (`/`로 구분), 공백 없이 사용.

### 블록 참조

```markdown
중요한 단락입니다. ^important-block

다른 곳에서 참조:
![[파일명#^important-block]]
```

### 임베딩 (Embed)

```markdown
![[다른노트]]            # 전체 임베딩
![[다른노트#섹션제목]]   # 특정 헤더 섹션만
![[다른노트#^block-id]] # 블록만
![[document.pdf#page=3]] # PDF 특정 페이지
```

### Callout (알림 상자)

```markdown
> [!note]
> 일반 노트입니다.

> [!tip] 팁 제목
> 유용한 팁입니다.

> [!warning]
> 경고 내용입니다.

> [!danger]
> 위험 내용입니다.

> [!info]- 접혀있는 상태 (기본)
> 내용

> [!info]+ 펼쳐있는 상태 (기본)
> 내용
```

**Callout 타입:** `note`, `tip`, `warning`, `danger`, `info`, `example`, `quote`, `question`, `success`, `failure`, `todo`

---

## 주의사항 및 안티패턴

### ❌ 피해야 할 것들

```markdown
❌ <div class="custom">HTML 태그</div>
❌ {: .class}  (Jekyll 스타일)

❌ # H1
   ### H3  (H2 건너뜀)

❌ ```
   코드 (언어 미지정)
   ```

❌ [[존재하지않는파일]]
❌ [[파일명.md]]  (.md 확장자 포함)
```

### ✅ 좋은 패턴

```markdown
# 문서 제목

## 개요
간단한 소개

## 주요 내용
상세 설명

## 참고 자료
- [[관련 문서]]
```
