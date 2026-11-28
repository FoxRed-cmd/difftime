# Города РФ + Крым/Севастополь/ДНР/ЛНР: измерения по дампам GeoNames

Data snapshot: **2026-11-28 02:57 UTC** (`download.geonames.org`, `Last-Modified` on all dumps);
newest row modification date in the scope: **2026-11-26**. Everything below is measured, not estimated.
Scratch: `/tmp/opencode/cities-ru2/`.

**Scope:** `country == RU` **or** (`country == UA` and `admin1 ∈ {05 Donetsk, 14 Luhansk, 11 Crimea, 20 Sevastopol}`).
**Name rule** (reused verbatim from the previous run's `pick.py`): drop `isHistoric=1` (fall back only if nothing
else), drop candidates without Cyrillic, prefer `isPreferredName=1`, otherwise the candidate whose
Cyrillic→Latin transliteration has the highest `difflib` similarity to the GeoNames `ascii` name; ties:
non-short, then shorter, then lexical. Strip `г. ` and combining accents. 36 `ru` alternates in the dumps are
Latin transliterations (`Bol’shaya Vergunka`); every one of them lacks a Cyrillic sibling, so the "strict"
coverage metric (≥1 live Cyrillic `ru` name) drops them and **0 assets contain a non-Cyrillic `name_ru`**.

---

## TL;DR

| cut | rows | raw | gzip -9 | verdict |
|---|---:|---:|---:|---|
| `cities15000` | 1 048 | 122 KB | 37.1 KB | too coarse (no Magas, no 5–15k towns) |
| `cities5000` | 2 777 | 325 KB | 96.0 KB | good compact picker |
| **`cities1000`** | **5 423** | **631 KB** | **184.7 KB** | **recommended** — all towns ≥1k + district seats, 87/87 regions |
| `cities500` | 6 096 | 710 KB | 207.0 KB | max without quality loss; +673 villages |
| full dump, `pop>0` | 8 063 | 937 KB | 268.3 KB | compromise if villages are a hard requirement |
| full dump, place-like | 167 634 | 18.8 MB | 3.80 MB | **unusable**: 95 % have pop=0, 29 % of rows share an identical subtitle |

The "all populated places" wording is the trap: GeoNames' full dump has **207 618** class-P rows in this
scope, of which **167 634** survive every quality filter — but **159 571 of them have population 0** and
**48 229 rows produce only 16 801 distinct "Город · Регион" labels**. A user cannot pick between 407
different Александровка. `cities1000` is the deepest cut that still behaves like a searchable city list.

---

## 1. Rows per dump level (scope, all rows)

Cells are `rows (PPLX)`. PPLX = inside-city districts, not cities.

| level | RU | UA.05 | UA.14 | UA.11 | UA.20 | total | PPLX | non-PPLX |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `cities15000` | 1 108 (122) | 58 (27) | 29 (6) | 14 (1) | 3 (1) | 1 212 | 157 | 1 055 |
| `cities5000` | 2 759 (145) | 121 (45) | 64 (8) | 44 (2) | 7 (4) | 2 995 | 204 | 2 791 |
| `cities1000` | 4 934 (164) | 261 (61) | 154 (13) | 360 (6) | 17 (4) | 5 726 | 248 | 5 478 |
| `cities500` | 5 325 (167) | 384 (67) | 191 (13) | 497 (6) | 29 (4) | 6 426 | 257 | 6 169 |

PPLX is concentrated in the big cities: at `cities15000`, 117 of the 122 RU PPLX rows are in Moscow (78),
St Petersburg (21), Leningrad oblast (10) and Moscow oblast (8); Donetsk contributes 27. Without the PPLX
filter the top of the list is Калининский (504 641), Красноармейский (337 091), Марьино (243 000) —
city districts, not cities.

At the deepest level the four UA regions contribute 1 101 rows (17 %); Crimea alone is 497.

## 2. Full dump (`allCountries.zip`), feature class P, same scope

**207 618 rows total**: RU 203 266 · UA.05 1 805 · UA.14 1 376 · UA.11 1 101 · UA.20 70.

