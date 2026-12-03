#!/usr/bin/env python3
"""Генерирует data/brigades/brigades.json из tools/brigades_research.py.
Запуск из корня проекта: python3 tools/gen_brigades.py
"""
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from brigades_research import B  # noqa: E402

SIDE_NAMES = {"ukraine": "Украина", "russia": "Россия"}
out = []
place_ids = {p["id"] for p in json.load(open(os.path.join(HERE, "..", "data/global_map/places.json"), encoding="utf-8"))["places"]}
for bid, b in B.items():
    for pid in b["places"]:
        assert pid in place_ids, "неизвестное место %s у %s" % (pid, bid)
    assert b["src"], "нет источников у " + bid
    out.append({
        "id": bid, "side": b["side"], "side_name": SIDE_NAMES[b["side"]], "name": b["name"], "short": b["short"],
        "kind": b["kind"], "branch": b["branch"], "hq": b["hq"], "founded": b["founded"], "status": b["status"],
        "facts": b["facts"], "places": b["places"],
        "sources": [{"title": t, "url": u} for t, u in b["src"]],
        "emblem": None, "note": "Эмблема, форма и техника бригады будут добавлены отдельно; здесь только проверенные сведения.",
    })
os.makedirs(os.path.join(HERE, "..", "data/brigades"), exist_ok=True)
with open(os.path.join(HERE, "..", "data/brigades/brigades.json"), "w", encoding="utf-8") as f:
    json.dump({"version": 1, "brigades": out}, f, ensure_ascii=False, indent=1)
print("бригад:", len(out), [b["short"] for b in out])
