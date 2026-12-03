#!/usr/bin/env python3
"""Генератор исторических сценариев (игровые реконструкции эпизодов).

Что взято из источников: событие, дата/период, участие формирований (см. docs/PLACES.md и data/brigades/brigades.json).
Что условно (и так указано в описании каждого сценария): карта (схематичная компоновка из типов местности ТЗ, не топографическая
копия), положение объектов, состав и численность сил, техника. Исход боя не задан историей: победа определяется условиями сценария.
Запуск из корня проекта: python3 tools/gen_scenarios.py
"""
import json, os

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
DISCLAIMER = ("Игровая реконструкция: карта схематична (не топографическая копия), положение объектов, состав и численность сил, "
              "техника — условные. Исход боя не предопределён историей.")


def road(pts, w): return {"type": "road", "points": pts, "width": w}
def forest(x, y, w, h): return {"type": "forest", "rect": [x, y, w, h]}
def water(x, y, w, h): return {"type": "water", "rect": [x, y, w, h]}
def town(x, y, w=100, h=100, style="mixed"): return {"type": "town", "rect": [x, y, w, h], "style": style}
def building(x, y, w, h, kind, hp=0):
    b = {"type": "building", "rect": [x, y, w, h], "kind": kind}
    if hp: b["hp"] = hp
    return b
def obj(i, name, pos, r, owner, t=12): return {"id": i, "name": name, "pos": pos, "radius": r, "owner": owner, "capture_time": t}
def grp(t, pos, n, f): return {"type": t, "pos": pos, "count": n, "formation": f}


def scenario(sid, name, date_label, desc, size, features, objectives, sides, limit=900, bg="#4b6b3a"):
    return {"id": sid, "name": name, "kind": "historical", "date_label": date_label, "description": desc + " " + DISCLAIMER,
            "time_limit": limit, "map": {"size": size, "background": bg, "features": features}, "objectives": objectives, "sides": sides}


def side(fid, role, playable, home, aggr, forms, units, wins, timeout):
    return {"faction": fid, "role": role, "playable": playable, "home": home, "ai": {"aggression": aggr, "think_interval": 1.0},
            "win_conditions": wins, "timeout_result": timeout, "formations": forms, "units": units}


# ---------------------------------------------------------------- Славянск, 5 июля 2014
def sloviansk():
    f = [road([[0, 1000], [3200, 1000]], 36), road([[1700, 0], [1700, 2000]], 28),
         road([[1300, 700], [2200, 700]], 20), road([[1300, 1320], [2200, 1320]], 20),
         forest(150, 250, 520, 380), forest(250, 1450, 620, 340), forest(2350, 180, 520, 300), forest(2300, 1500, 480, 300),
         water(2560, 0, 120, 960), water(2560, 1040, 120, 960)]
    for x in (1360, 1470, 1580):
        for y in (760, 860):
            f.append(town(x, y, style="urban"))
    for x in (1820, 1930, 2040):
        for y in (760, 860):
            f.append(town(x, y, style="mixed"))
    for x in (1360, 1470, 1580, 1820, 1930, 2040):
        for y in (1040, 1150):
            f.append(town(x, y, style="village" if x < 1700 else "urban"))
    o = [obj("obj_cp5", "5-й блокпост (условное положение)", [700, 1000], 140, "dpr_groups"),
         obj("obj_center", "Центр города", [1700, 1000], 170, "dpr_groups"),
         obj("obj_east", "Восточный выезд (условно)", [2450, 1000], 140, "dpr_groups")]
    ua_forms = [{"id": "f25", "name": "25 ОПДБр (игровая группа)", "brigade_id": "ua_25_ovdbr"},
                {"id": "f95", "name": "95 ОДШБр (игровая группа)", "brigade_id": "ua_95_oshbr"},
                {"id": "f80", "name": "80 ОДШБр (игровая группа)", "brigade_id": "ua_80_oshbr"}]
    ua_units = [grp("infantry", [260, 920], 4, "f25"), grp("inf_at", [300, 980], 1, "f25"), grp("apc_btr80", [200, 1040], 2, "f25"),
                grp("infantry", [260, 1120], 3, "f95"), grp("inf_mg", [330, 1160], 1, "f95"), grp("apc_btr80", [200, 1180], 1, "f95"),
                grp("infantry", [380, 860], 3, "f80"), grp("inf_at", [440, 900], 1, "f80"), grp("ifv_bmp2", [300, 800], 1, "f80")]
    df = [{"id": "g1", "name": "Формирования «ДНР» — группа 1 (условно)"}, {"id": "g2", "name": "Формирования «ДНР» — группа 2 (условно)"}]
    d_units = [grp("infantry", [1500, 800], 4, "g1"), grp("inf_mg", [1600, 880], 2, "g1"), grp("inf_at", [1560, 1100], 2, "g1"),
               grp("infantry", [1900, 1100], 4, "g2"), grp("inf_mg", [1980, 900], 1, "g2"), grp("apc_mtlb", [2100, 1000], 1, "g2")]
    sides = [side("ua_af", "attacker", True, [300, 1000], 0.6, ua_forms, ua_units, ["eliminate_enemy", "control_all_points"], "defeat"),
             side("dpr_groups", "defender", False, [2900, 1000], 0.7, df, d_units, ["eliminate_enemy", "control_all_points"], "victory")]
    return scenario("hist_slovyansk_2014", "Славянск, 5 июля 2014 (игровая реконструкция)", "5 июля 2014",
                    "Эпизод освобождения Славянска. По сайту 25-й бригады, 5 июля 2014 года силы бригады отразили атаку колонн тяжёлой техники "
                    "у 5-го блокпоста под Славянском и в тот же день вместе с другими частями вошли в город.",
                    [3200, 2000], f, o, sides)


