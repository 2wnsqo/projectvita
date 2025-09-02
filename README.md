# Project Vita: 영양제 관리 및 분석 애플리케이션

Project Vita는 사용자가 섭취하는 영양제를 손쉽게 관리하고, 개인의 건강 상태에 맞춰 영양소 섭취량을 분석해주는 Flutter 기반의 모바일 애플리케이션입니다.

## 🌟 주요 기능

1.  **영양제 성분 자동 인식 (OCR)**
    *   스마트폰 카메라로 영양제 성분표를 촬영하면, Google Cloud Vision API를 통해 텍스트를 자동으로 인식하고 각 영양소의 함량을 추출합니다.

2.  **개인 맞춤 영양 분석**
    *   사용자의 나이와 성별에 따른 권장/상한 섭취량과 현재 섭취량을 비교하여, 영양소의 "부족", "적정", "과다" 상태를 시각적으로 보여줍니다.
    *   분석 결과를 바탕으로 각 영양소 상태에 대한 설명을 제공합니다.

3.  **영양제 관리**
    *   자신이 섭취하는 영양제 목록을 등록하고, 수정 및 삭제할 수 있습니다.

4.  **커뮤니티 및 리뷰**
    *   **자유게시판:** 사용자들이 자유롭게 정보를 공유할 수 있는 게시판입니다.
    *   **리뷰게시판:** 섭취하는 영양제에 대한 후기를 이미지와 함께 작성하고 공유할 수 있습니다.

5.  **사용자 인증**
    *   회원가입, 로그인, 계정 정보 수정 및 탈퇴 기능을 제공합니다.

## 🛠️ 기술 스택

*   **Frontend:**
    *   Flutter
    *   Dependencies: `http`, `image_picker`, `shared_preferences`, `excel`, `get` 등

*   **Backend:**
    *   Python, Flask
    *   Dependencies: `Flask-SQLAlchemy`, `Flask-JWT-Extended`, `google-cloud-vision`, `pandas` 등

*   **Database:**
    *   MySQL

*   **Cloud Services:**
    *   Google Cloud Vision API

## 🚀 시작하기

### Prerequisites

*   Flutter SDK
*   Python & pip
*   MySQL Server
*   Google Cloud Platform 계정 및 Vision API 설정

### Backend 설정

1.  **Python 가상 환경 생성 및 활성화:**
    ```bash
    python -m venv myenv
    source myenv/bin/activate  # macOS/Linux
    myenv\Scripts\activate  # Windows
    ```

2.  **필요한 라이브러리 설치:**
    ```bash
    pip install Flask Flask-SQLAlchemy Flask-Migrate python-dotenv PyMySQL werkzeug google-cloud-vision pandas flask-jwt-extended flask-cors Pillow
    ```

3.  **환경 변수 설정:**
    *   `.env` 파일을 생성하고 아래와 같이 데이터베이스 및 API 키 정보를 입력합니다.
    ```
    SQLALCHEMY_DATABASE_URI="mysql+pymysql://<user>:<password>@<host>/<database>"
    GOOGLE_APPLICATION_CREDENTIALS="<path/to/your/gcp-credentials.json>"
    JWT_SECRET_KEY="<your-secret-key>"
    ```

4.  **데이터베이스 마이그레이션:**
    ```bash
    flask db init
    flask db migrate
    flask db upgrade
    ```

5.  **Flask 서버 실행:**
    *   `lib/python/app.py` 파일이 있는 디렉토리에서 아래 명령어를 실행합니다.
    ```bash
    python app.py
    ```

### Frontend 설정

1.  **Flutter 종속성 설치:**
    ```bash
    flutter pub get
    ```

2.  **애플리케이션 실행:**
    *   연결된 디바이스나 에뮬레이터에서 앱을 실행합니다.
    ```bash
    flutter run
    ```

## 📁 프로젝트 구조

```
/
├── android/          # Android 네이티브 코드
├── ios/              # iOS 네이티브 코드
├── lib/
│   ├── main.dart     # 앱 시작점
│   ├── python/       # Flask 백엔드 서버
│   │   └── app.py
│   ├── screens/      # 주요 화면 (로그인, 회원가입 등)
│   ├── tab/          # 메인 탭 화면 (홈, 커뮤니티, 내 정보 등)
│   └── vita/         # 영양소 분석 결과 텍스트 파일
├── data/
│   └── vita.xlsx     # 연령/성별 영양소 섭취 기준 데이터
└── pubspec.yaml      # Flutter 종속성 및 프로젝트 설정
```