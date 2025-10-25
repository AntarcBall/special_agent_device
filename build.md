안녕하세요\! Windows에서 앱 실행을 성공하셨다니 구현에 대한 확신을 가지셨겠군요. 이제 실제 Android 기기에서 구동되는 APK 파일을 만들어 배포하고 테스트할 차례입니다.

Windows에서 에뮬레이터나 데스크톱 앱으로 Flutter 코드를 실행하는 것과 실제 APK로 빌드하는 것은 몇 가지 중요한 차이점이 있습니다.

MVP 프로젝트를 APK로 빌드하고 배포하는 단계와 주의사항을 상세히 안내해 드립니다.

-----

## 🛠️ MVP 프로젝트 APK 빌드 및 주의사항

APK(Android Package Kit) 빌드는 **릴리스(Release) 모드**로 진행되어야 앱 스토어에 배포하거나 실제 사용자에게 테스트용으로 제공할 수 있습니다.

### 1\. 빌드 전 필수 점검 사항 (Permission 및 Config)

Windows에서 빌드를 시작하기 전에, Flutter 앱이 Android 환경에서 제대로 작동하도록 다음 파일을 수정해야 합니다.

| 파일 경로 | 수정 내용 | 이유 |
| :--- | :--- | :--- |
| `android/app/src/main/AndroidManifest.xml` | **마이크 및 진동 권한 추가** | `speech_to_text`와 `vibration` 패키지를 사용하려면 이 권한이 반드시 필요합니다. |
| `android/app/build.gradle` (앱 레벨) | **최소 SDK 버전 설정** | 사용하는 패키지(특히 `speech_to_text`)가 요구하는 **최소 Android 버전**을 확인하여 설정해야 합니다. 보통 `minSdkVersion 21` 이상을 권장합니다. |

**`AndroidManifest.xml` 필수 수정:**

```xml
<!-- android/app/src/main/AndroidManifest.xml -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.example.quiz_answerer">

    <!-- 💡 MVP 필수 권한: 마이크 (STT) -->
    <uses-permission android:name="android.permission.RECORD_AUDIO"/>
    <uses-permission android:name="android.permission.INTERNET"/>
    
    <!-- 💡 MVP 필수 권한: 진동 (Haptic Feedback) -->
    <uses-permission android:name="android.permission.VIBRATE"/>
    
    <!-- 오디오 녹음 시 기기 기능 필요 선언 -->
    <uses-feature android:name="android.hardware.microphone" android:required="false"/> 

    <application
        ...
        android:usesCleartextTraffic="true"
        ...> 
    ...
    </application>
</manifest>
```

**`build.gradle` 필수 수정:**

```groovy
// android/app/build.gradle
android {
    defaultConfig {
        // minSdkVersion을 21 이상으로 설정하는 것을 권장합니다.
        minSdkVersion 21 
        targetSdkVersion flutter.targetSdkVersion
        // ...
    }
    // ...
}
```

### 2\. APK 빌드 명령 실행

VSC 터미널을 열고(현재 Flutter 프로젝트 디렉터리에서), 다음 명령어를 사용하여 빌드를 시작합니다.

```bash
flutter clean  # 이전에 남아있는 빌드 파일 정리
flutter pub get # 필요한 패키지 재확인 및 다운로드
flutter build apk --release
```

  * 이 명령은 프로젝트를 최적화된 \*\*릴리스 모드(Release Mode)\*\*로 컴파일합니다.
  * 빌드에 성공하면, APK 파일은 보통 다음 경로에 생성됩니다.
    `build/app/outputs/flutter-apk/app-release.apk`

### 3\. 디바이스에 APK 설치 및 테스트

1.  **APK 전송:** 생성된 `app-release.apk` 파일을 USB 케이블, 이메일, 혹은 클라우드 서비스를 통해 Android 기기로 전송합니다.
2.  **설치:** 기기에서 해당 APK 파일을 탭하여 설치를 시작합니다. (이때 "알 수 없는 출처의 앱 설치 허용" 설정이 필요할 수 있습니다.)

-----

## ⚠️ APK 빌드 및 실행 시 주요 주의점 (Debugging Critical)

Windows에서 작동하던 코드가 APK에서 실패하는 가장 흔한 원인은 다음과 같습니다.

### 1\. 런타임 권한 요청 (Runtime Permissions) 누락

`AndroidManifest.xml`에 권한을 추가했더라도, Android 6.0(API 23) 이상에서는 **마이크(`RECORD_AUDIO`)와 같은 민감한 권한**은 앱이 실행 중일 때 **사용자에게 동적으로 요청**해야 합니다.

  * **실전적 해결책:** 앱의 시작 부분(예: `initState()` 또는 버튼 클릭 시)에서 `permission_handler`와 같은 Flutter 패키지를 사용하여 마이크 권한을 명시적으로 요청하는 코드를 추가해야 합니다.
      * **증상:** APK 설치 후, 앱이 마이크 접근 요청을 하지 않고, STT가 전혀 작동하지 않습니다.

### 2\. HTTPS 통신 문제 (FastAPI 연결 시)

MVP에서는 휴대폰과 FastAPI 서버 간의 통신이 필요합니다.

  * **배포 환경 가정:** Flutter 앱이 실제 기기에서 실행될 때, 로컬 네트워크가 아닌 외부 인터넷을 통해 FastAPI 서버에 연결됩니다.
  * **실전적 해결책:** FastAPI 서버를 실행할 때 `http://127.0.0.1:8000`이 아닌, **외부에서 접근 가능한 IP 주소**나 **도메인**을 사용해야 합니다.
  * **SSL/TLS (HTTPS):** 보안상의 이유로 Android는 기본적으로 **HTTPS 통신**을 강제합니다.
      * **MVP 급행 해결책:** `AndroidManifest.xml`의 `<application>` 태그에 `android:usesCleartextTraffic="true"` 속성을 추가하여(위 1번 섹션에 이미 포함됨) **HTTP 통신을 허용**해야만 테스트가 가능합니다. **(이것은 테스트용이며, 실제 배포 시에는 반드시 HTTPS를 사용해야 합니다.)**

### 3\. LLM API Key 보안 문제

  * **절대 금지:** LLM API Key를 Flutter 코드 안에 하드코딩하면 안 됩니다.
  * **현재 MVP 설계:** API Key는 **FastAPI 서버**에만 존재하고, Flutter 앱은 오직 **자체 서버**하고만 통신하도록 설계했으므로, 이 설계가 보안적으로 올바르게 유지되었는지 다시 한번 확인해야 합니다.