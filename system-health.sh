#!/bin/bash
# Мониторинг здоровья системы для DevOps

echo " System Health Check  $(date '+%Y-%m-%d %H:%M:%S')"
echo "========================================"

# 1. Проверка диска
DISK_USAGE=$(df / | tail -1 | awk '{print $5}' | tr -d '%')
if [ "$DISK_USAGE" -gt 90 ]; then
    echo " КРИТИЧНО: Диск заполнен на ${DISK_USAGE}%"
elif [ "$DISK_USAGE" -gt 80 ]; then
    echo " ВНИМАНИЕ: Диск заполнен на ${DISK_USAGE}%"
else
    echo " Диск: ${DISK_USAGE}% занято"
fi

# 2. Проверка памяти
MEM_USAGE=$(free | grep Mem | awk '{printf "%.0f", $3/$2 * 100}')
if [ "$MEM_USAGE" -gt 90 ]; then
    echo " КРИТИЧНО: Память заполнена на ${MEM_USAGE}%"
elif [ "$MEM_USAGE" -gt 80 ]; then
    echo " ВНИМАНИЕ: Память заполнена на ${MEM_USAGE}%"
else
    echo " Память: ${MEM_USAGE}% использовано"
fi

# 3. Проверка загрузки CPU (последняя минута)
LOAD=$(cat /proc/loadavg | awk '{print $1}')
echo " Загрузка CPU (1 мин): $LOAD"

# 4. Проверка важных служб
SERVICES=("ssh" "nginx")
for service in "${SERVICES[@]}"; do
    if sudo systemctl is-active --quiet "$service"; then
        echo " Служба $service: работает"
    else
        echo " Служба $service: НЕ работает"
    fi
done

# 5. Проверка доступности интернета
if ping -c 1 -W 2 google.com &> /dev/null; then
    echo " Интернет: доступен"
else
    echo " Интернет: НЕ доступен"
fi

# 6. Проверка логов на ошибки (последние 10)
ERROR_COUNT=$(sudo journalctl -p err -xb --no-pager | wc -l)
if [ "$ERROR_COUNT" -gt 0 ]; then
    echo " Ошибки в логах: $ERROR_COUNT"
else
    echo " Ошибки в логах: нет"
fi

echo "========================================"
echo " Проверка завершена"