| fcode | total | RU | UA.05 | UA.14 | UA.11 | UA.20 | meaning |
|---|---:|---:|---:|---:|---:|---:|---|
| PPL | 190 697 | 187 054 | 1 540 | 1 297 | 771 | 35 | populated place |
| PPLQ | 10 798 | 10 770 | 9 | 4 | 14 | 1 | **abandoned** |
| PPLX | 3 267 | 2 954 | 195 | 43 | 49 | 26 | **city district** |
| PPLA2 | 1 841 | 1 810 | 7 | 7 | 17 | 0 | 2nd-order seat |
| PPLA3 | 351 | 28 | 49 | 23 | 244 | 7 | 3rd-order seat |
| PPLH | 309 | 302 | 1 | 1 | 5 | 0 | historical place |
| PPLS | 164 | 164 | 0 | 0 | 0 | 0 | **populated places (group)** |
| PPLA | 83 | 80 | 1 | 1 | 0 | 1 | 1st-order seat |
| PPLL | 47 | 46 | 0 | 0 | 1 | 0 | populated locality (small group of dwellings) |
| PPLW | 37 | 34 | 3 | 0 | 0 | 0 | **destroyed** |
| PPLF | 19 | 19 | 0 | 0 | 0 | 0 | farm village |
| PPLA4 | 2 | 2 | 0 | 0 | 0 | 0 | 4th-order seat |
| PPLR | 2 | 2 | 0 | 0 | 0 | 0 | religious place |
| PPLC | 1 | 1 | 0 | 0 | 0 | 0 | capital |

`PPLL` is **not** "village": GeoNames defines it as *"an area similar to a locality but with a small group of
dwellings or other buildings"*. Villages are plain `PPL`. `PPLS` is a group of populated places (not "farms"),
`PPLF` is a farm village, `PPLR` a religious settlement. So the suggested drop list PPLX/PPLQ/PPLW/PPLS is
correct, but PPLL is merely an odd locality type (47 rows) — not a village dump.

**Place-like set** (`PPL, PPLA, PPLA2, PPLA3, PPLA4, PPLC, PPLG, PPLH`) = **193 284 rows**
(RU 189 277 · UA.05 1 598 · UA.14 1 329 · UA.11 1 037 · UA.20 43).
Dropped by that definition: PPLX 3 267 + PPLQ 10 798 + PPLS 164 + PPLW 37 = **14 266** rows.
Adding the borderline codes PPLL/PPLF/PPLR would add 68 rows.

Of the 193 284 place-like rows, **168 049 have a Cyrillic `ru` name** (168 015 live/non-historic, 34 only
historic; 25 235 are nameless or Latin-only). After dropping 153 junk-admin1 rows (30 had a name) and 385
same-place duplicates, **167 634** remain. Only **8 211** place-like rows have `population > 0`; **185 073**
have 0.

## 3. Russian-name coverage (`alternateNamesV2`, `ru`, non-historic, Cyrillic)

| level | RU | UA.05 | UA.14 | UA.11 | UA.20 | scope total |
|---|---:|---:|---:|---:|---:|---:|
| `cities15000` | 1 101/1 108 · 99.37 % | 48/58 · 82.76 % | 24/29 · 82.76 % | 14/14 · 100 % | 3/3 · 100 % | **1 190/1 212 · 98.18 %** |
| `cities5000` | 2 744/2 759 · 99.46 % | 104/121 · 85.95 % | 57/64 · 89.06 % | 43/44 · 97.73 % | 7/7 · 100 % | **2 955/2 995 · 98.66 %** |
| `cities1000` | 4 899/4 934 · 99.29 % | 230/261 · 88.12 % | 138/154 · 89.61 % | 355/360 · 98.61 % | 17/17 · 100 % | **5 639/5 726 · 98.48 %** |
| `cities500` | 5 282/5 325 · 99.19 % | 348/384 · 90.62 % | 172/191 · 90.05 % | 490/497 · 98.59 % | 28/29 · 96.55 % | **6 320/6 426 · 98.35 %** |
| full place-like | 164 231/189 277 · 86.77 % | 1 481/1 598 · 92.68 % | 1 246/1 329 · 93.75 % | 1 016/1 037 · 97.97 % | 41/43 · 95.35 % | **168 015/193 284 · 86.93 %** |

