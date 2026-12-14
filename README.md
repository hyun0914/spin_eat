# SpinEat

> 주변 음식점을 랜덤으로 추천해주는 지도 기반 Flutter 앱

---

## 소개

"오늘 뭐 먹지?"를 해결해주는 앱입니다.  
현재 위치를 기반으로 주변 음식점 · 카페 · 편의점 중 하나를 랜덤으로 골라 지도에 핀을 꽂아줍니다.

## 주요 기능

- **현재 위치 자동 감지** — 앱 실행 시 GPS로 내 위치를 파악
- **현재 위치 새로고침** — 버튼 탭 한 번으로 위치 재탐색
- **위치 오류 안내** — 위치 서비스 꺼짐·권한 거부 등 원인별 안내 화면과 설정 바로가기 제공, 설정에서 돌아오면 자동 재시도
- **탐색 반경 조절** — 300m / 500m / 1km / 2km 중 선택, 지도에 원으로 시각화
- **카테고리 선택** — 음식점 / 카페 / 편의점 / 대형마트 중 선택
- **날씨 기반 카테고리 자동추천** — 현재 시간대와 실시간 날씨(기온·강수)를 조합해 카테고리를 자동으로 골라줌 (직접 선택하면 꺼지고, 카테고리 옆 자동추천 토글로 다시 켤 수 있음)
- **날씨 배지** — 지도 좌상단에 현재 기온·하늘상태 표시, 탭하면 상세 라벨 확인 가능
- **날씨 맞춤 메뉴 추천** — 비/더위/추위일 때 어울리는 메뉴(칼국수, 냉면, 국밥 등)를 키워드로 검색해 랜덤 추천 (주변에 해당 메뉴가 없으면 같은 카테고리 전체에서 뽑고 슬롯에 안내)
- **슬롯 애니메이션** — 뽑기 중 카테고리가 슬롯처럼 돌아가는 애니메이션
- **랜덤 추천** — 주변 가게 중 하나를 무작위로 선택
- **지도 핀** — 선택된 가게를 카카오맵 위에 마커로 표시
- **가게 상세 정보** — 이름, 주소, 전화번호, 거리 확인
- **카카오맵 연동** — 앱에서 바로 카카오맵으로 이동
- **뽑기 히스토리** — 누적 마커와 이동 경로를 지도 위에 선으로 연결해서 표시
- **히스토리 초기화** — 누적된 뽑기 기록을 한 번에 삭제

## 카테고리 추천 로직

시간대와 날씨(강수·기온)를 조합해 카테고리와 메뉴 키워드를 정합니다.

**시간대 기본 카테고리**

| 시간 | 카테고리 |
|---|---|
| 6~10시 (아침) | 카페 |
| 11~14시 (점심) | 음식점 |
| 15~16시 (오후) | 카페 |
| 17~21시 (저녁) | 음식점 |
| 22~새벽5시 (야간) | 편의점 |

**날씨 보정**

| 상황 | 카테고리 | 메뉴 키워드 |
|---|---|---|
| 비/눈 | 음식점 | 칼국수·파전·수제비·부대찌개·전골 |
| 추움(5도 이하) + 밥시간 | 음식점 | 국밥·찌개·어묵탕·닭한마리 |
| 추움 + 카페시간 | 카페 | 따뜻한아메리카노·초코라떼·유자차 |
| 추움 + 야간 | 편의점 | 어묵·호빵·즉석국물라면 |
| 더움(30도 이상) + 밥시간 | 음식점 | 냉면·콩국수·막국수·삼계탕·초계국수 |
| 더움 + 카페시간 | 카페 | 아이스아메리카노·빙수·스무디 |
| 더움 + 야간 | 편의점 | 아이스크림·냉커피·슬러시 |
| 그 외 (맑음·흐림 등) | 시간대 기본값 그대로 (야간 22~5시는 편의점 유지) | 없음 |

카테고리 칩을 직접 선택하면 자동추천은 꺼지고, 카테고리 제목 옆 **자동추천** 토글로 다시 켤 수 있습니다. 다시 켜면 현재 시간과 날씨로 바로 추천합니다.

## 스크린샷

<p align="center">
  <img src="screenshots/01_home.png" width="200" alt="홈 화면"/>
  &nbsp;&nbsp;
  <img src="screenshots/01_home_radius.png" width="200" alt="반경 원 표시"/>
</p>
<p align="center">
  <sub>홈 화면&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; 반경 원 표시</sub>
</p>
<br/>
<p align="center">
  <img src="screenshots/02_slot_animation.png" width="200" alt="슬롯 애니메이션"/>
  &nbsp;&nbsp;
  <img src="screenshots/02_result.png" width="200" alt="추천 결과"/>
  &nbsp;&nbsp;
  <img src="screenshots/03_history.png" width="200" alt="히스토리 경로"/>
</p>
<p align="center">
  <sub>슬롯 애니메이션&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; 추천 결과&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; 히스토리 경로</sub>
</p>

## 기술 스택

| 분류 | 사용 기술 |
|---|---|
| Framework | Flutter 3.x |
| 상태관리 | flutter_bloc |
| 지도 | kakao_map_plugin |
| 위치 | geolocator |
| API 통신 | dio |
| URL 실행 | url_launcher |

## 아키텍처

```
lib/
├── core/
│   ├── config/          # API 키 등 앱 설정
│   ├── constants/       # 카카오 카테고리 코드, 앱 색상
│   ├── services/        # 시간대·날씨 기반 카테고리 추천 로직
│   └── utils/           # 시간대 추천, 기상청 격자 좌표 변환
├── data/
│   ├── models/          # 장소·날씨 데이터 모델
│   └── repositories/    # 위치·장소·날씨 데이터 레이어
└── presentation/
    ├── blocs/           # BLoC 상태관리 (location, place, weather, spin)
    └── screens/
        └── home/
            ├── home_screen.dart  # 지도·리스너·슬롯 애니메이션 조립
            └── widgets/          # 날씨 배지, 반경/카테고리 선택, 뽑기 버튼, 슬롯 오버레이, 상세 시트 등
```

## 시작하기

### 1. 의존성 설치

```bash
flutter pub get
```

### 2. API 키 설정

[카카오 개발자 콘솔](https://developers.kakao.com)에서 앱을 등록하고, [공공데이터포털](https://www.data.go.kr)에서 기상청_단기예보 조회서비스를 신청해 키를 발급받습니다.

`env.example.json`을 복사해 `env.json`을 만들고 발급받은 키를 채워 넣습니다 (`env.json`은 git에 커밋되지 않습니다).

```bash
cp env.example.json env.json
```

**iOS에서 지도를 쓰려면** 카카오 개발자센터 > 내 애플리케이션 > 앱 설정 > 플랫폼 > **Web** 의 사이트 도메인에 `http://localhost`를 추가해야 합니다. (iOS 웹뷰는 이 주소를 출처로 카카오 지도를 불러옵니다. 등록하지 않으면 지도가 빈 화면으로 나옵니다.)

### 3. 실행

```bash
flutter run --dart-define-from-file=env.json
```

## 권한 설정

위치 권한이 필요합니다.

**Android** — `AndroidManifest.xml`
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

**iOS** — `Info.plist`
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>주변 가게를 추천하기 위해 위치 정보를 사용합니다.</string>

<!-- 카카오 지도 웹뷰의 http 리소스 허용 (웹 콘텐츠에 한정) -->
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoadsInWebContent</key>
    <true/>
</dict>
```

## 출처 표기

본 서비스는 기상청_단기예보 조회서비스(공공데이터포털)의 오픈API와 Kakao 지도를 활용하고 있습니다.
