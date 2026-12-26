.PHONY: install test check

install:
	python3 -m venv .venv
	.venv/bin/python -m pip install requests python-dotenv

test:
	python3 -m json.tool workflows/linear-telegram-v1.json > /dev/null
	python3 -m json.tool workflows/linear-telegram-error.json > /dev/null
	python3 -m py_compile healthcheck.py
	docker compose --env-file /dev/null -f docker-compose.yml config --no-interpolate --quiet

check: test
	python3 tools/check_repo.py