Coverage for the new regions is consistently ~7–11 pp worse than RU: a large share of those rows only have
Ukrainian names and no `ru` alternate. This is a hard ceiling on the deep cuts.

**Asset gate vs coverage metric.** The table above is intentionally strict (live + Cyrillic). A handful of
rows have *only* a historic `ru` name: 6 / 11 / 13 / 14 rows at the four levels and 34 in the full place-like
set — Рошаль, Петродворец, Свердловск (Довжанск), Мирноград, Красный Луч. They are real towns, so the assets
keep them under that historic name; the coverage table still counts them as uncovered. Every other row without
a live Cyrillic name either has no `ru` name at all or only a Latin transliteration, and is excluded.

## 4. Asset sizes (9 columns, PPLX dropped, Cyrillic `ru`, dedupe ≤2 km)

Columns: `geonameid, name_ru, name_latin, country, admin1_ru, lat, lon, population, timezone`.
UTF-8, LF, no header, sorted by population desc. `gzip -9 -n`.

| cut | rows | raw B | gzip -9 B | dedupe dropped |
|---|---:|---:|---:|---:|
| `cities15000` | 1 048 | 122 452 | 37 103 | 2 |
| `cities5000` | 2 777 | 324 524 | 95 990 | 2 |
| **`cities1000`** | **5 423** | **631 250** | **184 740** | 5 |
| `cities500` | 6 096 | 710 111 | 207 004 | 5 |
| full place-like | 167 634 | 18 827 236 | 3 800 860 | 385 |
| full place-like, `pop>0` | 8 063 | 936 990 | 268 260 | 5 |
| full place-like, `pop≥500` | 5 970 | 695 412 | 202 805 | 5 |
| full place-like, `pop≥1000` | 5 231 | 609 403 | 178 674 | 5 |

Population profile of the emitted row sets:

| cut | 0 | 1–499 | 500–999 | 1k–15k | 15k–100k | ≥100k |
|---|---:|---:|---:|---:|---:|---:|
| `cities15000` | 0 | 0 | 0 | 0 | 866 | 182 |
| `cities5000` | 0 | 0 | 0 | 1 728 | 867 | 182 |
| `cities1000` | 137 | 5 | 67 | 4 165 | 867 | 182 |
| `cities500` | 139 | 5 | 716 | 4 187 | 867 | 182 |
| full place-like | 159 571 | 2 093 | 739 | 4 183 | 866 | 182 |

All cuts keep the same **182** places ≥100 000. The 161 538 rows that separate `cities500` (6 096) from the
full dump are overwhelmingly **159 432 places with unknown population** and **2 088 places of 1–499 people**.

## 5. Ambiguous Russian names (search list, after PPLX + Cyrillic-`ru`)

| cut | distinct `name_ru` mapping to >1 row | rows involved | worst name |
|---|---:|---:|---|
| `cities15000` | 16 | 34 | Заречный / Кировск ×3 |
| `cities5000` | 115 | 270 | Октябрьский ×7 |
| `cities1000` | 350 | 900 | Октябрьский / Первомайское ×10 |
| `cities500` | 405 | 1 068 | Первомайское ×12 |
| full place-like | 17 792 | 95 291 (57 %) | Александровка ×407 |

Top-15 at `cities1000` (the recommended cut) — region is what the subtitle adds, so cross-region names are fine,
same-region names are the problem:

