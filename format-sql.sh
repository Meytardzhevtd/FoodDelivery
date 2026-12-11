#!/usr/bin/env bash
# format-sql.sh
# Автоматически устанавливает pgFormatter и рекурсивно форматирует все файлы .sql в текущей директории.

set -euo pipefail

# ---------- 1. Проверка и установка pg_format ----------
if ! command -v pg_format >/dev/null 2>&1; then
    echo "pg_format не найден. Начинаю установку..."

    # Проверка наличия perl (обязательно для pgFormatter)
    if ! command -v perl >/dev/null 2>&1; then
        echo "Ошибка: не найден perl. Установите perl и повторите попытку."
        exit 1
    fi

    # Определение менеджера пакетов и установка
    if command -v apt-get >/dev/null 2>&1; then
        # Debian/Ubuntu
        echo "Обнаружен apt. Устанавливаю pgformatter..."
        sudo apt-get update
        sudo apt-get install -y pgformatter
    elif command -v dnf >/dev/null 2>&1; then
        # Fedora/RHEL
        echo "Обнаружен dnf. Устанавливаю pgformatter..."
        sudo dnf install -y pgformatter
    elif command -v yum >/dev/null 2>&1; then
        # CentOS
        echo "Обнаружен yum. Устанавливаю pgformatter..."
        sudo yum install -y pgformatter
    elif command -v brew >/dev/null 2>&1; then
        # macOS
        echo "Обнаружен brew. Устанавливаю pgformatter..."
        brew install pgformatter
    else
        echo "Не удалось определить менеджер пакетов."
        echo "Пожалуйста, установите pgFormatter вручную: https://github.com/darold/pgFormatter"
        exit 1
    fi

    # Повторная проверка
    if ! command -v pg_format >/dev/null 2>&1; then
        echo "Установка не удалась. Убедитесь, что pg_format находится в PATH."
        exit 1
    fi
    echo "pg_format успешно установлен."
else
    echo "pg_format уже установлен: $(command -v pg_format)"
fi

# ---------- 2. Рекурсивный поиск и форматирование файлов .sql ----------
echo "Начинаю поиск файлов .sql в текущей директории..."

# Используем find для рекурсивного обхода, -print0 и xargs -0 для корректной обработки имён с пробелами
# Опция -i (--inplace) перезаписывает исходные файлы
find . -type f -name '*.sql' -print0 | xargs -0 -r pg_format -i

echo "Форматирование завершено."