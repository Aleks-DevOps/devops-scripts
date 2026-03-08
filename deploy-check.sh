#!/bin/bash
# Скрипт проверки сервиса для DevOps

# Цвета для вывода (опционально, но красиво)
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # Без цвета

# Проверка: передан ли аргумент
if [ -z "$1" ]; then
    echo -e "${RED} Ошибка: не указан сервис!${NC}"
    echo "Использование: $0 <имя_сервиса>"
    echo "Пример: $0 nginx"
    exit 1
fi

SERVICE=$1
echo -e "${YELLOW} Проверяю сервис: $SERVICE${NC}"
echo "================================"

# Проверка 1: запущена ли служба
if sudo systemctl is-active --quiet "$SERVICE"; then
    echo -e "${GREEN} Служба $SERVICE работает${NC}"
else
    echo -e "${RED} Служба $SERVICE НЕ работает!${NC}"
    exit 2
fi

# Проверка 2: есть ли процесс
if pgrep -x "$SERVICE" > /dev/null; then
    echo -e "${GREEN} Процесс $SERVICE найден${NC}"
else
    echo -e "${YELLOW} Процесс $SERVICE не найден (но служба активна)${NC}"
fi

# Проверка 3: для веб-серверов  проверка порта
if [ "$SERVICE" == "nginx" ] || [ "$SERVICE" == "apache2" ]; then
    if sudo ss -tulpn | grep -q ":80 "; then
        echo -e "${GREEN} Порт 80 открыт${NC}"
    else
        echo -e "${RED} Порт 80 не слушается!${NC}"
    fi
    
    # Проверка HTTP-ответа
    HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost)
    if [ "$HTTP_CODE" == "200" ]; then
        echo -e "${GREEN} HTTP-ответ: $HTTP_CODE${NC}"
    else
        echo -e "${RED} HTTP-ответ: $HTTP_CODE${NC}"
    fi
fi

echo "================================"
echo -e "${GREEN} Проверка завершена${NC}"
