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
- [Возможности](#возможности)
- [Движки расчёта](#движки-расчёта)
- [Использование](#использование)
  - [GUI](#gui)
  - [CLI](#cli)
  - [Python API](#python-api)
- [Диаграммы и отчёты](#диаграммы-и-отчёты)
- [Разработка и тесты](#разработка-и-тесты)
- [Сборка](#сборка)
- [Структура проекта](#структура-проекта)
- [Типовые проблемы](#типовые-проблемы)
- [Лицензирование](#лицензирование)
- [Контакты](#контакты)

## Что это

MINLITH Modern — перезапись легендарной Excel-программы MINLITH на Python.
Она берёт весовые проценты 18 оксидов (SiO₂, TiO₂, Al₂O₃, Fe₂O₃, FeO, MgO,
CaO, Na₂O, K₂O, P₂O₅, MnO, C, SO₃, F, Cl, S, CO₂, SO) и рассчитывает
весовые проценты минералов: альбита, анортита, ортоклаза, кварца, иллита,
хлорита, карбонатов и других. Дополнительно определяются тип породы 1–5,
остатки оксидов (defect), геохимические индексы и маршрут принятия решений.

Например, по составу базальта программа показывает, сколько в нём кварца,
полевых шпатов, пироксенов и глинистых минералов, к какому типу MINLITH
относится порода и какие ветки алгоритма сработали.

```
вход:  18 оксидов, вес. %          →  выход: минералы, вес. %
       тип породы, дефект, индексы     маршрут веток, диаграммы, отчёты
```

## Скриншоты

| **Результаты расчёта** | **Диаграммы** |
|---|---|
| ![Результаты](docs/screenshots/01-results.png) | ![Диаграммы](docs/screenshots/02-charts.png) |

| **Граф разветвлений** | **Настройки** |
|---|---|
| ![Граф разветвлений](docs/screenshots/03-branch-graph.png) | ![Настройки](docs/screenshots/04-settings.png) |

## Быстрый старт

Нужен **Python 3.12+ (64-бит)**. Компилятор не требуется: PyQt6, numpy,
scipy и остальные зависимости ставятся готовыми колёсами. GUI работает на
Windows, Linux и macOS; portable-сборка ниже — для Windows x64.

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
python -m src chart examples/input.xlsx --type bar -o chart.png
python -m src report examples/input.xlsx --template full -o report.pdf
```

В `examples/input.xlsx` четыре образца: гранит, базальт, сланец и песчаник.
После расчёта в консоли будет что-то вроде:

```
Гранит   -> TYPE_2
Базальт  -> TYPE_4
Сланец   -> TYPE_4
Песчаник -> TYPE_2
```

`results.xlsx` содержит листы `Results`, `Input`, `Defect` и `GeoParams`;
`chart.png` — столбчатую диаграмму минерального состава; `report.pdf` —
готовый отчёт по шаблону `full`.

## Возможности

- **Расчёт по 18 оксидам** с определением типа породы 1–5, остатков оксидов
  и геохимических индексов (CIA, ICV, PIA, ASI, AI).
- **GUI**: перетаскивание файлов, таблица ввода, предпросмотр, прогресс,
  результаты, маршрут веток, светлая и тёмная темы.
- **Диаграммы**: 8 статических (matplotlib) и 6 интерактивных HTML (Plotly).
- **Отчёты** PDF, Word и HTML по 5 шаблонам, со встроенными диаграммами.
- **Экспорт** в Excel, CSV, JSON и LaTeX; импорт XRF (Bruker, Panalytical
  и совместимые форматы) и таблиц `.xlsx`/`.xls`/`.csv`/`.zip`.
- **Выбор движка расчёта**, включая режим 1:1 с Excel.
- **CLI** для пакетных расчётов, диаграмм, отчётов и резервных копий БД.

## Движки расчёта

| Движок | Что делает | Когда использовать |
|---|---|---|
| `excel_parity` | Повторяет алгоритм Excel в float64 без пошаговых `ROUND`. | Основной режим; используется CLI `calculate` по умолчанию. |
| `excel_exact` | Полная копия книги MINLITH: формулы, VBA-логика и пошаговые `ROUND`, включая накопление ошибки округления. | Сверка с оригинальным Excel «бит в бит». |
| `geological_theory` | Самостоятельный расчёт по геологической теории (файлы 00–07). | Исследования и сравнение с Excel-логикой. Это же режим по умолчанию у `Calculator()` без конфига. |
| `python_rework` | Заявленная Python-переработка. | **В разработке.** Пока не подключена и автоматически откатывается на `geological_theory`. |

Выбор движка:

- в GUI — «Настройки» → «Движок расчёта»;
- на верхней панели — две кнопки Excel-режимов (`excel_parity` и `excel_exact`);
- в CLI — `--engine` / `-e`;
- в API — `CalculationConfig(calculation_engine="...")`.

## Использование

### GUI

```bash
python -m src gui
```

1. Откройте «Файлы» и перетащите `.xlsx`, `.xls`, `.csv` или `.zip` либо
   нажмите «Импорт».
2. Проверьте составы на странице «Ввод» и нажмите «Рассчитать».
3. Результаты, диаграммы, отчёты и граф разветвлений доступны в
   соответствующих разделах бокового меню.

На странице «Результаты» можно выбрать образец, посмотреть минералы,
открыть маршрут веток и сравнить движки `excel_parity` и `excel_exact`
бок о бок.

### CLI

```bash
# Расчёт
python -m src calculate examples/input.xlsx -o results.xlsx

# Статическая диаграмма
python -m src chart examples/input.xlsx --type bar -o chart.png

# Интерактивная диаграмма (Plotly HTML)
python -m src chart examples/input.xlsx --type bar --interactive -o chart.html

# Отчёт
python -m src report examples/input.xlsx --template full -o report.pdf

# Проверка и информация о файле
python -m src validate examples/input.xlsx
python -m src info examples/input.xlsx

# Справочники
python -m src list-charts
python -m src list-templates

# Резервная копия и экспорт БД
python -m src backup -o backups/
python -m src export-db -o export.json
```

Основные флаги:

| Флаг | Команды | Описание |
|---|---|---|
| `--verbose`, `-V` | `calculate` | Подробный вывод и debug trace. |
| `--timeout N` | `calculate` | Таймаут расчёта на образец, секунд (по умолчанию 120). |
| `--config FILE` | `calculate` | JSON-файл конфигурации. |
| `--engine`, `-e` | `calculate` | Движок расчёта; см. [таблицу выше](#движки-расчёта). |
| `--no-cache` | `calculate` | Не использовать кэш результатов. |
| `--force` | `calculate` | Пересчитать, игнорируя кэш. |
| `--format`, `-f` | `calculate`, `report` | Формат результата: `xlsx`, `csv`, `json`, `pdf`, `docx`, `html`. Для `report` это формат отчёта. У `chart` формат определяется расширением `-o` и флагом `--interactive`. |
| `--template`, `-t` | `calculate`, `report` | Шаблон отчёта: `brief`, `standard`, `full`, `core`, `geochemical`. |
| `--type`, `-T` | `chart` | Тип диаграммы; список — `python -m src list-charts`. |
| `--dpi N` | `chart` | Разрешение изображения. |
| `--interactive` | `chart` | Экспорт в интерактивный HTML (Plotly). |

Глобальные флаги `--timeout`, `--config`, `--engine` и `--verbose` сейчас
читает только `calculate`. Команды `chart` и `report` используют
`Calculator()` с настройками по умолчанию (в том числе `geological_theory`).

> Точные названия диаграмм для `--type` смотрите в `python -m src list-charts`.
> Например, для A-CN-K используйте `--type a-cn-k`, для столбчатой —
> `--type bar`. Значение `tas` в этой версии не поддерживается.

### Python API

```python
from src.core.models import CalculationConfig, OxideComposition, Sample
from src.core.calculator import Calculator

comp = OxideComposition(
    sio2=52.5, tio2=0.99, al2o3=23.41, fe2o3=1.71, feo=8.06,
    mgo=2.35, cao=0.28, na2o=0.94, k2o=3.45,
    p2o5=0.31, mno=0.157502,
    # Остальные 7 оксидов (C, SO3, F, Cl, S, CO2, SO) по умолчанию 0.0.
)
sample = Sample(name="T-O2", composition=comp)

calc = Calculator(config=CalculationConfig(calculation_engine="excel_parity"))
result = calc.calculate_single(sample)

print(result.rock_type.name)      # TYPE_5 — тип 5 по классификации MINLITH
print(result.minerals_weight.ab)  # 7.82 — альбит (Ab), вес. %
print(result.defect)              # остатки оксидов
print(result.anomalies)           # список аномалий/гипотез
```

`MineralComposition` хранит короткие имена полей: `ab` — альбит, `an` —
анортит, `or_` — ортоклаз, `q` — кварц, `ill` — иллит, `chl` — хлорит.
Полный список — в `src/core/models.py`.

## Диаграммы и отчёты

- **8 статических диаграмм (matplotlib):** bar, pie, defect, A-CN-K, heatmap,
  rock type, box plot, PCA biplot.
- **6 интерактивных диаграмм (Plotly HTML):** bar, pie, A-CN-K, heatmap,
  boxplot, rock type.
- **5 шаблонов отчётов:** brief, standard, full, core, geochemical.

Авторитетные списки формируют сами команды:

```bash
python -m src list-charts
python -m src list-templates
```

> В CLI флаг `--interactive` сейчас гарантированно работает для `bar`, `pie`
> и `heatmap`. Остальные интерактивные типы (A-CN-K, box plot, rock type)
> доступны из GUI.

В GUI диаграммы открываются на странице «Диаграммы»: выберите типы,
образцы и минералы, затем нажмите «Построить выбранные». Интерактивный HTML
экспортируется кнопкой «Интерактивный HTML…».

## Разработка и тесты

```bash
pip install -r requirements-dev.txt

# Все тесты
python -m pytest tests/ -q

# С покрытием
python -m pytest tests/ --cov=src --cov-report=term-missing

# Property-based и сценарные тесты
python -m pytest tests/test_property.py -q
python -m pytest tests/test_scenarios.py -q

# Линтер
python -m ruff check src/ tests/
```

Автокалибровка по эталонной книге MINLITH:

```bash
python scripts/calibrate.py MINLITH1.xlsx -o scripts/calibration_config.json --maxiter 1000
```

Конкретное число тестов намеренно не зафиксировано в README — смотрите
вывод `pytest`. Правила для контрибьюторов — в [CONTRIBUTING.md](CONTRIBUTING.md).

## Сборка

```bat
build_exe.bat              :: onedir, быстрый запуск
build_exe.bat --onefile    :: один файл, медленнее стартует
build_installer.bat        :: установщик Windows (Inno Setup 6)
```

Результат: `../minlith_exe/MINLITH/MINLITH.exe` (папку копируйте целиком)
или `../minlith_exe/MINLITH-Setup-<версия>.exe`. Python на целевой машине
не нужен.

Почему onedir по умолчанию, что входит в сборку и как собрать вручную —
в [BUILDING.md](BUILDING.md).

## Структура проекта

```
minlith_modern/
├── src/                 # расчётное ядро, GUI, CLI, диаграммы, отчёты, БД
├── tests/               # unit, scenario и property-based тесты
├── examples/            # пример входного файла input.xlsx
├── docs/                # скриншоты, теория, спецификации
├── scripts/             # сборка, калибровка, проверка паритета
├── templates/           # Excel-шаблоны и шаблоны отчётов
├── build_exe.bat        # portable-сборка
├── build_installer.bat  # установщик Windows
├── pyproject.toml
├── CHANGELOG.md
└── minlith.spec         # PyInstaller
```

Подробное дерево модулей, поток данных и устройство движков —
в [ARCHITECTURE.md](ARCHITECTURE.md).

## Типовые проблемы

**`No module named src.gui.app`.** Такого модуля нет. Запускайте
`python -m src gui` из папки `minlith_modern`.

**Не ставится PyQt6.** Проверьте, что Python 64-битный и версии 3.12+;
обновите `pip`. Компилятор не нужен — должны использоваться готовые wheels.

**Excel-файл не читается.** Поддерживаются `.xlsx`, `.xls`, `.csv` и `.zip`.
В листе должны быть названия образцов в строке 1 (начиная с колонки B) и
оксиды `SiO2`…`SO` в колонках A, строки 2–19. Готовый образец формата —
`examples/input.xlsx`.

**Предупреждение о сумме оксидов.** Нормальный диапазон — 98–102 %.
Проверьте анализ; при необходимости включите автокоррекцию в «Настройках».

**Диаграммы пустые.** Сначала выполните расчёт, затем на странице
«Диаграммы» выберите типы и нажмите «Построить выбранные».

**Portable-сборка не запускается.** Копируйте всю папку `MINLITH`, а не
только `.exe`; сборка рассчитана на Windows x64.

## Лицензирование

- Community-версия — **AGPL-3.0-only**: [LICENSE](../LICENSE).
- Коммерческая лицензия для компаний, которым не подходит AGPL:
  [LICENSING.md](../LICENSING.md).
- Внешние вклады принимаются по CLA: [CLA.md](../CLA.md).

История изменений — [CHANGELOG.md](CHANGELOG.md).

## Контакты

Коммерческие запросы и вопросы по лицензированию:
**ssdbd2094@gmail.com**
