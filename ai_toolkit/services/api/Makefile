.PHONY: install run migrate test clean

install:
	pip install -e .

run:
	uvicorn app.main:app --reload

migrate:
	alembic upgrade head

migrate-create:
	alembic revision --autogenerate -m "$(msg)"

test:
	pytest

clean:
	find . -type d -name __pycache__ -exec rm -r {} +
	find . -type f -name "*.pyc" -delete

