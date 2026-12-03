#!/usr/bin/env python3
"""Конвертер выгрузки OpenStreetMap (.osm XML) в карту боя (features сценария).

Как получить данные: на openstreetmap.org нажмите «Экспорт», выделите нужный район (лучше до ~2×1,3 км
для масштаба 2 пикс/м) и сохраните .osm. Данные OSM — © участники OpenStreetMap (лицензия ODbL): храните ссылку
на источник в описании сценария.

Использование:
    python3 tools/osm_to_map.py район.osm --out data/maps/slovyansk.json [--px-per-m 2.0] [--cell 60]

Что делает:
  * здания (building=*)           -> {"type":"building","rect":...,"kind":house|shop|industrial|hospital|school}
  * дороги (highway=*)            -> {"type":"road","points":...,"width":...} (пешеходные пути не берутся)
  * леса (natural=wood/landuse=forest) и вода (natural=water, waterway=river|stream|canal)
                                  -> прямоугольники сетки (растеризация по клеткам --cell пикселей)
  * кварталы (landuse=residential) -> не создаются: дома задаются явно
Здание заменяется ограничивающим прямоугольником (повороты не учитываются) — это упрощение для игры.
Выход: {"size":[w,h], "origin":{"lat","lon"}, "px_per_m":..., "features":[...], "bbox":{...}, "attribution":"..."}
Функция to_px(lat, lon) в модуле нужна, чтобы расставлять объекты сценария по координатам.
"""
import argparse, json, math, sys
import xml.etree.ElementTree as ET

ROAD_WIDTH = {"motorway": 44, "trunk": 40, "primary": 36, "secondary": 30, "tertiary": 26, "unclassified": 22,
              "residential": 20, "service": 14, "living_street": 16, "track": 12}
BUILD_KIND = {"apartments": "apartment", "dormitory": "apartment", "garage": "garage", "garages": "garage", "hospital": "hospital", "school": "school", "kindergarten": "school", "university": "school", "industrial": "industrial",
              "warehouse": "industrial", "factory": "industrial", "retail": "shop", "commercial": "shop", "supermarket": "shop"}
SKIP_HIGHWAY = {"footway", "path", "steps", "cycleway", "pedestrian", "corridor", "bridleway", "proposed", "construction"}
M_PER_DEG = 111320.0


class Projector:
    def __init__(self, bbox, px_per_m):
        self.lat0 = bbox["max_lat"]
        self.lon0 = bbox["min_lon"]
        self.k = px_per_m
        self.cos = math.cos(math.radians((bbox["min_lat"] + bbox["max_lat"]) * 0.5))
        self.size = [round((bbox["max_lon"] - bbox["min_lon"]) * M_PER_DEG * self.cos * px_per_m),
                     round((bbox["max_lat"] - bbox["min_lat"]) * M_PER_DEG * px_per_m)]

    def to_px(self, lat, lon):
        return ((lon - self.lon0) * M_PER_DEG * self.cos * self.k, (self.lat0 - lat) * M_PER_DEG * self.k)


def parse(path):
    nodes, ways = {}, []
    bbox = None
    for _, el in ET.iterparse(path, events=("end",)):
        if el.tag == "bounds":
            bbox = {k: float(el.get(k.replace("_", ""))) for k in ("min_lat", "min_lon", "max_lat", "max_lon")}
        elif el.tag == "node":
            nodes[el.get("id")] = (float(el.get("lat")), float(el.get("lon")))
            el.clear()
        elif el.tag == "way":
            refs = [nd.get("ref") for nd in el.findall("nd")]
            tags = {t.get("k"): t.get("v") for t in el.findall("tag")}
            ways.append((refs, tags))
            el.clear()
    return nodes, ways, bbox


def bbox_from_nodes(nodes):
    lats = [v[0] for v in nodes.values()]; lons = [v[1] for v in nodes.values()]
    return {"min_lat": min(lats), "max_lat": max(lats), "min_lon": min(lons), "max_lon": max(lons)}


def point_in_poly(x, y, poly):
    inside = False
    n = len(poly)
    for i in range(n):
        x0, y0 = poly[i]; x1, y1 = poly[(i + 1) % n]
        if (y0 > y) != (y1 > y) and x < (x1 - x0) * (y - y0) / (y1 - y0) + x0:
            inside = not inside
    return inside


