# FOLILUNA-WEB

FOLILUNA 웹앱 (Flutter 웹). 논문 PDF 목록과 검색을 Google Drive(drive.file)에서 읽는다.
확장 프로그램은 비공개 저장소 `XCEVOR/FOLILUNA`에서 따로 관리한다.

- 배포: https://xcevor.github.io/FOLILUNA-WEB/ (main 푸시 시 GitHub Actions로 Pages 배포)
- 빌드: `flutter build web --release --base-href /FOLILUNA-WEB/`
- 시작일: 2026-12-05

## 버전 관리
- 앱 버전: `pubspec.yaml`의 `version`, 태그 `app-vX.Y.Z`
- 앱 0.x 단계는 정식 릴리즈가 아님. v1.0.0은 첫 정식 릴리즈에만 사용.
- 사전 데이터(`data/`)는 별도 버전, 태그 `data-vX.Y.Z` (현재 계획 단계, 아직 없음)

## 버전 이력
- 0.1.0 (2026-12-05): 최소 Flutter 웹 골격, Pages 배포 설정.
- 0.2.0 (2026-12-05): Google 로그인(GIS 토큰, drive.file)과 Drive PDF 목록·검색 추가. 확장과 같은 OAuth 클라이언트 사용.
