#!/bin/bash
# MySQL 8.0 High Availability Recovery Script
# 컨테이너 장애 시 즉시 복구

set -e

echo "======================================"
echo "MySQL 8.0 Recovery Script"
echo "======================================"

# 컨테이너 존재 여부 확인 및 제거
if docker ps -a --format '{{.Names}}' | grep -q '^mysql80$'; then
    echo "기존 mysql80 컨테이너 제거 중..."
    docker rm -f mysql80 2>/dev/null || true
fi

# 컨테이너 재생성
echo "MySQL 8.0 컨테이너 복구 중..."
docker run -d \
  --name mysql80 \
  --entrypoint /entrypoint-wrapper/entrypoint-wrapper.sh \
  -p 3306:3306 \
  -v mysql80-data:/var/lib/mysql \
  -v mysql80-config:/etc/mysql \
  -v mysql80-logs:/var/log/mysql \
  -v mysql80-mycnf:/mycnf-source \
  -v mysql80-entrypoint:/entrypoint-wrapper \
  -e MYSQL_ROOT_PASSWORD=rootpassword \
  mysql:8.0 mysqld

echo ""
echo "MySQL 8.0 시작 대기 중 (약 15초)..."
sleep 15

# 상태 확인
if docker ps --format '{{.Names}}' | grep -q '^mysql80$'; then
    echo ""
    echo "✅ MySQL 8.0 복구 완료!"
    echo ""
    echo "접속 정보:"
    echo "  - 포트: 3306"
    echo "  - 사용자: root"
    echo "  - 비밀번호: rootpassword"
    echo ""
    echo "접속 방법:"
    echo "  docker exec -it mysql80 mysql -uroot -prootpassword"
    echo "  mysql -h 127.0.0.1 -P 3306 -uroot -prootpassword"
else
    echo ""
    echo "❌ MySQL 8.0 복구 실패!"
    echo "로그 확인: docker logs mysql80"
    exit 1
fi