| name | rows | regions |
|---|---:|---|
| Октябрьский | 10 | Архангельская, Белгородская, Владимирская, Волгоградская, Московская, Пермский край, Башкортостан, Рязанская, Хабаровский край |
| Первомайское | 10 | Алтайский край, **ДНР**, Карачаево-Черкесия, **Крым**, Ленинградская, Дагестан, Томская |
| Каменка | 8 | Архангельская, Воронежская, Ивановская, Кабардино-Балкария, Ленинградская, Пензенская, Приморский край |
| Михайловка | 8 | Волгоградская, Иркутская, **Крым**, Курская, **ЛНР**, Приморский край, Башкортостан |
| Первомайский | 8 | Алтайский, Забайкальский, Кировская, Московская, Нижегородская, Оренбургская, Тамбовская, Челябинская |
| Красный Яр | 7 | Алтайский, Астраханская, Волгоградская, Омская, Самарская, Саратовская, Томская |
| Покровское | 7 | **ДНР, ЛНР**, Орловская, Псковская, Дагестан, Ростовская, Свердловская |
| Алексеевка | 6 | Белгородская, **Крым**, Башкортостан, Самарская, Саратовская |
| Донское | 6 | **ДНР**, Калининградская, **Крым**, Липецкая, Ставропольский край, Тамбовская |
| Ивановка | 6 | Амурская, Брянская, **Крым, ЛНР**, Приморский край |
| Мирный | 6 | Архангельская, Кировская, **Крым**, Якутия, Самарская, Ульяновская |
| Николаевка | 6 | Алтайский, **ДНР**, ЕАО, **Крым**, Мордовия, Ульяновская |
| Солнечный | 6 | Красноярский, Якутия, **Севастополь**, Хабаровский, ХМАО |
| Троицкое | 6 | Алтайский, **ЛНР**, Калмыкия, Северная Осетия, Сахалинская, Хабаровский |
| Богородское | 5 | Ивановская, Кировская, Московская, Хабаровский |

At `cities15000` the top list is the familiar one: Заречный ×3 (Пензенская/Свердловская), Кировск ×3
(ЛНР/Ленинградская/Мурманская), Белогорск (Амурская/Крым), Донецк (**ДНР**/Ростовская), Киров
(Калужская/Кировская), Мирный (Архангельская/Якутия), Россошь, Лесной, Дзержинский и т. д.
Full top-15 lists for every cut are in `ambiguous_names.md`.

Full place-like top names (in the shipped asset): Александровка 407, Ивановка 369, Михайловка 316,
Николаевка 292, Каменка 286, Первомайский 260, Никольское 252, Сосновка 240, Алексеевка 227, Берёзовка 219.

## 6. Timezones

33 distinct zone names in the whole scope; **all 33 exist in `timezone 0.11.2` / tzdata 2026e**, and
`latest_all` reports exactly **598 zones** as expected. Nothing in the scope is missing from the database.

Offsets measured in the real Dart runtime (`latest_all`), minutes:

| zone | Jan 2026 | Jul 2026 | DST transitions 2026–2050 |
|---|---:|---:|---:|
| Europe/Moscow | +180 (+03:00) | +180 | 0 |
| Europe/Simferopol | +180 (+03:00) | +180 | 0 |
| Europe/Kyiv | +120 (+02:00) | +180 (+03:00) | 24 |

Dump tagging, full dump:

| region | zone | rows |
|---|---|---:|
| UA.05 | Europe/Kyiv | **1 805 / 1 805** |
| UA.14 | Europe/Kyiv | **1 372** |
| UA.14 | Europe/Moscow | 4 |
| UA.11 | Europe/Simferopol | **1 101 / 1 101** |
| UA.20 | Europe/Simferopol | 59 |
| UA.20 | **Europe/Kyiv** | **11** |

* **Confirmed:** Donetsk and Luhansk oblasts are tagged `Europe/Kyiv` — **3 177 rows**, all of them.
  That zone is +02:00 in winter, so a Donetsk user would see the wrong hour for half the year.
  The de-facto zone for the Russia-administered territory is **Europe/Moscow, +03:00, no DST**
  (identical rules to Simferopol). Override list: `ua_kyiv_override.tsv`, **3 188 rows**
  (3 177 + the 11 Sevastopol rows tagged Kyiv).
* **UA.11 Crimea:** `Europe/Simferopol` for all 1 101 rows — correct, +03:00 fixed. Simferopol is a distinct
  zone name but has exactly the same rules as Moscow in 2026e; either name yields +03:00 year-round.
* **UA.20 Sevastopol:** 59 rows Simferopol (correct), **11 rows Kyiv** (wrong by 1 h in winter; must be
  overridden too — easy to miss if you only patch UA.05/14).
