# noti01

A new Flutter project.

## 체크할 부분
- flutter path 

## Android sdk 확인
- command line tools
- build-tools = 35

## Android path 확인
- android/build.gradle.kts 
    - java version 잘 잡아 줄 것
    - Desugaring 옵션 잘 세팅해 줄 것 (Java 8+ API를 Android API 21 이하에서도 사용하게 함)
    - isCoreLibraryDesugaringEnabled = true
    - coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
```
android {
...
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = "17"
    }
    ...

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}

```

## 실행하기
1. flutter pub get //필요한 라이브러리를 받는다.
2. flutter build apk --debug //debug 용으로 apk를 생성한다
3. adb install build/app/outputs/flutter-apk/app-debug.apk //스마트폰에 인스톨 한다.

## 스마트폰에서 확인
1. 설정 - 앱알림 - noti01 : '허용'으로 변경