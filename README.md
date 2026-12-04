# MINLITH Modern v0.7.0

Нормативный минералогический расчёт из химического состава горных пород.

![Python](https://img.shields.io/badge/python-3.12%2B-blue)
![License](https://img.shields.io/badge/license-AGPL--3.0%20%2F%20Commercial-blue)
![Version](https://img.shields.io/badge/version-0.7.0-informational)
![Build](https://img.shields.io/badge/build-Windows%20x64-lightgrey)

## Содержание

- [Что это](#что-это)
- [Скриншоты](#скриншоты)
- [Быстрый старт](#быстрый-старт)
- [Использование](#использование)
- [Что в репозитории](#что-в-репозитории)
- [Возможности](#возможности)
- [Движки расчёта](#движки-расчёта)
- [Документация](#документация)
- [Статус](#статус)
- [Лицензирование](#лицензирование)
- [Контакты](#контакты)

## Что это

MINLITH Modern — перезапись легендарной Excel-программы MINLITH на Python.
Она берёт весовые проценты 18 оксидов (SiO₂, TiO₂, Al₂O₃, Fe₂O₃, FeO, MgO,
CaO, Na₂O, K₂O, P₂O₅, MnO, C, SO₃, F, Cl, S, CO₂, SO) и рассчитывает
весовые проценты минералов: альбита, анортита, ортоклаза, кварца, иллита,
хлорита, карбонатов и других. Дополнительно определяются тип породы 1–5,
остатки оксидов, геохимические индексы и маршрут принятия решений.

```
вход:  18 оксидов, вес. %          →  выход: минералы, вес. %
       тип породы, дефект, индексы     маршрут веток, диаграммы, отчёты
```

## Скриншоты

| **Результаты расчёта** | **Диаграммы** |
|---|---|
| ![Результаты](minlith_modern/docs/screenshots/01-results.png) | ![Диаграммы](minlith_modern/docs/screenshots/02-charts.png) |

| **Граф разветвлений** | **Настройки** |
|---|---|
| ![Граф разветвлений](minlith_modern/docs/screenshots/03-branch-graph.png) | ![Настройки](minlith_modern/docs/screenshots/04-settings.png) |

## Быстрый старт

Нужен **Python 3.12+ (64-бит)**. Компилятор не нужен: PyQt6, NumPy, SciPy
и остальные зависимости устанавливаются как готовые бинарные пакеты
(wheels), а не собираются из исходников. GUI работает на Windows, Linux и
macOS; портативная сборка — для Windows x64.

```bash
cd minlith_modern

python -m venv .venv
# Windows:
.venv\Scripts\activate
# Linux/macOS:
source .venv/bin/activate

python -m pip install --upgrade pip
pip install -r requirements.txt

# GUI
python -m src gui

# CLI на примере из examples/
python -m src calculate examples/input.xlsx -o results.xlsx
```

В `minlith_modern/examples/input.xlsx` четыре образца: гранит, базальт,
сланец и песчаник. Вывод в консоли будет примерно таким:

```
Гранит   -> TYPE_2
Базальт  -> TYPE_4
Сланец   -> TYPE_4
Песчаник -> TYPE_2
```

Подробная инструкция, CLI, Python API и troubleshooting —
в [`minlith_modern/README.md`](minlith_modern/README.md).

## Использование

- **GUI:** `python -m src gui` из папки `minlith_modern`.
- **CLI:** `python -m src calculate examples/input.xlsx -o results.xlsx`,
  затем `python -m src chart ...`, `python -m src report ...`.
- **Python API:** `Calculator(config=CalculationConfig(calculation_engine="excel_parity"))`.

Полные примеры, флаги и ограничения — в
[README проекта](minlith_modern/README.md#использование).

## Что в репозитории

| Папка | Что это |
|-------|---------|
| [`minlith_modern/`](minlith_modern/README.md) | **Рабочий проект**: PyQt6 GUI + CLI + расчётный движок (Python) |
| [`minlith_modern/ARCHITECTURE.md`](minlith_modern/ARCHITECTURE.md) | Модули, поток данных, устройство движков |
| [`minlith_modern/BUILDING.md`](minlith_modern/BUILDING.md) | Сборка, установщик, ручная сборка |
| [`minlith_modern/CONTRIBUTING.md`](minlith_modern/CONTRIBUTING.md) | Окружение, тесты, стиль, вклад в проект |
| [`minlith_modern/CHANGELOG.md`](minlith_modern/CHANGELOG.md) | История изменений |
| [`docs/`](docs/README.md) | Теория (`algorithm/`), справочники (`reference/`), планы (`planning/`) |
| [`src_excel/`](src_excel/) | Оригинальные Excel-исходники MINLITH — только эталон, в коде не используются |
| [`pdf/`](pdf/) | Печатная документация и методички |
| [`reports/`](reports/) | Результаты сверки движка с оригиналом (CSV) |
| [`_trash/`](_trash/) | Удалённое/дубликаты — чистится пользователем вручную |

## Возможности

- **Расчёт по 18 оксидам** с определением типа породы 1–5, остатков оксидов
  и геохимических индексов (CIA, ICV, PIA, ASI, AI).
- **GUI**: перетаскивание файлов, таблица ввода, предпросмотр, прогресс,
  результаты, маршрут веток, светлая и тёмная темы.
- **Диаграммы**: 8 статических (Matplotlib) и 6 интерактивных HTML (Plotly).
- **Отчёты** PDF, Word и HTML по 5 шаблонам, со встроенными диаграммами.
- **Экспорт** в Excel, CSV, JSON и LaTeX; импорт XRF (Bruker, Panalytical
  и совместимые форматы) и таблиц `.xlsx`/`.xls`/`.csv`/`.zip`.
- **CLI** для пакетных расчётов, диаграмм, отчётов и резервных копий БД.

## Движки расчёта

Поддерживаются два движка:

| Движок | Что делает | Когда использовать |
|---|---|---|
| `excel_parity` | Повторяет алгоритм Excel в float64 без пошаговых `ROUND`. | Основной режим; используется в GUI и CLI по умолчанию. |
| `excel_exact` | Полная копия книги MINLITH: формулы, VBA-логика и пошаговые `ROUND`. | Сверка с оригинальным Excel «бит в бит». |

Подробнее — в разделе
[«Движки расчёта»](minlith_modern/README.md#движки-расчёта).

## Документация

- [README проекта](minlith_modern/README.md) — установка, CLI, API, типовые проблемы.
- [Архитектура](minlith_modern/ARCHITECTURE.md) — модули и поток данных.
- [Сборка](minlith_modern/BUILDING.md) — портативная сборка и установщик.
- [Контрибьютинг](minlith_modern/CONTRIBUTING.md) — тесты, стиль, правила.
- [Индекс документации](docs/README.md) — теория, справочники, планы.
- [История изменений](minlith_modern/CHANGELOG.md).
- [Правила работы с репозиторием](AGENTS.md).

## Статус

- Версия: **v0.7.0**.
- Полный паритет расчётного движка с Excel-оригиналом: **16000/16000**
  (2026-09-16); воспроизводится скриптом
  `minlith_modern/scripts/verify_synthetic_grid.py`.
- Тесты: `python -m pytest -q` в `minlith_modern/` (актуальное число —
  в выводе pytest).

## Лицензирование

- Community-версия — **AGPL-3.0-only** ([`LICENSE`](LICENSE)).
- Для компаний доступна **платная коммерческая лицензия** — условия и
  порядок оформления в [`LICENSING.md`](LICENSING.md).
- Внешние вклады — по [`CLA.md`](CLA.md).

## Контакты

Коммерческие запросы и вопросы по лицензированию:
**ssdbd2094@gmail.com**