* Per dump level, rows needing the Kyiv→Moscow fix: `cities15000` 87 · `cities5000` 185 · `cities1000` 415 ·
  `cities500` 575 (+2 Sevastopol rows at each of the last three).
* Additional dump defects: **314 RU rows have an empty timezone** (all `population=0`, none in `cities*`),
  and 23 place-like RU rows carry a foreign zone (15 `Europe/Kyiv`, 5 `Europe/Minsk`, one each
  `Asia/Shanghai`, `Asia/Tashkent`, `Europe/Riga`, `Europe/Simferopol`). Filled/dropped in the full asset via
  the modal zone of the admin1; the `cities*` cuts are unaffected.

## 7. The two candidate assets

### (a) `cities1000`-level scope asset — recommended

`/tmp/opencode/cities-ru2/asset_cities1000.tsv`

* rows **5 423**, raw **631 250 B**, gzip -9 **184 740 B**
* sha256 `01a8e1e12b2bee9f6bf8399b79419f02a1aef879062911e85c1bf6b2746fcaa8`
* 87/87 regions present; 182 places ≥100k; 137 rows with population 0 (district seats);
  351 Crimean + 190 Donetsk + 131 Luhansk rows; 13 rows use an only-historic Russian name
  (Красный Луч, Свердловск, Мирноград, Петродворец…)

```
524901	Москва	Moscow	RU	Москва	55.75204	37.61781	10381222	Europe/Moscow
498817	Санкт-Петербург	Saint Petersburg	RU	Санкт-Петербург	59.93863	30.31413	5351935	Europe/Moscow
1496747	Новосибирск	Novosibirsk	RU	Новосибирская область	55.02259	82.93175	1612833	Asia/Novosibirsk
1486209	Екатеринбург	Yekaterinburg	RU	Свердловская область	56.85733	60.61529	1495066	Asia/Yekaterinburg
520555	Нижний Новгород	Nizhniy Novgorod	RU	Нижегородская область	56.32867	44.00205	1259013	Europe/Moscow
551487	Казань	Kazan	RU	Республика Татарстан	55.78874	49.12214	1243500	Europe/Moscow
1508291	Челябинск	Chelyabinsk	RU	Челябинская область	55.16110	61.42877	1202371	Asia/Yekaterinburg
1496153	Омск	Omsk	RU	Омская область	54.99244	73.36859	1172070	Asia/Omsk
499099	Самара	Samara	RU	Самарская область	53.20767	50.13553	1163399	Europe/Samara
501175	Ростов-на-Дону	Rostov-on-Don	RU	Ростовская область	47.21997	39.70769	1130305	Europe/Moscow
```

### (b) "place-like full dump" scope asset

`/tmp/opencode/cities-ru2/asset_placelike.tsv`

* rows **167 634**, raw **18 827 236 B**, gzip -9 **3 800 860 B**
* sha256 `67fc74fb24e7335b5c6849cafbdfc22d38c3bd9fa0696ecc82d61c7e509aafa4`
* 87/87 regions; 182 places ≥100k; **159 571 rows with population 0**; multiple villages share names.

```
524901	Москва	Moscow	RU	Москва	55.75204	37.61781	10381222	Europe/Moscow
498817	Санкт-Петербург	Saint Petersburg	RU	Санкт-Петербург	59.93863	30.31413	5351935	Europe/Moscow
1496747	Новосибирск	Novosibirsk	RU	Новосибирская область	55.02259	82.93175	1612833	Asia/Novosibirsk
1486209	Екатеринбург	Yekaterinburg	RU	Свердловская область	56.85733	60.61529	1495066	Asia/Yekaterinburg
520555	Нижний Новгород	Nizhniy Novgorod	RU	Нижегородская область	56.32867	44.00205	1259013	Europe/Moscow
551487	Казань	Kazan	RU	Республика Татарстан	55.78874	49.12214	1243500	Europe/Moscow
1508291	Челябинск	Chelyabinsk	RU	Челябинская область	55.16110	61.42877	1202371	Asia/Yekaterinburg
1496153	Омск	Omsk	RU	Омская область	54.99244	73.36859	1172070	Asia/Omsk
499099	Самара	Samara	RU	Самарская область	53.20767	50.13553	1163399	Europe/Samara
501175	Ростов-на-Дону	Rostov-on-Don	RU	Ростовская область	47.21997	39.70769	1130305	Europe/Moscow
```

