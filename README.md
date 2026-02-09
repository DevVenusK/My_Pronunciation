# My Pronunciation

영어 발음 연습 및 평가 iOS 앱

## 개요

영어 단어/문장을 보여주고, 사용자가 마이크를 이용해 발음하면 정확도를 평가해주는 앱입니다.

## 기술 스택

- **Swift 5.9+** / **SwiftUI**
- **Tuist** (프로젝트 구성)
- **Speech Framework** (음성 인식)
- **AVFoundation** (TTS)
- iOS 17.0+

## 모듈 구조

```
Targets/
├── MyPronunciation/           # 메인 앱 타겟
├── PronunciationCore/         # 도메인 모델 (Word, PronunciationResult, ScoreState)
├── PronunciationEvaluator/    # 순수 함수 기반 발음 평가 로직
├── WordRepository/            # 단어 데이터 및 순수 쿼리 함수
├── SpeechEngine/              # 음성 인식 & TTS 프로토콜/구현
├── PronunciationUI/           # SwiftUI 뷰 컴포넌트
└── MyPronunciationUITests/    # UI 테스트
```

## 설계 원칙

- **순수 함수**: 평가 로직, 점수 계산, 히스토리 관리 등 핵심 로직이 모두 순수 함수로 구현
- **불변 값 타입**: 모든 도메인 모델이 `struct`로 구현되어 상태 변경 시 새로운 값 반환
- **프로토콜 기반 추상화**: `SpeechRecognizing`, `TextToSpeaking` 프로토콜로 테스트 용이성 확보
- **모듈 분리**: 각 기능이 독립적인 프레임워크로 분리되어 관심사 분리

## 시작하기

```bash
# Tuist 설치
curl -Ls https://install.tuist.io | bash

# 프로젝트 생성
tuist generate

# Xcode에서 열기
open MyPronunciation.xcworkspace
```

## 테스트

```bash
tuist test
```

## 기능

- 4단계 카테고리 (기본/중급/고급/문장)
- 원어민 발음 듣기 (TTS)
- 마이크를 통한 발음 녹음 및 인식
- Levenshtein 거리 기반 발음 유사도 평가
- 실시간 점수 추적
- 연습 기록 관리
