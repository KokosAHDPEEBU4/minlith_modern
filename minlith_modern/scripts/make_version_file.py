"""Генерация version-файла PyInstaller из версии pyproject.toml.

Содержимое — VSVersionInfo (передаётся PyInstaller через --version-file),
чтобы у MINLITH.exe были заполнены свойства «Подробно» в Проводнике:
ProductName, FileVersion, описание, копирайт.

Запуск:
    python scripts/make_version_file.py            # напечатать в stdout
    python scripts/make_version_file.py <путь>     # записать в файл (utf-8)
"""

from __future__ import annotations

import sys
import tomllib
from pathlib import Path

PYPROJECT = Path(__file__).resolve().parent.parent / "pyproject.toml"


def build_version_text() -> str:
    meta = tomllib.loads(PYPROJECT.read_text(encoding="utf-8"))
    ver = meta["project"]["version"]
    nums = tuple(int(p) for p in ver.split("."))
    while len(nums) < 4:
        nums = (*nums, 0)

    return f"""# Автогенерировано scripts/make_version_file.py — не править руками.
VSVersionInfo(
  ffi=FixedFileInfo(
    filevers={nums!r},
    prodvers={nums!r},
    mask=0x3F,
    flags=0x0,
    OS=0x40004,
    fileType=0x1,
    subtype=0x0,
    date=(0, 0),
  ),
  kids=[
    StringFileInfo(
      [
        StringTable(
          '040904B0',
          [
            StringStruct('CompanyName', 'MINLITH'),
            StringStruct('FileDescription', 'MINLITH Modern — нормативный минералогический расчёт'),
            StringStruct('FileVersion', '{ver}.0'),
            StringStruct('ProductName', 'MINLITH Modern'),
            StringStruct('ProductVersion', '{ver}'),
            StringStruct('LegalCopyright', 'AGPL-3.0-only / коммерческая лицензия — ssdbd2094@gmail.com'),
            StringStruct('OriginalFilename', 'MINLITH.exe'),
          ],
        )
      ]
    ),
    VarFileInfo([VarStruct('Translation', [1033, 1200])]),
  ],
)"""


def main() -> None:
    text = build_version_text()
    if len(sys.argv) > 1:
        Path(sys.argv[1]).write_text(text, encoding="utf-8")
        print(f"OK: {sys.argv[1]}")
    else:
        print(text)


if __name__ == "__main__":
    main()

