# Markdown Skill (Obsidian Optimized)

Obsidian에 최적화된 Markdown 파일 작성 및 분석을 위한 Claude skill입니다.

## 주요 기능

### 📝 작성
- 기술 문서 (API 문서, README, 가이드)
- 개인 노트 및 지식 베이스
- 프로젝트 문서화
- 학습 노트

### 📖 읽기 및 분석
- 문서 구조 분석
- 정보 추출 (헤더, 코드, 링크, 태그)
- 문서 요약
- 백링크 및 관계 분석

## 특징

✅ **Obsidian 완벽 호환**
- 위키링크 `[[]]`
- 프론트매터 (YAML)
- Callout 블록
- 태그 시스템
- 블록 참조

✅ **Mermaid 다이어그램 지원**
- Flowchart
- Sequence diagram
- Gantt chart
- ER diagram
- Class diagram

✅ **코드 블록 최적화**
- Python, Java, C, C++, Go, JavaScript, Bash 등
- 구문 강조 자동 지정

## 사용 예시

### 학습 노트 작성
```
"Python 데코레이터에 대한 학습 노트를 작성해줘"
```

### API 문서 작성
```
"REST API 설계 가이드를 작성해줘. mermaid 다이어그램도 포함해서"
```

### 프로젝트 문서
```
"프로젝트 진행 상황 문서 만들어줘. 간트 차트 포함"
```

### 파일 분석
```
"이 마크다운 파일을 분석하고 요약해줘"
```

## 평가 (Evals)

5개의 테스트 케이스 포함:
1. 학습 노트 작성
2. API 문서 작성
3. 프로젝트 문서 작성
4. 데이터베이스 스키마 문서
5. 파일 분석

### 평가 실행

```bash
# skill-creator를 사용하여 평가 실행
"markdown skill을 평가해줘"
```

## 폴더 구조

```
markdown-skill/
├── SKILL.md           # Skill 정의
├── README.md          # 이 파일
└── evals/
    ├── evals.json     # 평가 케이스
    └── files/
        └── sample-note.md  # 테스트용 샘플 파일
```

## 개선 사항

이 skill은 다음과 같이 개선할 수 있습니다:

1. **더 많은 평가 케이스 추가**
   - 복잡한 표 작성
   - 여러 언어 코드 블록
   - 복잡한 mermaid 다이어그램

2. **추가 기능**
   - Dataview 쿼리 지원
   - Templater 템플릿 생성
   - 백링크 자동 생성

3. **검증 강화**
   - 마크다운 린터 통합
   - 깨진 링크 자동 감지
   - 프론트매터 유효성 검사

## 라이선스

MIT

## 기여

개선 사항이나 버그 리포트는 언제든 환영합니다!
