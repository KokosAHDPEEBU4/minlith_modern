# Сборка MINLITH Modern

Краткая версия — в [README.md](README.md). Здесь — детали для релизной
сборки под Windows x64.

## Что нужно

- Windows 10/11 x64.
- Python 3.12+ в `PATH`.
- PyInstaller — `build_exe.bat` поставит его сам, если не найден.
- Inno Setup 6 — только для установщика; `build_installer.bat` ищет его в
  `%ISCC_EXE%`, Program Files и реестре, а при отсутствии ставит через
  `winget install -e --id JRSoftware.InnoSetup`.

## Portable-сборка

```bat
build_exe.bat
```

Результат: `..\minlith_exe\MINLITH\MINLITH.exe` (onedir). Для переноса на
другое устройство копируйте всю папку `MINLITH`, а не только `.exe`.

```bat
build_exe.bat --onefile
```

Результат: `..\minlith_exe\MINLITH.exe` — один файл.

### Почему onedir по умолчанию

`--onefile` при каждом запуске распаковывает десятки/сотни мегабайт во
временную папку, а антивирус может дополнительно сканировать распаковку.
`onedir` стартует почти сразу и лучше подходит для повседневной работы.
`--onefile` удобен только тогда, когда важен ровно один файл.

## Установщик

```bat
build_installer.bat
```

Скрипт:

1. запускает `build_exe.bat` (свежая onedir-сборка);
2. читает версию из `pyproject.toml`;
3. собирает `..\minlith_exe\MINLITH-Setup-<версия>.exe` через Inno Setup 6.

Установщик поддерживает русский и английский языки, установку в Program
Files или `%LocalAppData%\Programs`, ярлык в меню «Пуск», тихую установку
`/VERYSILENT /NORESTART` и удаление через «Установка и удаление программ».
Пользовательские данные в `~/.minlith` при удалении сохраняются.

## Что попадает в сборку

- `src/gui/styles/*.qss` — темы интерфейса;
- `src/core/excel_port/data/*` — данные Excel-реплики;
- `assets/minlith.ico` — иконка приложения;
- все подмодули `src` через `--collect-submodules src`.

## Ручная сборка

```bat
python scripts/build.py
```

или:

```bat
pyinstaller minlith.spec
```

`scripts/build.py` — старый вариант onedir-сборки. `minlith.spec` можно
использовать, если нужно изменить параметры PyInstaller вручную.

## Проверка перед релизом

```bash
python -m pytest tests/ -q
python -m ruff check src/ tests/
python scripts/verify_excel_parity.py
python scripts/verify_synthetic_grid.py
```

`verify_excel_parity.py` и `verify_synthetic_grid.py` сверяют движок с
Excel-оригиналом; подробности — в `docs/EXCEL_VERSION_*.md`.
