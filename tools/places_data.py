# -*- coding: utf-8 -*-
"""Каталог мест и событий глобальной карты.

Источник списка — перечень мест, названный автором проекта. Ничего сверх него не добавлено.
Статусы дат:
  verified    — сверено минимум по двум независимым источникам в ходе разработки
  partial     — подтверждено частично или источники расходятся
  needs_check — в этой сессии источники НЕ сверялись; годы ориентировочные, формулировки не утверждаются
  fictional   — вымышленный тестовый сценарий
Статус позиции pos_status: exact (город/объект), approx (район/ориентир), unknown (координаты не подтверждены — на карте не рисуется).
"""

W = "https://en.wikipedia.org/wiki/"
SRC = {
    "sloviansk_w": ("Siege of Sloviansk (Wikipedia)", W + "Siege_of_Sloviansk"),
    "kramatorsk_w": ("Battle of Kramatorsk (Wikipedia)", W + "Battle_of_Kramatorsk"),
    "liberation_dn": ("5 июля 2014: освобождение Славянска, Краматорска, Дружковки, Константиновки (dn.gov.ua)",
                      "https://dn.gov.ua/en/news/5-lypnia-2014-roku-den-zvilnennia-mist-sloviansk-kramatorsk-druzhkivka-ta-kostiantynivka-vid-rosiiskoi-okupatsii"),
    "liberation_un": ("Ukranews: 5 июля 2014", "https://ukranews.com/en/news/1161297-12-years-ago-ukrainian-military-liberated-slovyansk-and-kramatorsk-from-russian-militants"),
    "border_base_w": ("Siege of the Luhansk border base (Wikipedia)", W + "Siege_of_the_Luhansk_border_base"),
    "border_base_rfe": ("RFE/RL, 2 июня 2014", "https://www.rferl.org/a/25382555/lbl0lbi36278.html"),
    "border_base_mt": ("The Moscow Times, 2 июня 2014", "https://www.themoscowtimes.com/2014/06/02/pro-russia-rebels-attack-ukrainian-border-guards-a36063/pdf"),
    "luhansk_airport_w": ("Luhansk International Airport (Wikipedia)", W + "Luhansk_International_Airport"),
    "luhansk_airport_kp": ("Kyiv Post: оборона аэропорта Луганска", "https://kyivpost.com/post/8514"),
    "border_2014_w": ("Fights on the Ukrainian–Russian border (2014) (Wikipedia)", W + "Fights_on_the_Ukrainian%E2%80%93Russian_border_(2014)"),
    "tendra_w": ("Raids on the Tendra Spit (Wikipedia)", W + "Raids_on_the_Tendra_Spit"),
    "tendra_kyivind": ("Kyiv Independent: рейд 7 августа 2024", "https://kyivindependent.com/ukrainian-special-forces-raid/amp"),
    "belgorod23_w": ("2023 Belgorod Oblast incursions (Wikipedia)", W + "2023_Belgorod_Oblast_incursions"),
    "rvc_w": ("Russian Volunteer Corps (Wikipedia)", W + "Russian_Volunteer_Corps"),
    "inc24_w": ("March 2024 western Russia incursion (Wikipedia)", W + "2024_western_Russia_incursion"),
    "inc24_isw": ("ISW, 12 марта 2024", "https://www.criticalthreats.org/analysis/russian-offensive-campaign-assessment-march-12-2024"),
}

