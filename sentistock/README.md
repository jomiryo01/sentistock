# Sentistock WSL 환경 설정 가이드

## 기본 개발 환경

* OS: Windows + WSL Ubuntu 22.04
* IDE: VS Code + WSL 확장
* Java: JDK 17
* WAS: Apache Tomcat 10.1.55
* DB: MySQL
* Python: Miniconda 가상환경
* 기본 브랜치: `BYE`

> JDK 17과 Tomcat 10.1.55는 WSL 홈 디렉터리(`~`)에 설치하는 것을 권장합니다.

---

## 1. Git Clone 및 브랜치 설정

```bash
cd ~
git clone https://github.com/jomiryo01/sentistock.git
cd ~/sentistock/sentistock
```

브랜치 확인:

```bash
git branch -a
```

`BYE` 브랜치로 변경:

```bash
git checkout -b BYE origin/BYE
```

이미 로컬에 `BYE` 브랜치가 있으면:

```bash
git checkout BYE
```

최신 코드 받기:

```bash
git pull origin BYE
```

---

## 2. JDK 17 설치

```bash
sudo apt update
sudo apt install openjdk-17-jdk -y
```

설치 확인:

```bash
java -version
javac -version
```

정상적으로 설치되면 Java 17 버전이 출력됩니다.

---

## 3. Apache Tomcat 10.1.55 설치

홈 디렉터리로 이동:

```bash
cd ~
```

Tomcat 다운로드:

```bash
wget https://archive.apache.org/dist/tomcat/tomcat-10/v10.1.55/bin/apache-tomcat-10.1.55.tar.gz
```

압축 해제:

```bash
tar -xzf apache-tomcat-10.1.55.tar.gz
```

실행 권한 부여:

```bash
chmod +x ~/apache-tomcat-10.1.55/bin/*.sh
```

Tomcat 실행:

```bash
~/apache-tomcat-10.1.55/bin/startup.sh
```

Tomcat 접속 확인:

```text
http://localhost:8080
```

Tomcat 종료:

```bash
~/apache-tomcat-10.1.55/bin/shutdown.sh
```

---

## 4. Miniconda 설치

홈 디렉터리로 이동:

```bash
cd ~
```

Miniconda 다운로드:

```bash
wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh
```

설치:

```bash
bash Miniconda3-latest-Linux-x86_64.sh
```

설치 중 입력:

```text
Enter
yes
Enter
yes
```

설정 적용:

```bash
source ~/.bashrc
```

설치 확인:

```bash
conda --version
```

---

## 5. Python 가상환경 설정

가상환경 생성:

```bash
conda create -n sentistock python=3.11
```

가상환경 활성화:

```bash
conda activate sentistock
```

Python 서버 폴더로 이동:

```bash
cd ~/sentistock/sentistock/python_server
```

라이브러리 설치:

```bash
pip install -r requirements.txt
```

`proxies` 관련 오류 방지:

```bash
pip uninstall httpx -y
pip install httpx==0.27.2
pip install --upgrade openai
```

`.env` 파일 생성:

```bash
nano .env
```

내용 입력:

```env
OPENAI_API_KEY=네_OpenAI_API_KEY
```

저장:

```text
Ctrl + O
Enter
Ctrl + X
```

Python 서버 실행:

```bash
python main.py
```

접속 확인:

```text
http://localhost:8001/
```

또는:

```bash
curl http://localhost:8001/
```

---

## 6. MySQL 설치

새 터미널을 열고 실행합니다.

```bash
sudo apt update
sudo apt install mysql-server mysql-client -y
```

MySQL 실행:

```bash
sudo service mysql start
```

상태 확인:

```bash
sudo service mysql status
```

---

## 7. MySQL DB 생성 및 root 비밀번호 설정

처음 접속:

```bash
sudo mysql
```

MySQL 안에서 실행:

```sql
CREATE DATABASE IF NOT EXISTS sentistock
DEFAULT CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;
```

root 비밀번호 설정:

```sql
ALTER USER 'root'@'localhost'
IDENTIFIED WITH mysql_native_password BY 'root';
```

권한 적용:

```sql
FLUSH PRIVILEGES;
EXIT;
```

이후부터는 아래 명령어로 접속합니다.

```bash
mysql -u root -p
```

비밀번호:

```text
root
```

---

## 8. MySQL 포트 확인

Java 서버의 DB 연결 포트와 실제 MySQL 포트가 다르면 DB 접속 오류가 발생합니다.

현재 MySQL 포트 확인:

```bash
sudo ss -ltnp | grep 330
```

예시:

```text
LISTEN 0 151 127.0.0.1:3306
```

또는:

```text
LISTEN 0 151 127.0.0.1:3307
```

MySQL이 `3306`이 아니라 `3307`에서 실행 중이면 `DBConnectionMgr.java`의 JDBC URL 포트도 `3307`로 변경해야 합니다.

Java와 같은 방식으로 접속 테스트:

```bash
mysql -h 127.0.0.1 -P 3306 -u root -proot
```

3307을 쓰는 경우:

```bash
mysql -h 127.0.0.1 -P 3307 -u root -proot
```

---

## 9. schema.sql 적용

프로젝트 루트로 이동:

```bash
cd ~/sentistock/sentistock
```

schema.sql 적용:

```bash
mysql -u root -p sentistock < schema.sql
```

테이블 확인:

```bash
mysql -u root -p sentistock -e "SHOW TABLES;"
```

users 컬럼 확인:

```bash
mysql -u root -p sentistock -e "DESC users;"
```

---

## 10. DBConnectionMgr.java 수정

파일 위치:

```text
~/sentistock/sentistock/src/main/java/com/sentistock/util/DBConnectionMgr.java
```

DB URL 예시:

```java
dataSource.setUrl(
    "jdbc:mysql://localhost:3306/sentistock" +
    "?useSSL=false" +
    "&serverTimezone=Asia/Seoul" +
    "&characterEncoding=UTF-8" +
    "&allowPublicKeyRetrieval=true"
);
```

MySQL이 `3307`에서 실행 중이면 아래처럼 변경합니다.

```java
dataSource.setUrl(
    "jdbc:mysql://localhost:3307/sentistock" +
    "?useSSL=false" +
    "&serverTimezone=Asia/Seoul" +
    "&characterEncoding=UTF-8" +
    "&allowPublicKeyRetrieval=true"
);
```

DB 아이디와 비밀번호:

```java
dataSource.setUsername("root");
dataSource.setPassword("root");
```

DB 매칭이 안 될 경우 아래 항목을 확인합니다.

* MySQL 실제 실행 포트: `3306` 또는 `3307`
* `DBConnectionMgr.java`의 JDBC URL 포트
* `setUsername("root")`
* `setPassword("root")`
* `sentistock` 데이터베이스 존재 여부
* `schema.sql` 적용 여부

---

## 11. 이메일 환경변수 설정

Tomcat이 이메일 설정을 읽을 수 있도록 `setenv.sh` 파일을 생성합니다.

```bash
nano ~/apache-tomcat-10.1.55/bin/setenv.sh
```

내용 입력:

```bash
export EMAIL_SMTP_HOST=smtp.gmail.com
export EMAIL_SMTP_PORT=587
export EMAIL_SMTP_USER=your_email@example.com
export EMAIL_SMTP_PASS=your_gmail_app_password
export EMAIL_FROM=your_email@example.com
```

> Gmail을 사용하는 경우 일반 비밀번호가 아니라 앱 비밀번호를 사용해야 합니다.
> 실제 비밀번호나 앱 비밀번호는 GitHub에 올리지 마세요.

권한 부여:

```bash
chmod +x ~/apache-tomcat-10.1.55/bin/setenv.sh
```

---

## 12. Java 빌드

프로젝트 루트로 이동:

```bash
cd ~/sentistock/sentistock
```

Maven 빌드:

```bash
mvn clean package -DskipTests
```

빌드 성공 후 확인:

```bash
ls target
```

아래 파일이 있어야 합니다.

```text
sentistock.war
```

---

## 13. Tomcat 배포

기존 배포 삭제:

```bash
rm -rf ~/apache-tomcat-10.1.55/webapps/sentistock
rm -f ~/apache-tomcat-10.1.55/webapps/sentistock.war
```

새 WAR 복사:

```bash
cp target/sentistock.war ~/apache-tomcat-10.1.55/webapps/
```

Tomcat 재시작:

```bash
~/apache-tomcat-10.1.55/bin/shutdown.sh
~/apache-tomcat-10.1.55/bin/startup.sh
```

접속:

```text
http://localhost:8080/sentistock/
```

---

## 14. Tomcat에 최신 WAR가 반영됐는지 확인

빌드 후에도 예전 코드가 실행되면 기존 배포 폴더나 Tomcat 캐시가 남아 있을 수 있습니다.

Tomcat 종료:

```bash
~/apache-tomcat-10.1.55/bin/shutdown.sh
```

기존 배포 및 캐시 삭제:

```bash
rm -rf ~/apache-tomcat-10.1.55/webapps/sentistock
rm -f ~/apache-tomcat-10.1.55/webapps/sentistock.war
rm -rf ~/apache-tomcat-10.1.55/work/Catalina
```

새 WAR 복사:

```bash
cp ~/sentistock/sentistock/target/sentistock.war ~/apache-tomcat-10.1.55/webapps/
```

Tomcat 재시작:

```bash
~/apache-tomcat-10.1.55/bin/startup.sh
```

실행 중인 Tomcat 확인:

```bash
ps aux | grep tomcat
```

8080 포트 확인:

```bash
ss -ltnp | grep java
```

---

## 15. 오류 확인 명령어

Tomcat 오류 로그:

```bash
tail -n 120 ~/apache-tomcat-10.1.55/logs/catalina.out
```

Tomcat 로그 실시간 확인:

```bash
tail -f ~/apache-tomcat-10.1.55/logs/catalina.out
```

MySQL 접속 확인:

```bash
mysql -u root -p sentistock -e "SELECT id, email, username, name, created_at FROM users;"
```

Python 서버 확인:

```bash
curl http://localhost:8001/
```

MySQL 포트 확인:

```bash
sudo ss -ltnp | grep 330
```

Java 서버 포트 확인:

```bash
ss -ltnp | grep java
```

현재 브랜치 확인:

```bash
git rev-parse --abbrev-ref HEAD
```

빌드된 클래스에 DB 비밀번호가 반영됐는지 확인:

```bash
strings target/classes/com/sentistock/util/DBConnectionMgr.class | grep root
```

Tomcat에 배포된 클래스 확인:

```bash
strings ~/apache-tomcat-10.1.55/webapps/sentistock/WEB-INF/classes/com/sentistock/util/DBConnectionMgr.class | grep root
```

---

## 16. 자주 발생하는 문제

### 1. `Access denied for user 'root'@'localhost'`

원인:

* MySQL 비밀번호가 `root`가 아님
* Java의 DB 포트와 실제 MySQL 포트가 다름
* `DBConnectionMgr.java`가 수정되지 않음
* 수정 후 WAR 재배포를 하지 않음

확인:

```bash
mysql -h 127.0.0.1 -P 3306 -u root -proot
```

또는:

```bash
mysql -h 127.0.0.1 -P 3307 -u root -proot
```

---

### 2. `Cannot create PoolableConnectionFactory`

원인:

* DB 접속 실패
* MySQL 미실행
* 포트 불일치
* 계정/비밀번호 불일치
* DB 이름 불일치

확인:

```bash
sudo service mysql status
sudo ss -ltnp | grep 330
```

---

### 3. 회원가입 후 `Unknown column 'username'`

원인:

* `schema.sql`이 최신 코드와 맞지 않음
* `users` 테이블에 `username` 컬럼이 없음

확인:

```bash
mysql -u root -p sentistock -e "DESC users;"
```

필요 시 schema.sql을 다시 적용하거나 users 테이블 구조를 최신 코드에 맞게 수정합니다.

---

### 4. 수정했는데 계속 예전 코드가 실행됨

원인:

* `mvn clean package` 후 WAR를 Tomcat에 복사하지 않음
* 기존 `webapps/sentistock` 폴더가 남아 있음
* Tomcat 캐시가 남아 있음
* 다른 Tomcat을 실행 중

해결:

```bash
~/apache-tomcat-10.1.55/bin/shutdown.sh
rm -rf ~/apache-tomcat-10.1.55/webapps/sentistock
rm -f ~/apache-tomcat-10.1.55/webapps/sentistock.war
rm -rf ~/apache-tomcat-10.1.55/work/Catalina
cp ~/sentistock/sentistock/target/sentistock.war ~/apache-tomcat-10.1.55/webapps/
~/apache-tomcat-10.1.55/bin/startup.sh
```

---

## 17. 실행 순서 요약

터미널 1: Python 서버

```bash
conda activate sentistock
cd ~/sentistock/sentistock/python_server
python main.py
```

터미널 2: MySQL

```bash
sudo service mysql start
```

터미널 3: Tomcat

```bash
cd ~/sentistock/sentistock
mvn clean package -DskipTests

rm -rf ~/apache-tomcat-10.1.55/webapps/sentistock
rm -f ~/apache-tomcat-10.1.55/webapps/sentistock.war
cp target/sentistock.war ~/apache-tomcat-10.1.55/webapps/

~/apache-tomcat-10.1.55/bin/shutdown.sh
~/apache-tomcat-10.1.55/bin/startup.sh
```

접속:

```text
http://localhost:8080/sentistock/
```