def rasterize(polys, size, cell):
    """Клетки, центр которых внутри полигона; по строкам склеиваются в прямоугольники."""
    cols, rows = math.ceil(size[0] / cell), math.ceil(size[1] / cell)
    grid = [[False] * cols for _ in range(rows)]
    for poly in polys:
        xs = [p[0] for p in poly]; ys = [p[1] for p in poly]
        c0, c1 = max(0, int(min(xs) // cell)), min(cols - 1, int(max(xs) // cell))
        r0, r1 = max(0, int(min(ys) // cell)), min(rows - 1, int(max(ys) // cell))
        for r in range(r0, r1 + 1):
            for c in range(c0, c1 + 1):
                if point_in_poly((c + 0.5) * cell, (r + 0.5) * cell, poly):
                    grid[r][c] = True
    rects = []
    for r in range(rows):
        c = 0
        while c < cols:
            if grid[r][c]:
                s = c
                while c < cols and grid[r][c]:
                    c += 1
                rects.append([s * cell, r * cell, (c - s) * cell, cell])
            else:
                c += 1
    # вертикальная склейка одинаковых полос
    merged = []
    for rc in rects:
        for m in merged:
            if m[0] == rc[0] and m[2] == rc[2] and m[1] + m[3] == rc[1]:
                m[3] += rc[3]
                break
        else:
            merged.append(rc)
    return merged


def convert(path, px_per_m=2.0, cell=60):
    nodes, ways, bbox = parse(path)
    if not nodes:
        raise SystemExit("в файле нет узлов")
    bbox = bbox or bbox_from_nodes(nodes)
    pr = Projector(bbox, px_per_m)
    W, H = pr.size
    feats, forests, waters = [], [], []
    stats = {"buildings": 0, "roads": 0, "forest_polys": 0, "water_polys": 0, "skipped": 0}

    def pts(refs):
        return [pr.to_px(*nodes[r]) for r in refs if r in nodes]

    for refs, tags in ways:
        p = pts(refs)
        if len(p) < 2:
            stats["skipped"] += 1
            continue
        if "building" in tags and len(p) >= 3:
            xs = [q[0] for q in p]; ys = [q[1] for q in p]
            w, h = max(xs) - min(xs), max(ys) - min(ys)
            if w < 6 or h < 6:
                stats["skipped"] += 1
                continue
            kind = BUILD_KIND.get(tags.get("building", ""), "house")
            if "amenity" in tags and tags["amenity"] in ("hospital", "school", "clinic"):
                kind = "hospital" if tags["amenity"] in ("hospital", "clinic") else "school"
            feats.append({"type": "building", "rect": [round(min(xs), 1), round(min(ys), 1), round(w, 1), round(h, 1)], "kind": kind})
            stats["buildings"] += 1
        elif "highway" in tags and tags["highway"] not in SKIP_HIGHWAY:
            feats.append({"type": "road", "points": [[round(x, 1), round(y, 1)] for x, y in p],
                          "width": ROAD_WIDTH.get(tags["highway"], 18)})
            stats["roads"] += 1
        elif (tags.get("natural") in ("wood", "scrub") or tags.get("landuse") in ("forest",)) and len(p) >= 3:
            forests.append(p)
            stats["forest_polys"] += 1
        elif (tags.get("natural") == "water" or tags.get("landuse") == "reservoir") and len(p) >= 3:
            waters.append(p)
            stats["water_polys"] += 1
        elif tags.get("waterway") in ("river", "stream", "canal", "drain"):
            half = {"river": 18, "canal": 10, "stream": 7, "drain": 6}[tags["waterway"]]
            for a, b in zip(p, p[1:]):
                dx, dy = b[0] - a[0], b[1] - a[1]
                L = math.hypot(dx, dy) or 1.0
                nx, ny = -dy / L * half, dx / L * half
                waters.append([(a[0] + nx, a[1] + ny), (b[0] + nx, b[1] + ny), (b[0] - nx, b[1] - ny), (a[0] - nx, a[1] - ny)])
            stats["water_polys"] += 1
    for r in rasterize(forests, [W, H], cell):
        feats.append({"type": "forest", "rect": r})
    for r in rasterize(waters, [W, H], max(20, cell // 2)):
        feats.append({"type": "water", "rect": r})
    return {"size": [W, H], "origin": {"lat": bbox["max_lat"], "lon": bbox["min_lon"]}, "px_per_m": px_per_m,
            "bbox": bbox, "features": feats, "stats": stats,
            "attribution": "© участники OpenStreetMap (ODbL), https://www.openstreetmap.org/copyright"}, pr


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("osm")
    ap.add_argument("--out", required=True)
    ap.add_argument("--px-per-m", type=float, default=2.0)
    ap.add_argument("--cell", type=int, default=60)
    a = ap.parse_args()
    data, _ = convert(a.osm, a.px_per_m, a.cell)
    with open(a.out, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False)
    print("карта %dx%d, %d объектов, %s" % (data["size"][0], data["size"][1], len(data["features"]), data["stats"]))


if __name__ == "__main__":
    main()
