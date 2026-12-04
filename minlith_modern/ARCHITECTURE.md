# Архитектура MINLITH Modern

Документ для разработчиков. Пользовательская документация — в
[README.md](README.md).

## Поток данных

```
.xlsx / .xls / .csv / .zip
        │
        ▼
src/io/…  load_samples()          → list[Sample]
        │
        ▼
src/core/calculator.py            → CalculationResult
        │   ├── CalculationConfig
        │   ├── выбранный движок
        │   └── BranchPath
        ▼
┌───────────────┬───────────────┬────────────────┐
│ GUI           │ CLI           │ Python API     │
│ src/gui       │ src/cli.py    │ Calculator     │
└───────┬───────┴───────┬───────┴────────┬───────┘
        │               │                │
        ▼               ▼                ▼
  диаграммы        отчёты           БД / кэш
  src/charts       src/reports      src/database
```

`CalculationResult` содержит входной состав, формульные единицы, весовые
проценты минералов, тип породы, остатки оксидов, предупреждения,
геохимические параметры, аномалии и маршрут веток.

## Дерево модулей

```
src/
├── core/                     # расчётное ядро
│   ├── calculator.py         # оркестратор Calculator
│   ├── models.py             # OxideComposition, MineralComposition,
│   │                         # CalculationConfig, CalculationResult, RockType
│   ├── constants.py          # молярные массы, коды минералов
│   ├── coefficients.py       # k1–k4, F, A
│   ├── validation.py         # проверка состава и суммы
│   ├── types_logic.py        # типы пород 1–5
│   ├── algorithm.py          # протокол движка
│   ├── geological_theory.py  # движок по геологической теории
│   ├── excel_parity/         # движок «как Excel», без пошаговых ROUND
│   │   └── branches.py       # BranchPath — основа графа разветвлений
│   ├── excel_exact/          # адаптер к excel_port, с ROUND
│   ├── excel_port/           # реплика Excel-книги и её данных
│   ├── calibrator.py         # автокалибровка
│   ├── anomaly_detector.py   # правила аномалий
│   ├── explainer.py          # объяснения на русском
│   └── debug_tracer.py       # сбор debug trace
├── io/
│   ├── excel.py              # чтение/запись .xlsx, .xls
│   ├── csv_handler.py        # CSV
│   ├── xrf_importer.py       # XRF Bruker/Panalytical/Rigaku
│   ├── zip_handler.py        # пакетная загрузка из .zip
│   └── auto_table.py         # разбор нестандартных таблиц
├── charts/
│   ├── base.py               # базовые классы диаграмм
│   ├── classification.py     # QAPF/TAS-подобные классификации
│   ├── data_builder.py       # CalculationResult → ChartData
│   ├── built_in/             # 8 статических диаграмм
│   ├── custom/               # пользовательские диаграммы
│   └── engines/              # matplotlib, Plotly
├── reports/                  # PDF, DOCX, HTML и шаблоны
├── database/                 # SQLAlchemy, Alembic, репозитории
├── gui/
│   ├── main_window.py        # боковое меню, страницы, движки
│   ├── pages/                # welcome, files, input, results, charts,
│   │                         # reports, settings, branch graph, logs…
│   ├── widgets/              # таблицы, графики, drag-and-drop
│   ├── dialogs/              # диалоги расчёта, выбора образцов
│   ├── layout.py             # общие отступы и заголовки страниц
│   └── styles/               # default.qss (тёмная), light.qss
├── utils/                    # конфиг, кэш, логгер
├── workers/                  # фоновые задачи GUI
├── locale/                   # локализация
├── cli.py                    # CLI-команды
├── main.py                   # точка входа GUI
└── __main__.py               # python -m src …
```

## Движки

Все движки реализуют протокол `MineralAlgorithm` и возвращают
`CalculationResult`. Выбор выполняет `Calculator._algorithm_for_engine()`.

| Движок | Модуль | Особенность |
|---|---|---|
| `excel_parity` | `core/excel_parity/` | Алгоритм Excel в float64, без пошаговых `ROUND`. |
| `excel_exact` | `core/excel_exact/` | 1:1 с Excel: формулы, VBA-порядок, пошаговые `ROUND`. |

`Calculator()` без аргументов сохраняет легаси-дефолт `geological_theory`
для обратной совместимости API; CLI-команды передают `excel_parity`.

Модули `core/geological_theory.py` и заглушка `python_rework` остаются в
коде только для обратной совместимости старых конфигов и API. В GUI и CLI
они не выводятся.

`excel_parity` заполняет `BranchPath` — список принятых решений и веток.
На нём построены страница «Граф разветвлений», подсветка маршрута,
ручной выбор ветки и сравнение движков.

## Диаграммы и отчёты

`ChartData` собирается из списка `CalculationResult` в
`charts/data_builder.py`. Статические диаграммы рендерятся matplotlib,
интерактивные — Plotly в самостоятельный HTML. Отчёты собираются из
шаблонов Jinja2 + reportlab/python-docx и встраивают те же диаграммы.

## Хранение данных

- Настройки: `~/.minlith/settings.json`.
- Кэш результатов: `~/.minlith/cache` (TTL 7 дней).
- База расчётов: SQLite через SQLAlchemy; миграции — Alembic.
- Резервные копии и экспорт БД — команды `backup`, `export-db`,
  `import-db`.

## Тесты

```
tests/
├── conftest.py               # синтетические составы для типов 1–5
├── test_property.py          # Hypothesis
├── test_scenarios.py         # сценарные проверки
├── test_types_logic.py       # типы 1–5
├── test_coefficients.py      # k1–k4, F, A
├── test_excel.py             # экспорт
├── test_repository.py        # CRUD
├── test_cli.py               # CLI
└── test_gui_smoke.py         # smoke-тест GUI
```

Полный список и актуальное число тестов — в выводе `pytest`.