# (id, название, lon, lat, pos_status, область, приоритет, [события])
# событие: (id, заголовок, годы-для-фильтра, date_status, date_label, summary, [источники], note)
NC = "Описание и даты ещё не сверены с источниками."
PLACES = [
 ("slovyansk", "Славянск", 37.62, 48.85, "exact", "donetsk", 1, [
   ("slovyansk_2014", "Славянск, 2014", [2014], "verified", "12 апреля – 5 июля 2014",
    "12 апреля 2014 года вооружённая группа заняла город. 5 июля 2014 года украинские силы вернули контроль над Славянском.",
    ["sloviansk_w", "liberation_dn", "liberation_un"], "")]),
 ("kramatorsk", "Краматорск", 37.56, 48.72, "exact", "donetsk", 1, [
   ("kramatorsk_2014", "Краматорск, 2014", [2014], "verified", "12 апреля – 5 июля 2014",
    "12 апреля 2014 года город перешёл под контроль вооружённых формирований. 5 июля 2014 года украинские силы вошли в Краматорск.",
    ["kramatorsk_w", "liberation_dn", "liberation_un"], "")]),
 ("karachun", "Гора Карачун", 37.55, 48.89, "approx", "donetsk", 2, [
   ("karachun_2014", "Карачун, 2014", [2014], "partial", "20 апреля и конец июня 2014",
    "По Wikipedia: 20 апреля 2014 года отряд отправили вывести из строя трансформатор телевышки на Карачуне; в конце июня при наступлении на Славянск армия заняла Карачун. Подробности требуют сверки.",
    ["sloviansk_w"], "Координаты ориентировочные.")]),
 ("luhansk_base", "Пограничная база Луганска", 39.30, 48.55, "approx", "luhansk", 2, [
   ("luhansk_base_2014", "Блокада Луганской погранбазы, 2014", [2014], "verified", "2–4 июня 2014",
    "2 июня 2014 года базу на окраине Луганска атаковали; осада продолжалась до 4 июня. Затем база перешла под контроль вооружённых формирований ЛНР.",
    ["border_base_w", "border_base_rfe", "border_base_mt"], "Точное положение базы не уточнялось, маркер ориентировочный.")]),
 ("luhansk_airport", "Аэропорт Луганска", 39.38, 48.42, "approx", "luhansk", 2, [
   ("luhansk_airport_2014", "Аэропорт Луганска, 2014", [2014], "partial", "июнь – начало сентября 2014 (источники расходятся)",
    "По Wikipedia, бои за аэропорт начались 8 июня 2014 года; по Kyiv Post оборона продолжалась до начала сентября 2014 года. Точные даты требуют сверки.",
    ["luhansk_airport_w", "luhansk_airport_kp"], "Координаты ориентировочные.")]),
 ("donetsk_airport", "Аэропорт Донецка", 37.74, 48.07, "approx", "donetsk", 1, [
   ("donetsk_airport_2014", "Аэропорт Донецка, 2014", [2014], "needs_check", "предварительно: с мая 2014",
    NC, [], "Координаты ориентировочные.")]),
 ("lysychansk", "Лисичанск", 38.43, 48.90, "exact", "luhansk", 2, [
   ("lysychansk_2014", "Лисичанск, 2014", [2014], "needs_check", "2014", NC, [], ""),
   ("lysychansk_2022", "Лисичанск, 2022", [2022], "needs_check", "предварительно: 2022", NC, [], "Лисичанск назван в списке дважды; оставлены оба упоминания.")]),
 ("horlivka", "Горловка", 38.05, 48.30, "exact", "donetsk", 2, [
   ("horlivka_2014", "Горловка, 2014", [2014], "needs_check", "2014", NC, [], "")]),
 ("shakhtarsk", "Шахтёрск", 38.469, 48.047, "exact", "donetsk", 3, [
   ("shakhtarsk_2014", "Шахтёрск, 2014", [2014], "needs_check", "2014", NC, [], "")]),
 ("izvaryne", "Изварино (район «Южного котла»)", 39.893, 48.2875, "approx", "luhansk", 2, [
   ("south_cauldron_2014", "Южный котёл, 2014", [2014], "needs_check", "предварительно: лето 2014",
    "Название «Южный котёл» не подтверждено в источниках, найденных при разработке. Рядом описаны бои у границы в районе Изварино (операция началась 12 июня 2014 года, Wikipedia). Нужно уточнить, о каком событии идёт речь.",
    ["border_2014_w"], "Место ориентировочное.")]),
 ("checkpoint_32", "32-й блокпост (трасса Луганск – Лисичанск)", None, None, "unknown", "luhansk", 3, [
   ("checkpoint_32_2014", "32-й блокпост, 2014", [2014], "needs_check", "предварительно: осень 2014",
    "Найдено только упоминание боёв за 32-й блокпост осенью 2014 года. Место и даты требуют проверки.", [], "Координаты не подтверждены.")]),
 ("kupiansk", "Купянск", 37.62, 49.71, "exact", "kharkiv", 2, [("kupiansk_ev", "Купянск", [2022, 2023], "needs_check", "годы ориентировочные", NC, [], "")]),
 ("kremenna", "Кременная", 38.22, 49.06, "exact", "luhansk", 3, [("kremenna_ev", "Кременная", [2022, 2023], "needs_check", "годы ориентировочные", NC, [], "")]),
 ("irpin", "Ирпень", 30.25, 50.52, "exact", "kyiv", 2, [("irpin_ev", "Ирпень", [2022], "needs_check", "предварительно: 2022", NC, [], "")]),
 ("hostomel", "Гостомель", 30.26, 50.59, "exact", "kyiv", 2, [("hostomel_ev", "Гостомель", [2022], "needs_check", "предварительно: 2022", NC, [], "")]),
 ("velyka_novosilka", "Великая Новосёлка", 36.84, 47.84, "exact", "donetsk", 3, [("velyka_novosilka_ev", "Великая Новосёлка", [2023, 2024, 2025], "needs_check", "годы ориентировочные", NC, [], "")]),
 ("bucha", "Буча", 30.21, 50.55, "exact", "kyiv", 2, [("bucha_ev", "Буча", [2022], "needs_check", "предварительно: 2022", NC, [], "")]),
 ("donetsk", "Донецк", 37.80, 48.02, "exact", "donetsk", 1, [("donetsk_ev", "Донецк, 2014", [2014], "needs_check", "2014", NC, [], "В списке: «Донецк» отдельно от аэропорта; год — 2014 (по уточнению автора проекта).")]),
 ("mariupol", "Мариуполь и «Азовсталь»", 37.58, 47.10, "exact", "donetsk", 1, [("mariupol_ev", "Мариуполь и «Азовсталь»", [2022], "needs_check", "предварительно: 2022", NC, [], "")]),
 ("kharkiv", "Харьков", 36.23, 49.99, "exact", "kharkiv", 1, [("kharkiv_ev", "Харьков", [2022], "needs_check", "предварительно: 2022", NC, [], "")]),
 ("kyiv", "Киев", 30.52, 50.45, "exact", "kyiv", 1, [("kyiv_ev", "Киев", [2022], "needs_check", "предварительно: 2022", NC, [], "")]),
 ("melitopol", "Мелитополь", 35.37, 46.84, "exact", "zaporizhzhia", 2, [("melitopol_ev", "Мелитополь", [2022], "needs_check", "предварительно: 2022", NC, [], "")]),
 ("snake_island", "Остров Змеиный", 30.20, 45.255, "exact", "odesa", 2, [("snake_island_ev", "Остров Змеиный", [2022], "needs_check", "предварительно: 2022", NC, [], "")]),
 ("sumy", "Сумы", 34.80, 50.91, "exact", "sumy", 2, [("sumy_ev", "Сумы", [2022], "needs_check", "годы ориентировочные", NC, [], "")]),
 ("toretsk", "Торецк", 37.85, 48.40, "exact", "donetsk", 3, [("toretsk_ev", "Торецк", [2024, 2025], "needs_check", "годы ориентировочные", NC, [], "")]),
 ("kherson", "Херсон", 32.62, 46.64, "exact", "kherson", 1, [("kherson_ev", "Херсон", [2022], "needs_check", "предварительно: 2022", NC, [], "")]),
 ("chornobyl", "Чернобыльская АЭС", 30.10, 51.39, "exact", "kyiv", 2, [("chornobyl_ev", "Чернобыльская АЭС", [2022], "needs_check", "предварительно: 2022", NC, [], "")]),
 ("avdiivka", "Авдеевка", 37.75, 48.14, "exact", "donetsk", 2, [("avdiivka_ev", "Авдеевка", [2023, 2024], "needs_check", "годы ориентировочные", NC, [], "")]),
 ("bakhmut", "Бахмут", 38.00, 48.60, "exact", "donetsk", 1, [("bakhmut_ev", "Бахмут", [2022, 2023], "needs_check", "годы ориентировочные", NC, [], "")]),
 ("chasiv_yar", "Часов Яр", 37.83, 48.59, "exact", "donetsk", 3, [("chasiv_yar_ev", "Часов Яр", [2024, 2025], "needs_check", "годы ориентировочные", NC, [], "")]),
 ("vuhledar", "Угледар", 37.25, 47.78, "exact", "donetsk", 3, [("vuhledar_ev", "Угледар", [2022, 2023, 2024], "needs_check", "годы ориентировочные", NC, [], "")]),
 ("soledar", "Соледар", 38.09, 48.69, "exact", "donetsk", 3, [("soledar_ev", "Соледар", [2023], "needs_check", "предварительно: 2023", NC, [], "")]),
 ("sievierodonetsk", "Северодонецк", 38.49, 48.95, "exact", "luhansk", 2, [("sievierodonetsk_ev", "Северодонецк", [2022], "needs_check", "предварительно: 2022", NC, [], "")]),
 ("pokrovsk", "Покровск", 37.18, 48.28, "exact", "donetsk", 2, [("pokrovsk_ev", "Покровск", [2024, 2025], "needs_check", "годы ориентировочные", NC, [], "")]),
 ("marinka", "Марьинка", 37.51, 47.94, "exact", "donetsk", 3, [("marinka_ev", "Марьинка", [2022, 2023], "needs_check", "годы ориентировочные", NC, [], "")]),
 ("lyman", "Лиман", 37.80, 49.00, "exact", "donetsk", 3, [("lyman_ev", "Лиман", [2022], "needs_check", "годы ориентировочные", NC, [], "")]),
 ("kurakhove", "Курахово", 37.28, 47.99, "exact", "donetsk", 3, [("kurakhove_ev", "Курахово", [2024], "needs_check", "годы ориентировочные", NC, [], "")]),
 ("dnipro", "Днепр", 35.05, 48.46, "exact", "dnipropetrovsk", 2, [("dnipro_ev", "Днепр", [], "needs_check", "период не указан", NC, [], "")]),
 ("tendra", "Коса Тендра", 31.63, 46.24, "exact", "kherson", 2, [
   ("tendra_2024", "Коса Тендра, 2024", [2024], "verified", "28–29 февраля 2024; повторный рейд 7 августа 2024",
    "В ночь на 28 и утро 29 февраля 2024 года спецназ ВСУ высаживался на косу Тендра; операция была неудачной (Минобороны признало гибель четырёх человек). Об очередном рейде на косу украинская сторона заявила 7 августа 2024 года.",
    ["tendra_w", "tendra_kyivind"], "Положение косы на карте ориентировочное.")]),
 ("belgorod_bryansk", "Белгородская и Брянская области (рейды 2023)", 35.67, 50.48, "approx", "sumy", 2, [
   ("raids_2023", "Рейды в Белгородскую и Брянскую области, 2023", [2023], "verified", "март, 22 мая и 1 июня 2023",
    "Март 2023: заявленный рейд в Брянскую область; 22 мая 2023: рейд в Белгородскую область (Грайворонский район); 1 июня 2023: заявлен ещё один рейд. Рейды заявляли добровольческие формирования российских оппозиционеров.",
    ["belgorod23_w", "rvc_w"], "Маркер показывает район Грайворона и условно отмечает всю группу событий.")]),
 ("counteroffensive_2023", "Контрнаступление 2023 (Запорожское направление)", 35.83, 47.44, "approx", "zaporizhzhia", 2, [
   ("counteroffensive_2023", "Контрнаступление 2023", [2023], "needs_check", "предварительно: 2023", NC, [], "Контрнаступление велось на нескольких направлениях; маркер условно в районе Запорожского направления.")]),
 ("belgorod_kursk_2024", "Белгородская и Курская области, март 2024", 35.55, 50.95, "approx", "sumy", 2, [
   ("incursion_mar_2024", "Белгородская и Курская области, март 2024", [2024], "verified", "12 марта – 7 апреля 2024",
    "12 марта 2024 года вооружённые группы российских оппозиционеров вошли с территории Украины в Белгородскую и Курскую области (РДК, Легион «Свобода России», Сибирский батальон). По Wikipedia, РДК заявлял об операции до 7 апреля 2024 года.",
    ["inc24_w", "inc24_isw"], "Маркер условный на границе.")]),
 ("novopavlivka", "Новопавловское направление", None, None, "unknown", "donetsk", 3, [
   ("novopavlivka_ev", "Новопавловское направление", [], "needs_check", "период не указан",
    "Из названия неясно, о каком населённом пункте и периоде идёт речь. Нужно уточнить.", [], "Координаты не подтверждены.")]),
 ("olhivskyi_forest", "Ольговский лес", None, None, "unknown", "", 3, [
   ("olhivskyi_forest_ev", "Ольговский лес", [], "needs_check", "период не указан",
    "Название и место не подтверждены. Нужно уточнить.", [], "Координаты не подтверждены.")]),
 ("kursk_2024", "Курская область, 2024–2025", 35.27, 51.19, "approx", "sumy", 2, [
   ("kursk_2024_ev", "Курская область, 2024–2025", [2024, 2025], "needs_check", "предварительно: 2024–2025", NC, [], "Маркер условно в районе Суджи.")]),
 # тестовые вымышленные сценарии
 ("test_poltava", "Полтава (тест)", 34.55, 49.59, "exact", "poltava", 3, [
   ("test_01", "Тестовый сценарий 1", [0], "fictional", "вымышленный", "Тестовая стычка для проверки механик. Не связана с реальными событиями.", [], "")]),
 ("test_kropyvnytskyi", "Кропивницкий (тест)", 32.26, 48.51, "exact", "kirovohrad", 3, [
   ("test_02", "Тестовый сценарий 2", [0], "fictional", "вымышленный", "Тестовая стычка для проверки механик. Не связана с реальными событиями.", [], "")]),
]


# ---- Результаты проверки по источникам (tools/places_research.py) ----
try:
    from places_research import N as _N
except ImportError:  # запуск не из каталога tools
    import importlib.util, os
    _spec = importlib.util.spec_from_file_location("places_research", os.path.join(os.path.dirname(__file__), "places_research.py"))
    _m = importlib.util.module_from_spec(_spec); _spec.loader.exec_module(_m); _N = _m.N

_UNUSED = []
_rebuilt = []
for _pl in PLACES:
    _evs = []
    for _ev in _pl[7]:
        _eid, _title, _years, _dstat, _dlabel, _summary, _srcs, _note = _ev
        _r = _N.get(_eid)
        if _r:
            _evs.append((_eid, _title, _years, _r["status"], _r["date"], _r["facts"], [tuple(x) for x in _r.get("src", [])], _note))
        else:
            _evs.append(_ev)
    _rebuilt.append(_pl[:7] + (_evs,))
PLACES = _rebuilt
_known = {e[0] for p in PLACES for e in p[7]}
_UNUSED = [k for k in _N if k not in _known]
assert not _UNUSED, "результаты проверки для неизвестных событий: %s" % _UNUSED