# ---------------------------------------------------------------- Луганская погранбаза, 2–4 июня 2014
def luhansk_base():
    f = [road([[0, 1100], [3200, 1100]], 36), road([[900, 1100], [900, 1700]], 20), road([[2200, 300], [2200, 1100]], 20),
         forest(1500, 250, 650, 330), forest(2300, 1450, 600, 330), forest(200, 1500, 500, 300),
         building(780, 820, 150, 70, "industrial", 420), building(980, 820, 110, 70, "industrial", 380),
         building(780, 940, 80, 60, "house", 240), building(1120, 900, 70, 60, "house", 240),
         building(820, 700, 60, 50, "shop", 240),
         town(1500, 800, style="village"), town(1600, 800, style="village"), town(1500, 900, style="village"), town(1600, 900, style="village")]
    o = [obj("obj_base", "Территория базы (условное положение)", [960, 900], 170, "ua_af", 14),
         obj("obj_road", "Дорога к городу (условно)", [1900, 1100], 140, "lpr_groups")]
    uf = [{"id": "bg", "name": "Пограничный отряд (игровая группа)"}]
    u_units = [grp("infantry", [900, 880], 4, "bg"), grp("inf_mg", [1000, 900], 1, "bg"), grp("inf_at", [860, 960], 1, "bg"),
               grp("apc_btr80", [880, 1040], 1, "bg")]
    lf = [{"id": "l1", "name": "Формирования «ЛНР» — группа 1 (условно)"}, {"id": "l2", "name": "Формирования «ЛНР» — группа 2 (условно)"}]
    l_units = [grp("infantry", [2000, 820], 4, "l1"), grp("inf_mg", [2080, 900], 2, "l1"), grp("inf_at", [2100, 1000], 1, "l1"),
               grp("infantry", [2100, 1220], 4, "l2"), grp("apc_mtlb", [2250, 1160], 1, "l2"), grp("inf_mg", [2200, 1300], 1, "l2")]
    sides = [side("ua_af", "defender", True, [950, 900], 0.5, uf, u_units, ["eliminate_enemy", "control_all_points"], "victory"),
             side("lpr_groups", "attacker", False, [2800, 1000], 0.8, lf, l_units, ["eliminate_enemy", "control_all_points"], "defeat")]
    return scenario("hist_luhansk_base_2014", "Луганская пограничная база, 2–4 июня 2014 (игровая реконструкция)", "2–4 июня 2014",
                    "Блокада пограничной базы на окраине Луганска: нападение 2 июня 2014 года, осада до 4 июня (Wikipedia, RFE/RL, The Moscow Times). "
                    "Игровая задача — удержать территорию базы до конца времени.",
                    [3200, 2000], f, o, sides, 600)


