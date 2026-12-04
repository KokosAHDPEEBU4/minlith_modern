# Пример входного файла

`input.xlsx` — минимальный пример для быстрого старта. В нём четыре
образца: гранит, базальт, сланец и песчаник.

## Формат

- Лист `Данные`.
- Строка 1: названия образцов начиная с колонки B.
- Колонка A, строки 2–19: оксиды в порядке
  `SiO2`, `TiO2`, `Al2O3`, `Fe2O3`, `FeO`, `MgO`, `CaO`, `Na2O`, `K2O`,
  `P2O5`, `MnO`, `C`, `SO3`, `F`, `Cl`, `S`, `CO2`, `SO`.
- Значения — весовые проценты. Пустая ячейка читается как 0.
- Сумма оксидов желательна в диапазоне 98–102 %.

Поддерживаются также `.xls`, `.csv` и `.zip` (см. README).

## Проверка

```bash
python -m src validate examples/input.xlsx
python -m src calculate examples/input.xlsx -o results.xlsx
python -m src chart examples/input.xlsx --type bar -o chart.png
python -m src report examples/input.xlsx --template full -o report.pdf
```

Ожидаемые типы пород: `TYPE_2`, `TYPE_4`, `TYPE_4`, `TYPE_2`.