The first 10 lines are identical because both are sorted by population; the difference starts at ~rank 5 400.

### `regions_ru.tsv`

87 rows, `country<TAB>admin1<TAB>region_ru`, no header. Key on `(country, admin1)` — bare codes collide
(`RU.05` Амурская vs `UA.05` ДНР). Abridged:

```
RU	01	Республика Адыгея
RU	03	Республика Алтай
RU	04	Алтайский край
RU	05	Амурская область
...
UA	05	Донецкая Народная Республика
UA	11	Республика Крым
UA	14	Луганская Народная Республика
UA	20	Севастополь
```

## 8. Product sanity checks

| cut | pop=0 | PPLQ/PPLW/PPLS | non-Cyrillic `name_ru` | identical subtitle keys / rows |
|---|---:|---:|---:|---|
| `cities15000` | 0 | 1 | 0 | 3 / 6 |
| `cities5000` | 0 | 2 | 0 | 11 / 22 |
| **`cities1000`** | **137** | **4** | **0** | **75 / 152** |
| `cities500` | 139 | 6 | 0 | 108 / 223 |
| full place-like | 159 571 | 0 | 0 | 16 801 / 48 229 |
| full, `pop>0` | 0 | 0 | 0 | 249 / 552 |
| full, `pop≥500` | 0 | 0 | 0 | 89 / 184 |

1. **Population 0** at `cities1000` is 137 rows in the shipped file — district seats whose population GeoNames
   does not know. No row has an empty population field; `0` is the dump's "unknown". They sort to the bottom;
   do not render "0 чел." in the subtitle.
2. **PPLQ/PPLW/PPLS** that would look bad: at `cities1000` only 4 PPLQ remain (Аннино 30 000, Кривянская
   10 203, Каз 4 854, Гапцах 3 501) — all four are actually inhabited, so **filtering PPLQ blindly would
   delete real places**. The genuinely abandoned Magadan settlements (Спорное 854, Карамкен 691) only appear
   at `cities500`. The full-dump "place-like" definition already excludes PPLQ/PPLW/PPLS entirely; unfiltered
   they would add 10 999 rows.
3. **Non-Cyrillic names:** 36 such strings come out of the picker when a `ru` tag contains only a Latin
   transliteration; all 36 have no Cyrillic sibling and are excluded by the Cyrillic filter ⇒ **0 in every
   asset** (verified by regex on the files).
4. **Identical subtitles:** at `cities1000`, 152 rows collapse into 75 duplicate labels — 2.8 % of the list.
   `admin2` cannot save it: only 67 of those 152 rows have an `admin2`, and only 28 of the 75 groups are
   fully separable by it. At `cities15000` the three collisions are Заречный (Пензенская), Россошь
   (Воронежская) and Лесной (Свердловская) — genuinely different places, one of them with a known coordinate
   bug (GeoNames 6853140, pop 55 100 at 57.62/63.08).
5. Three federal cities render as "Москва · Москва", "Санкт-Петербург · Санкт-Петербург",
   "Севастополь · Севастополь" (3 rows in every cut) — special-case the subtitle.
6. **ё**: 107 names in `cities1000` contain `ё` (126 at `cities500`, 30 at `cities15000`, 6 966 in the full
   asset). Search must fold `ё → е`, otherwise "Киселевск"/"Королев" find nothing.
7. **Dedupe correction vs the previous run:** the old key `(name_ru, admin1, tz)` collapsed 5 rows, but
   Заречный, Россошь and Лесной are different settlements 90–300 km apart. The current rule (same name,
   same admin1, ≤2 km) drops only true duplicates: Дзержинский (two records 1.2 km apart), the
   zero-population duplicate records of Печора and Озёрск, and a second Быково record 1.7 km from the
   10 700-person one. Those three pairs remain as legitimate same-name places and are counted in the
   75 duplicate subtitles.

