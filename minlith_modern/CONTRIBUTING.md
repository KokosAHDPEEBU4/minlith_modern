# Как участвовать в разработке

Спасибо за интерес к MINLITH Modern. Ниже — минимальный рабочий процесс.

## Окружение

```bash
cd minlith_modern
python -m venv .venv
# Windows:
.venv\Scripts\activate
# Linux/macOS:
source .venv/bin/activate

python -m pip install --upgrade pip
pip install -r requirements.txt
pip install -r requirements-dev.txt
```

Запуск GUI:

```bash
python -m src gui
```

CLI:

```bash
python -m src --help
python -m src calculate examples/input.xlsx -o results.xlsx
```

## Тесты и линтер

```bash
python -m pytest tests/ -q
python -m pytest tests/ --cov=src --cov-report=term-missing
python -m ruff check src/ tests/
```

Не добавляйте в README точное число тестов: оно быстро устаревает.
Актуальные цифры — в выводе `pytest` и CI.

## Стиль

- Python 3.12+, `from __future__ import annotations`.
- Длина строки — 100 символов (`ruff`, `black`).
- Публичные функции и классы — с docstring; комментарии — по делу.
- Пользовательские строки интерфейса — на русском.
- Новые зависимости — только если без них нельзя обойтись; обновляйте
  `requirements.txt` и `pyproject.toml` согласованно.

## Движки расчёта

Пользователю доступны два движка: `excel_parity` (основной) и `excel_exact`
(сверка 1:1 с Excel). Легаси-модули `geological_theory` и заглушка
`python_rework` остаются в коде для обратной совместимости старых конфигов,
но в GUI и CLI не выводятся.

Если действительно нужен новый движок:

1. Реализуйте протокол `MineralAlgorithm` из `src/core/algorithm.py`.
2. Верните заполненный `CalculationResult`.
3. Зарегистрируйте движок в `Calculator._algorithm_for_engine()` и в
   списке допустимых значений `CalculationConfig`.
4. Добавьте его в таблицу движков в README, `ARCHITECTURE.md` и в GUI-
   настройки.
5. Добавьте тесты: минимум — типы 1–5 и сравнение с `excel_parity` на
   эталонных образцах.

## Документация

- [README.md](README.md) — входная точка для пользователя.
- [ARCHITECTURE.md](ARCHITECTURE.md) — модули, поток данных, движки.
- [BUILDING.md](BUILDING.md) — сборка и установщик.
- `docs/` — теория, спецификации, справочники.

Если меняете поведение CLI, GUI или движка, обновите README и
`CHANGELOG.md`.

## Лицензия вклада

Внешние вклады принимаются по [CLA.md](../CLA.md), чтобы правообладатель
мог предлагать код также по коммерческой лицензии. Отправляя pull request,
вы соглашаетесь с условиями CLA.
