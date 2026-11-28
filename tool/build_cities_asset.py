#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Собирает assets/cities.tsv из дампов GeoNames или из готового TSV.

Срез: RU + UA.05 (ДНР) + UA.14 (ЛНР) + UA.11 (Крым) + UA.20 (Севастополь).
Внутригородские районы (PPLX) исключены, часовой пояс ДНР/ЛНР и строк
Севастополя с Europe/Kyiv переопределён на Europe/Moscow, пары
«название + регион» схлопнуты по максимальному населению.

Режимы:
  python3 tool/build_cities_asset.py --from-tsv [PATH]
  python3 tool/build_cities_asset.py --from-dumps DIR

DIR должен содержать cities1000.txt, alternateNamesV2.txt и
admin1CodesASCII.txt. Русские названия регионов берутся из
tool/regions_ru.tsv.
"""
import argparse
import difflib
import math
import re
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_TSV = ROOT / ".scratch" / "city-time-compare" / "cities_ru.tsv"
DEFAULT_OUTPUT = ROOT / "assets" / "cities.tsv"
REGIONS_TSV = ROOT / "tool" / "regions_ru.tsv"

UA_ADMIN1 = {"05", "14", "11", "20"}
# Правило пояса для спорных строк: в дампе у ДНР, ЛНР, Крыма и Севастополя
# Europe/Kyiv, фактическое время — московское. Оба режима сборки приводят
# строку к русскому названию региона и зовут override_time_zone.
MOSCOW_OVERRIDE_REGIONS = {
    "Донецкая Народная Республика",
    "Луганская Народная Республика",
}
KYIV_ZONE = "Europe/Kyiv"
MOSCOW_ZONE = "Europe/Moscow"
JUNK_ADMIN1 = {"", "00", "18", "JA"}
CYR = re.compile(r"[А-Яа-яЁё]")
COLUMNS = 9

# Правило выбора русского имени (перенесено из отчёта предыдущего прохода):
# не историческое, с кириллицей, isPreferredName, иначе лучшее сходство
# транслитерации с латинским названием.
TRANSLIT = {
    "а": "a", "б": "b", "в": "v", "г": "g", "д": "d", "е": "e", "ё": "e",
    "ж": "zh", "з": "z", "и": "i", "й": "y", "к": "k", "л": "l", "м": "m",
    "н": "n", "о": "o", "п": "p", "р": "r", "с": "s", "т": "t", "у": "u",
    "ф": "f", "х": "kh", "ц": "ts", "ч": "ch", "ш": "sh", "щ": "shch",
    "ъ": "", "ы": "y", "ь": "", "э": "e", "ю": "yu", "я": "ya",
}


def translit(text):
    out = []
    for char in text.lower():
        if char in TRANSLIT:
            out.append(TRANSLIT[char])
        elif char.isalnum():
            out.append(char)
    return "".join(out)


def normalized(text):
    return re.sub(r"[^a-z0-9]", "", translit(text) if CYR.search(text) else text.lower())


def similarity(name_ru, latin):
    a, b = normalized(name_ru), normalized(latin)
    if not a or not b:
        return 0.0
    return difflib.SequenceMatcher(None, a, b).ratio()


def clean_name(name):
    if name.startswith("г. "):
        name = name[3:]
    return name.replace("\u0301", "").replace("\u0300", "")


def in_scope(country, admin1):
    return country == "RU" or (country == "UA" and admin1 in UA_ADMIN1)


def override_time_zone(country, region, time_zone):
    """Пояс строки: ДНР, ЛНР и прочие строки с Europe/Kyiv получают Москву.

    Единое правило для обоих режимов сборки: `region` — русское название
    региона, поэтому режим `--from-tsv` и режим `--from-dumps` не расходятся.
    """
    if country == "UA" and region in MOSCOW_OVERRIDE_REGIONS:
        return MOSCOW_ZONE
    if time_zone == KYIV_ZONE:
        return MOSCOW_ZONE
    return time_zone


def load_regions():
    regions = {}
    with open(REGIONS_TSV, encoding="utf-8") as handle:
        for line in handle:
            columns = line.rstrip("\n").split("\t")
            if len(columns) < 3:
                continue
            regions[(columns[0], columns[1])] = columns[2]
    return regions


def collapse(rows):
    """Оставляет по одной записи на (name_ru, region) с максимальным населением."""
    rows.sort(key=lambda row: (-row["population"], row["name_ru"], row["id"]))
    seen = set()
    result = []
    for row in rows:
        key = (row["name_ru"], row["region"])
        if key in seen:
            continue
        seen.add(key)
        result.append(row)
    return result


def haversine_km(a, b):
    lat1, lon1, lat2, lon2 = map(
        math.radians, (a["latitude"], a["longitude"], b["latitude"], b["longitude"])
    )
    dlat, dlon = lat2 - lat1, lon2 - lon1
    h = math.sin(dlat / 2) ** 2 + math.cos(lat1) * math.cos(lat2) * math.sin(dlon / 2) ** 2
    return 2 * 6371.0 * math.asin(math.sqrt(h))


def dedupe(rows, radius_km=2.0):
    """Схлопывает одинаковые name_ru + регион в радиусе radius_km."""
    buckets = defaultdict(list)
    for row in rows:
        buckets[(row["name_ru"], row["region"])].append(row)
    kept, dropped = [], []
    for group in buckets.values():
        if len(group) == 1:
            kept.append(group[0])
            continue
        group.sort(key=lambda row: (-row["population"], row["name_latin"].lower().startswith("gorod ")))
        used = []
        for row in group:
            if any(haversine_km(row, other) <= radius_km for other in used):
                dropped.append(row)
            else:
                used.append(row)
                kept.append(row)
    return kept, dropped


def write_asset(rows, output):
    output.parent.mkdir(parents=True, exist_ok=True)
    with open(output, "w", encoding="utf-8", newline="") as handle:
        for row in rows:
            handle.write(
                "\t".join(
                    [
                        str(row["id"]),
                        row["name_ru"],
                        row["name_latin"],
                        row["country"],
                        row["region"],
                        f"{row['latitude']:.5f}",
                        f"{row['longitude']:.5f}",
                        str(row["population"]),
                        row["timezone"],
                    ]
                )
                + "\n"
            )


def validate(rows):
    problems = []
    for row in rows:
        if not row["name_ru"].strip():
            problems.append(f"пустое имя у {row['id']}")
        if not row["timezone"].strip():
            problems.append(f"пустой пояс у {row['id']}")
        if row["timezone"] == KYIV_ZONE:
            problems.append(f"{KYIV_ZONE} у {row['id']}")
        if "\t" in row["name_ru"] or "\n" in row["name_ru"]:
            problems.append(f"табуляция в имени у {row['id']}")
    if problems:
        raise SystemExit("Ассет не прошёл проверку:\n  " + "\n  ".join(problems[:20]))


def from_tsv(path):
    rows = []
    with open(path, encoding="utf-8") as handle:
        for number, line in enumerate(handle, 1):
            line = line.rstrip("\n")
            if not line:
                continue
            columns = line.split("\t")
            if len(columns) != COLUMNS:
                raise SystemExit(f"{path}:{number}: ожидалось {COLUMNS} колонок, получено {len(columns)}")
            rows.append(
                {
                    "id": int(columns[0]),
                    "name_ru": columns[1],
                    "name_latin": columns[2],
                    "country": columns[3],
                    "region": columns[4],
                    "latitude": float(columns[5]),
                    "longitude": float(columns[6]),
                    "population": int(columns[7]),
                    "timezone": columns[8],
                }
            )
    for row in rows:
        row["timezone"] = override_time_zone(
            row["country"], row["region"], row["timezone"]
        )
    return rows


def read_cities(path):
    rows = []
    with open(path, encoding="utf-8") as handle:
        for line in handle:
            columns = line.rstrip("\n").split("\t")
            if len(columns) < 19:
                continue
            country, admin1 = columns[8], columns[10]
            if not in_scope(country, admin1) or admin1 in JUNK_ADMIN1:
                continue
            if columns[7] == "PPLX":
                continue
            rows.append(
                {
                    "id": int(columns[0]),
                    "name_latin": columns[1],
                    "ascii": columns[2],
                    "latitude": float(columns[4]),
                    "longitude": float(columns[5]),
                    "country": country,
                    "admin1": admin1,
                    "population": int(columns[14]) if columns[14] else 0,
                    "timezone": columns[17],
                }
            )
    return rows


def read_alternate_names(path, ids):
    by_id = defaultdict(list)
    with open(path, encoding="utf-8") as handle:
        for line in handle:
            if "\tru\t" not in line:
                continue
            columns = line.rstrip("\n").split("\t")
            if len(columns) < 10 or columns[2] != "ru" or columns[1] not in ids:
                continue
            by_id[columns[1]].append(
                {
                    "name": columns[3],
                    "preferred": columns[4] == "1",
                    "short": columns[5] == "1",
                    "historic": columns[7] == "1",
                }
            )
    return by_id


def pick_name(candidates, latin):
    if not candidates:
        return ""
    live = [candidate for candidate in candidates if not candidate["historic"]]
    if not live:
        live = list(candidates)
    cyrillic = [candidate for candidate in live if CYR.search(candidate["name"])]
    if cyrillic:
        live = cyrillic

    def key(candidate):
        return (
            not candidate["short"],
            -similarity(candidate["name"], latin),
            len(candidate["name"]),
            candidate["name"],
        )

    preferred = [candidate for candidate in live if candidate["preferred"]]
    chosen = sorted(preferred, key=key)[0] if preferred else sorted(live, key=key)[0]
    return clean_name(chosen["name"])


def from_dumps(directory):
    directory = Path(directory)
    cities_path = directory / "cities1000.txt"
    alts_path = directory / "alternateNamesV2.txt"
    admin1_path = directory / "admin1CodesASCII.txt"
    for path in (cities_path, alts_path, admin1_path):
        if not path.exists():
            raise SystemExit(f"нет файла {path}")

    regions = load_regions()
    known_codes = set()
    with open(admin1_path, encoding="utf-8") as handle:
        for line in handle:
            code = line.split("\t", 1)[0]
            known_codes.add(code)

    rows = read_cities(cities_path)
    print(f"городов в срезе без PPLX: {len(rows)}", file=sys.stderr)
    names = read_alternate_names(alts_path, {str(row["id"]) for row in rows})
    print(f"из них с русскими названиями: {len(names)}", file=sys.stderr)

    prepared = []
    missing_regions = set()
    for row in rows:
        name_ru = pick_name(names.get(str(row["id"]), []), row["ascii"])
        if not name_ru or not CYR.search(name_ru):
            continue
        key = (row["country"], row["admin1"])
        region = regions.get(key)
        if region is None or key[0] + "." + key[1] not in known_codes:
            missing_regions.add(f"{key[0]}.{key[1]}")
            continue
        time_zone = override_time_zone(row["country"], region, row["timezone"])
        if not time_zone:
            continue
        row.update(name_ru=name_ru, region=region, timezone=time_zone)
        prepared.append(row)
    if missing_regions:
        raise SystemExit("нет русского названия региона: " + ", ".join(sorted(missing_regions)))
    print(f"после фильтра имён и регионов: {len(prepared)}", file=sys.stderr)

    kept, dropped = dedupe(prepared)
    print(f"схлопнуто близких дублей: {len(dropped)}", file=sys.stderr)
    return kept


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--from-tsv",
        nargs="?",
        const=str(DEFAULT_TSV),
        metavar="PATH",
        help=f"взять готовый TSV (по умолчанию {DEFAULT_TSV})",
    )
    parser.add_argument(
        "--from-dumps",
        metavar="DIR",
        help="собрать из cities1000.txt, alternateNamesV2.txt, admin1CodesASCII.txt",
    )
    parser.add_argument("--output", default=str(DEFAULT_OUTPUT), help="куда писать ассет")
    args = parser.parse_args()

    if args.from_dumps:
        rows = from_dumps(args.from_dumps)
    else:
        rows = from_tsv(args.from_tsv or DEFAULT_TSV)

    rows = collapse(rows)
    validate(rows)
    write_asset(rows, Path(args.output))
    print(f"записано строк: {len(rows)} → {args.output}", file=sys.stderr)


if __name__ == "__main__":
    main()