## 9. Recommendation

**Ship `asset_cities1000.tsv`: 5 423 rows, 184.7 KB gzip, 87/87 regions.** It contains every town ≥1 000,
every district seat, all 182 cities ≥100 k, Магас, and 351 Crimean + 190 Donetsk + 131 Luhansk rows.
Its defects are countable and fixable: 137 zero-population seats (hide the number), 75 duplicate labels
(add a raion or coordinates for those 75, not for the whole list), 3 federal-city self-references.

If "the user must be able to find their village" is a hard product requirement, the farthest defensible step
is **`cities500`** (6 096 rows, 207.0 KB) — +673 settlements, still only 108 duplicate labels. Beyond that the
data degrades non-linearly:

* `full place-like` is **31× the rows for 20× the bytes**, but 95 % of the rows have population 0, 57 % share
  a name with another row, and 48 229 rows render as 16 801 distinct labels. That is not a picker, it is a
  gazetteer dump.
* `full pop>0` (8 063 rows, 268 KB) is the only middle ground worth considering; it adds the 2 088 places of
  1–499 people that `cities500` misses, at the cost of 249 duplicate labels and places with population 5.

**Do not use `cities15000`**: it lacks Магас (8 771) and 1 728 towns of 5–15 k, and users do search for those.

## 10. Warnings for the deepest cuts

* **Population is mostly unknown**, not zero: 159 571 of 167 634 rows. Sorting by population turns 95 % of the
  list into arbitrary order; you cannot present the full dump as a ranked search result.
* **Name collisions are the norm**: Александровка appears 407 times, Ивановка 369, Михайловка 316. "Город ·
  Регион" is not a unique key; it needs raion/coordinates for 16 801 keys (48 229 rows).
* **`ru` coverage drops to 86.9 %** in the full dump (vs 98.4 % at `cities1000`); 25 235 place-like rows have
  no Cyrillic Russian name at all and would be unsearchable in a Russian-only UI.
* **UA.05/14 are all `Europe/Kyiv`** — 3 177 rows; without the +03:00 override the winter time is off by an
  hour. Don't forget the 11 Sevastopol rows also tagged Kyiv.
* **PPLQ is semantically unreliable**: it marks both truly abandoned Soviet towns (Карамкен, Спорное) and
  living villages (Кривянская 10 k, Гапцах 3.5 k). Filter by population/coordinates, not by code alone.
* **Junk admin1 codes** exist in the full dump: `""` (113 rows), `00` (43), `JA` (21), `18` (1) — all
  population 0. They yield a blank region subtitle; drop them (done in the full asset).
* Georgia/Ukraine/Azerbaijan border villages appear under `RU` with a foreign zone (23 place-like rows).
  All are population 0; harmless at `cities*`, but they would show another country's time in the full asset.
* Population values are last census/estimate (2010–2021 in places); good enough for ordering, not for display
  as current.

## 11. Artefacts in `/tmp/opencode/cities-ru2/`

| file | what |
|---|---|
| `asset_cities15000.tsv`, `asset_cities5000.tsv`, `asset_cities1000.tsv`, `asset_cities500.tsv` | the four dump-level cuts |
| `asset_placelike.tsv` | full-dump place-like cut (167 634) |
| `asset_placelike_pop_gt_0.tsv`, `_pop_ge_500.tsv`, `_pop_ge_1000.tsv` | derived full-dump cuts |
| `regions_ru.tsv` | 87 admin1 → Russian region names |
| `ua_kyiv_override.tsv` | 3 188 rows: dump zone vs corrected zone |
| `ambiguous_names.md` | top-15 same-name collisions for every cut |
| `zones.txt` | 33 zone names found in the scope |
| `REPORT.md` | this report |
| `core.py`, `build_levels.py`, `step1_counts.py`, `step_full.py`, `step_tz_regions.py`, `final_stats.py` | reproducible pipeline |
| `counts.json`, `asset_stats_levels.json`, `asset_stats_placelike.json`, `final_stats.json` | machine-readable numbers |
| `tzcheck/` | Dart project that verified the 598 zones and offsets against `timezone 0.11.2` |
