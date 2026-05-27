# 📈 Sentistock (센티스탁)

**LLM 기반 뉴스 감성 분석을 활용한 지능형 주식 투자 보조 플랫폼**

본 프로젝트는 초보 투자자들이 과잉된 정보 속에서 객관적인 시장 분위기를 파악할 수 있도록, 뉴스의 감성 수치를 분석하여 주식 투자에 도움을 주는 대시보드 플랫폼입니다.

---

## 🛠 기술 스택 (Tech Stack)

### Backend & Web
- **Java 17** (OpenJDK)
- **Jakarta EE 10** (Servlet/JSP)
- **Apache Tomcat 10.1.x**
- **Maven 3.9.x**

### Database
- **MySQL 8.x**
- **DBCP2** (Connection Pool)

### AI Service (Python)
- **Python 3.10+**
- **FastAPI / Flask** (감성 분석 API용)

---

## ⚙️ 필수 설치 소프트웨어 (Prerequisites)

팀원들은 아래 소프트웨어를 먼저 설치해야 합니다.
1. **JDK 17**: [Adoptium](https://adoptium.net/) 등에서 다운로드
2. **Apache Tomcat 10.1**: [Tomcat 홈페이지](https://tomcat.apache.org/download-10.cgi)에서 10.1 버전 다운로드
3. **MySQL Server**: 8.0 이상의 버전
4. **Maven**: 빌드 도구 (IDE에 내장된 것을 사용해도 됨)

---

## 🚀 프로젝트 시작 가이드

### 1. 저장소 클론
```bash
git clone https://github.com/jomiryo01/document.git
cd document/sentistock
```

### 2. 데이터베이스 설정
1. MySQL에 접속합니다.
2. `schema.sql` 파일을 실행하여 테이블과 기본 데이터를 생성합니다.
   ```sql
   source schema.sql;
   ```
3. `src/main/java/com/sentistock/util/DBConnectionMgr.java` 파일을 열어 본인의 MySQL **ID/Password**로 수정합니다.

### 3. 빌드 및 배포
1. 터미널에서 프로젝트 빌드를 수행합니다.
   ```bash
   mvn clean package
   ```
2. 빌드 성공 시 `target/sentistock.war` 파일이 생성됩니다.
3. 해당 `.war` 파일을 Tomcat의 `webapps` 폴더에 복사하거나, IDE(IntelliJ/Eclipse)에서 Tomcat을 연동하여 실행합니다.

---

## 📁 주요 디렉토리 구조
- `src/main/java/com/sentistock/controller`: 서블릿 (라우팅 로직)
- `src/main/java/com/sentistock/model/dao`: 데이터베이스 접근 객체
- `src/main/webapp`: JSP 및 정적 리소스 (CSS, JS)
- `python_server`: 감성 분석을 위한 파이썬 API 서버 코드
- `schema.sql`: DB 테이블 정의서

---

## ⚠️ 주의사항
- **Tomcat 10** 이상을 사용해야 합니다 (jakarta 패키지 사용).
- 모든 URL 요청은 `?action=명령어` 형식을 사용하도록 안정화되어 있습니다. (예: `/user?action=login`)
