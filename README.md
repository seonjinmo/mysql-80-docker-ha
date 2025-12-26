# MySQL 8.0 Docker High Availability

MySQL 8.0 컨테이너 장애 시 즉시 복구할 수 있는 자동화 스크립트입니다.

## 특징

- **복구 시간**: ~15초
- **데이터 보존**: Docker 볼륨 기반으로 컨테이너 삭제 후에도 데이터 유지
- **100% 볼륨 기반**: 모든 데이터, 설정, 로그가 Docker 볼륨에 저장

## 빠른 시작

### 1. 복구 스크립트 실행

```bash
./recover-mysql80.sh
```

### 2. 접속 확인

```bash
# Docker exec로 접속
docker exec -it mysql80 mysql -uroot -prootpassword

# MySQL 클라이언트로 접속
mysql -h 127.0.0.1 -P 3306 -uroot -prootpassword
```

## 시스템 구성

### 포트
- **3306**: MySQL 서버 포트

### 접속 정보
- **사용자**: root
- **비밀번호**: rootpassword
- **컨테이너명**: mysql80

### Docker 볼륨 (5개)

```
mysql80-data       → /var/lib/mysql      (데이터 파일)
mysql80-config     → /etc/mysql          (설정 디렉토리)
mysql80-logs       → /var/log/mysql      (로그 파일)
mysql80-mycnf      → /mycnf-source       (my.cnf 원본)
mysql80-entrypoint → /entrypoint-wrapper (entrypoint 스크립트)
```

## 복구 프로세스

복구 스크립트는 다음 단계를 자동으로 수행합니다:

1. 기존 컨테이너 확인 및 제거
2. Docker 볼륨 검증 (데이터 보존)
3. 컨테이너 재생성 with 모든 볼륨 마운트
4. MySQL 시작 대기 (15초)
5. 상태 확인 및 결과 보고

## 복구 후 확인

### 컨테이너 상태
```bash
docker ps --filter name=mysql80
```

### 데이터 보존 확인
```bash
# 데이터베이스 목록
docker exec mysql80 mysql -uroot -prootpassword -e "SHOW DATABASES;"

# 테이블 확인
docker exec mysql80 mysql -uroot -prootpassword -e "SELECT * FROM your_db.your_table;"
```

### 로그 확인
```bash
# 에러 로그
docker exec mysql80 tail -f /var/log/mysql/error.log

# 슬로우 쿼리 로그
docker exec mysql80 tail -f /var/log/mysql/slow-query.log

# Docker 로그
docker logs mysql80
```

## 트러블슈팅

### 복구 실패 시

1. **볼륨 확인**
   ```bash
   docker volume ls | grep mysql80
   ```

2. **로그 확인**
   ```bash
   docker logs mysql80
   ```

3. **수동 재시작**
   ```bash
   docker start mysql80
   ```

4. **완전 재설치** (데이터 유지)
   ```bash
   docker stop mysql80
   docker rm mysql80
   ./recover-mysql80.sh
   ```

### 포트 충돌

```bash
# 포트 사용 확인
lsof -i :3306

# 기존 프로세스 종료 후 재시도
```

## 유용한 명령어

### 컨테이너 관리
```bash
# 중지
docker stop mysql80

# 시작
docker start mysql80

# 재시작
docker restart mysql80

# 삭제 (볼륨은 보존됨)
docker rm -f mysql80
```

### 백업
```bash
# SQL 백업
docker exec mysql80 mysqldump -uroot -prootpassword --all-databases > mysql80_backup.sql

# 볼륨 백업
docker run --rm \
  -v mysql80-data:/data \
  -v $(pwd):/backup \
  alpine tar czf /backup/mysql80-data-backup.tar.gz -C /data .
```

### 복원
```bash
# SQL 복원
docker exec -i mysql80 mysql -uroot -prootpassword < mysql80_backup.sql
```

## 관련 프로젝트

- [MySQL 8.4 Docker HA](https://github.com/yourusername/mysql-84-docker-ha)
- [MySQL 9.0 Docker HA](https://github.com/yourusername/mysql-90-docker-ha)
- [MySQL 9.5 Docker HA](https://github.com/yourusername/mysql-95-docker-ha)
- [전체 HA 문서](https://github.com/yourusername/mysql-docker-ha-docs)

## 라이선스

MIT

## 버전

- **MySQL**: 8.0
- **스크립트 버전**: 1.0
- **작성일**: 2025-12-24