# ---------------------------------------------------------------- Аэропорт Донецка, второй бой 28 сентября 2014 – январь 2015
def donetsk_airport():
    f = [road([[0, 1100], [3600, 1100]], 72), road([[0, 930], [3600, 930]], 26), road([[1500, 930], [1500, 1700]], 22),
         road([[2900, 0], [2900, 930]], 22),
         forest(150, 200, 650, 320), forest(2600, 1500, 700, 380), forest(300, 1500, 560, 360),
         building(1700, 690, 260, 130, "industrial", 900), building(1230, 710, 56, 56, "industrial", 520),
         building(900, 740, 200, 90, "industrial", 600), building(2350, 1290, 190, 90, "industrial", 520),
         building(2650, 1290, 190, 90, "industrial", 520), building(1300, 1260, 120, 80, "industrial", 420),
         town(150, 800, style="urban"), town(150, 900, style="mixed"), town(250, 800, style="industrial"), town(250, 900, style="village")]
    o = [obj("obj_new", "Новый терминал (условное положение)", [1830, 760], 150, "ua_af", 16),
         obj("obj_tower", "Диспетчерская вышка (условно)", [1260, 740], 130, "ua_af", 14),
         obj("obj_east", "Восточная часть лётного поля (условно)", [3000, 1000], 160, "dpr_groups")]
    uf = [{"id": "f79", "name": "79 ОДШБр (игровая группа)", "brigade_id": "ua_79_odshbr"},
          {"id": "f95", "name": "95 ОДШБр (игровая группа)", "brigade_id": "ua_95_oshbr"},
          {"id": "f80", "name": "80 ОДШБр, 3-й батальон (игровая группа)", "brigade_id": "ua_80_oshbr"}]
    u_units = [grp("infantry", [1700, 860], 4, "f79"), grp("inf_mg", [1760, 900], 1, "f79"), grp("inf_at", [1900, 880], 1, "f79"),
               grp("infantry", [1230, 800], 3, "f95"), grp("inf_mg", [1300, 830], 1, "f95"),
               grp("infantry", [1850, 840], 3, "f80"), grp("inf_at", [1960, 860], 1, "f80")]
    df = [{"id": "d1", "name": "Формирования «ДНР» — группа 1 (условно)"}, {"id": "d2", "name": "Формирования «ДНР» — группа 2 (условно)"}]
    d_units = [grp("infantry", [2900, 1160], 5, "d1"), grp("inf_mg", [2980, 1200], 2, "d1"), grp("inf_at", [2800, 1220], 2, "d1"),
               grp("tank_t72", [3150, 1060], 1, "d2"), grp("apc_mtlb", [3100, 1220], 2, "d2"), grp("infantry", [3000, 700], 4, "d2")]
    sides = [side("ua_af", "defender", True, [1600, 800], 0.5, uf, u_units, ["eliminate_enemy", "control_all_points"], "victory"),
             side("dpr_groups", "attacker", False, [3300, 1100], 0.85, df, d_units, ["eliminate_enemy", "control_all_points"], "defeat")]
    return scenario("hist_donetsk_airport_2014", "Аэропорт Донецка, 2014–2015 (игровая реконструкция)", "второй бой: с 28 сентября 2014",
                    "Второй бой за аэропорт Донецка начался 28 сентября 2014 года и закончился в январе 2015 (Wikipedia, AUSA). "
                    "В обороне участвовали подразделения 79-й, 80-й (3-й батальон), 95-й и других бригад — «киборги». "
                    "Игровая задача — удержать терминал и вышку до конца времени.",
                    [3600, 2200], f, o, sides, 900, "#5a6b3f")


def main():
    out = [sloviansk(), luhansk_base(), donetsk_airport()]
    ids = []
    for sc in out:
        with open(os.path.join(ROOT, "data/scenarios/%s.json" % sc["id"]), "w", encoding="utf-8") as f:
            json.dump(sc, f, ensure_ascii=False, indent=1)
        ids.append(sc["id"])
    m_path = os.path.join(ROOT, "data/manifest.json")
    m = json.load(open(m_path, encoding="utf-8"))
    base = [p for p in m["scenarios"] if "hist_" not in p]
    m["scenarios"] = base + ["res://data/scenarios/%s.json" % i for i in ids]
    json.dump(m, open(m_path, "w", encoding="utf-8"), ensure_ascii=False, indent=2)
    print("сценариев:", ids)


if __name__ == "__main__":
    main()
