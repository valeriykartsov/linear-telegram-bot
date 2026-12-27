# Linear Telegram Bot v2

Telegram-бот создаёт задачи в Linear, показывает список задач и выбирает задачи со сроком на сегодня.

| Команда | Действие |
|---|---|
| `/start` | Подтверждает, что бот уже запущен. |
| `/new <текст>` | Создаёт задачу в Linear, добавляет дату и время к заголовку и возвращает идентификатор задачи. |
| `/tasks` | Показывает идентификаторы и заголовки задач из Linear. |
| `/today` | Показывает задачи, у которых `dueDate` совпадает с текущей датой в часовом поясе `Europe/Amsterdam`. |
| `/help` | Показывает справку по командам. |
| `/stop` | Остановка через Telegram не реализована. Бот отвечает, что команда неизвестна. |

## Архитектура

Docker Compose запускает n8n и ngrok. Telegram Bot API передаёт сообщения через публичный HTTPS-адрес ngrok в Telegram Trigger. В основном workflow `linear-telegram-v1` узел Switch выбирает ветку по тексту команды. Узлы Linear создают и получают задачи, а узлы Code на JavaScript формируют списки для ответа в Telegram.

При ошибке основной workflow вызывает `linear-telegram-error`. Его узел Error Trigger запускает отправку уведомления в Telegram.

```mermaid
flowchart LR
    TG["Telegram Bot API"] -->|HTTPS webhook| NG["ngrok"]
    NG -->|n8n:5678| BOT["n8n · linear-telegram-v1"]
    BOT <-->|Linear API| LINEAR["Linear"]
    BOT -->|Ответ| TG
    BOT -->|Ошибка| ERR["n8n · linear-telegram-error"]
    ERR -->|Уведомление| TG
```

## Быстрый старт

Нужны Make, Python 3.11 или новее и Docker с Compose. Для работы бота понадобятся публичный HTTPS-адрес ngrok, токен Telegram-бота и доступ к Linear.

```bash
make install
make check
```

Первая команда создаёт `.venv` и устанавливает `requests` и `python-dotenv` для диагностики. Вторая проверяет файлы проекта и конфигурацию Compose без запуска сервисов.

### Настройка окружения

При первом запуске создайте локальный файл из образца.

```bash
cp -n .env.example .env
```

Заполните пустые поля в `.env` и проверьте значения из образца.
Если у вас уже есть `.env`, добавьте в него `N8N_URL` и `NGROK_URL`, если они отсутствуют.

| Переменная | Значение |
|---|---|
| `N8N_HOST` | Имя хоста n8n без схемы, например `localhost` для локального интерфейса. |
| `N8N_PROTOCOL` | Протокол n8n. В образце указан `https`. Для локального запуска по HTTP укажите `http`. |
| `N8N_URL` | Адрес n8n для диагностики. В образце указан `http://localhost:5678`. |
| `WEBHOOK_URL` | Публичный базовый URL для webhook n8n, например `https://example.ngrok.app/`. |
| `NGROK_AUTHTOKEN` | Токен учётной записи ngrok. |
| `NGROK_URL` | Публичный HTTPS-адрес туннеля ngrok, соответствующий `WEBHOOK_URL`. |
| `TELEGRAM_BOT_TOKEN` | Токен бота для подключения Telegram в n8n. |
| `LINEAR_API_KEY` | Ключ Linear для подключения в n8n и проверки API через `healthcheck.py`. |

### Запуск и настройка n8n

1. Проверьте наличие внешнего тома через `docker volume ls`. Если тома `linear-telegram-bot_n8n_data` ещё нет, создайте его командой `docker volume create linear-telegram-bot_n8n_data`.
2. Запустите сервисы и проверьте состояние контейнеров.

   ```bash
   docker compose up -d
   docker compose ps
   ```

3. Откройте [локальный интерфейс n8n](http://localhost:5678). При первой настройке импортируйте сначала `workflows/linear-telegram-error.json`, затем `workflows/linear-telegram-v1.json`.
4. В n8n настройте учётные данные Telegram для обоих workflow и Linear для основного. В узле Create an issue выберите команду Linear, в которой бот будет создавать задачи.
5. В настройках основного workflow выберите `linear-telegram-error` в поле Error Workflow. Сохраните настройки и активируйте основной workflow.
6. Отправьте боту `/help`. Ожидаемый результат — сообщение со списком доступных команд.

### Диагностика и остановка

Для проверки доступности n8n, ngrok и Linear API запустите диагностику из корня проекта.

```bash
.venv/bin/python healthcheck.py
```

При успехе скрипт выводит `Healthcheck: PASS`. Для остановки сервисов выполните `docker compose down`. Данные n8n сохраняются во внешнем томе.

## Структура

| Путь | Назначение |
|---|---|
| [`workflows/linear-telegram-v1.json`](workflows/linear-telegram-v1.json) | Обработка команд Telegram и работа с Linear |
| [`workflows/linear-telegram-error.json`](workflows/linear-telegram-error.json) | Уведомления об ошибках |
| [`docker-compose.yml`](docker-compose.yml) | Сервисы n8n и ngrok, внешний том |
| [`.env.example`](.env.example) | Образец переменных окружения |
| [`healthcheck.py`](healthcheck.py) | Проверка работающих интеграций |
| [`Makefile`](Makefile) | Установка зависимостей диагностики и запуск проверок |
| [`tools/check_repo.py`](tools/check_repo.py) | Проверка структуры репозитория и документации |
| [`specs/`](specs/) | Требования и критерии готовности |
| [`docs/adr/`](docs/adr/) | Архитектурные решения |

## Принятые решения

- [Принятие стандарта разработки](docs/adr/0001-adopt-template.md) — единые инструкции для агентов и одинаковый запуск проверок локально и в GitHub Actions.

## Разработка

[Инструкции для агентов](AGENTS.md) · [Глоссарий](GLOSSARY.md) · [Спецификации](specs/) · [Процесс работы](docs/workflow.md)

[Спецификация внедрения стандарта](specs/0001-adopt-template.md)

Проект использует Git и GitHub. Перед ревью запустите `make check`. Для проверки только JSON, синтаксиса Python и конфигурации Compose используйте `make test`.
