# AGENTS.md

## Контекст проекта

- Название: Linear Telegram Bot v2
- Назначение: создавать и просматривать задачи Linear из Telegram.
- Статус: active
- Стек: n8n, JavaScript в узлах Code, Telegram Bot API, Linear API,
  Docker Compose, ngrok, Python для диагностики.
- Основной workflow: `workflows/linear-telegram-v1.json`. Telegram отправляет
  webhook через ngrok в n8n. Telegram Trigger передаёт сообщение в Switch.
  Выбранная ветка обращается к Linear или отправляет ответ в Telegram.
- Обработка ошибок: `workflows/linear-telegram-error.json` получает
  событие Error Trigger и отправляет уведомление в Telegram.
- Данные n8n хранятся во внешнем томе `linear-telegram-bot_n8n_data`.

## Быстрый старт

```bash
make install
make check
```

## Правила

- Источник истины по структуре — этот файл.
- Термины — `GLOSSARY.md`.
- Процесс от идеи до merge — `docs/workflow.md`.
- Спецификации задач — `specs/README.md`.
- Архитектурные решения — `docs/adr/`.
- При изменении команд сверяй ветки Switch, ответы бота и README.
- При импорте workflow проверь привязку Error Workflow в n8n.

## Команды

| Команда | Что делает |
|---|---|
| `make install` | Создаёт .venv и устанавливает зависимости диагностики |
| `make test` | Проверяет JSON, синтаксис Python и конфигурацию Compose |
| `make check` | Выполняет make test и проверяет структуру репозитория, README, CLAUDE.md и спецификации |
| `docker compose up -d` | Запускает n8n и ngrok после настройки окружения |
| `docker compose ps` | Показывает состояние контейнеров |
| `docker compose down` | Останавливает сервисы |
| `.venv/bin/python healthcheck.py` | Проверяет n8n, ngrok и Linear API |

## Stop-Rule

До реализации получи одобрение плана. Остановись и запроси решение человека,
если требования неоднозначны, нужен выход за пределы утверждённого плана
или действие входит в список обязательных подтверждений. Продолжай после
согласования. При изменении требований сначала согласуй спецификацию и план.

## Можно без спроса
- Читать любые файлы репозитория.
- Запускать `make check` и `make test`.
- Создавать ветки и коммиты в них (Conventional Commits).

## Требует подтверждения человека
- Менять `AGENTS.md`, `specs/*`, `docs/adr/*`.
- Добавлять/удалять зависимости.
- Менять `.mcp.json` или давать агенту новые инструменты.
- Мержить PR.
- Работать с секретами, `.env`, credentials.
- Удалять файлы вне своей задачи.

## Формат ответа
- План — нумерованным списком с критериями готовности.
- Diff — с указанием затронутых spec/FR и ADR, способа проверки каждого FR и результата.
- Если не уверен — задай вопрос, не угадывай.

## Указатели
- Неясен термин → `GLOSSARY.md`
- Неясен процесс → `docs/workflow.md`
- Нужна спека → `specs/README.md`
- Архитектурное решение → `docs/adr/`
