#!/usr/bin/env python3
"""Статическая проверка перекрёстных ссылок в GDScript.

gdlint проверяет синтаксис, но не знает, что у автозагрузки нет метода
`Ui.row_tone()`. Этот скрипт собирает объявления из автозагрузок (Ui, Data,
State, Net) и ищет обращения к несуществующим членам во всём проекте.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "game"
AUTOLOADS = {
    "Ui": ROOT / "scripts/core/ui.gd",
    "Data": ROOT / "scripts/core/data.gd",
    "State": ROOT / "scripts/core/state.gd",
    "Net": ROOT / "scripts/core/net.gd",
    # не автозагрузка, а статический класс через class_name — проверяем так же
    "Anim": ROOT / "scripts/core/anim.gd",
}

FUNC_RE = re.compile(r"^(?:static )?func ([A-Za-z_][A-Za-z0-9_]*)", re.M)
CONST_RE = re.compile(r"^(?:const|var) ([A-Za-z_][A-Za-z0-9_]*)", re.M)
SIGNAL_RE = re.compile(r"^signal ([A-Za-z_][A-Za-z0-9_]*)", re.M)


def members(path: Path) -> set[str]:
    text = path.read_text(encoding="utf-8")
    names = set(FUNC_RE.findall(text))
    names |= set(CONST_RE.findall(text))
    names |= set(SIGNAL_RE.findall(text))
    return names


def main() -> int:
    table = {name: members(path) for name, path in AUTOLOADS.items()}
    problems: list[str] = []
    for path in sorted(ROOT.rglob("*.gd")):
        text = path.read_text(encoding="utf-8")
        for owner in table:
            for match in re.finditer(rf"\b{owner}\.([A-Za-z_][A-Za-z0-9_]*)", text):
                member = match.group(1)
                if member not in table[owner]:
                    line = text[: match.start()].count("\n") + 1
                    problems.append(
                        f"{path.relative_to(ROOT.parent)}:{line}: {owner}.{member} не объявлен"
                    )
    if problems:
        print("\n".join(problems))
        print(f"Failure: {len(problems)} неизвестных ссылок")
        return 1
    print("OK: неизвестных ссылок нет")
    return 0


if __name__ == "__main__":
    sys.exit(main())
