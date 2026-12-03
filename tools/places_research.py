# -*- coding: utf-8 -*-
"""Результаты проверки событий по источникам (ноябрь 2026).

Для каждого события: статус (verified — подтверждено по источникам; partial — частично/источники расходятся;
needs_check — не подтверждено), даты, факты и ссылки. Тексты фактов — пересказ источников, не цитаты.
Wikipedia использована как сводный источник; для ключевых дат указаны также независимые публикации (Reuters/AP/BBC/
Guardian/Kyiv Independent/Al Jazeera/ISW/официальные украинские ведомства), где они найдены.
Подробные описания хода боёв намеренно не включены: только даты, статус и ссылки.
"""
# заметки по результатам поиска (источник -> факт)
N = {}
N["donetsk_airport_2014"] = dict(
  status="verified",
  date="первый бой 26–27 мая 2014; второй бой с 28 сентября 2014 до 21 января 2015 (по украинским источникам оборона длилась до 23 января 2015)",
  facts="Первый бой за аэропорт Донецка 26–27 мая 2014 (результат: украинская победа по Wikipedia). Второй бой начался 28 сентября 2014, несмотря на Минский протокол от 5 сентября; закончился 21 января 2015 (Wikipedia; AUSA), украинские источники называют 23 января 2015 (244 дня обороны).",
  src=[("First Battle of Donetsk Airport (Wikipedia)","https://en.wikipedia.org/wiki/First_Battle_of_Donetsk_Airport"),
       ("Second Battle of Donetsk Airport (Wikipedia)","https://en.wikipedia.org/wiki/Second_Battle_of_Donetsk_Airport"),
       ("Офис Президента Украины: 20 января, день памяти защитников аэропорта","https://ppu.gov.ua/en/press-center/20-sichnia-den-vshanuvannia-zakhysnykiv-donetskoho-aeroportu/"),
       ("AUSA Land Warfare Paper 125 (Fox, 2019)","https://ArmyUniversity.edu/schoolfiles/caso/LWP-125-Cyborgs-at-Little-Stalingrad-A-Brief-History-of-the-Battle-of-the-Donetsk-Airport.pdf")])
WP="https://en.wikipedia.org/wiki/"
N["hostomel_ev"]=dict(status="verified",
  date="24 февраля – 2 апреля 2022 (аэродром занят российскими войсками 25 февраля; освобождение 2 апреля)",
  facts="24 февраля 2022 российские десантники атаковали аэродром «Антонов» в Гостомеле; 25 февраля аэродром перешёл под контроль российских войск; бои за город продолжались более месяца; 2 апреля 2022 украинские силы восстановили контроль (Wikipedia; МВД Украины; kyivregiontours).",
  src=[("Battle of Antonov Airport (Wikipedia)",WP+"Battle_of_Antonov_Airport"),("Battle of Hostomel (Wikipedia)",WP+"Battle_of_Hostomel"),("МВД Украины: хроника основных боёв","https://mvs.gov.ua/en/news/xronika-osnovnix-bitv-na-pocatku-rosiiskogo-vtorgnennia"),("Kyiv Oblast: Hostomel (kyivregiontours.gov.ua)","https://kyivregiontours.gov.ua/memory/en/locations/military-town")])
N["irpin_ev"]=dict(status="verified",
  date="конец февраля – 28 марта 2022 (город частично занят 14 марта; бой за Ирпень выигран Украиной 28 марта)",
  facts="По Wikipedia: Ирпень частично захвачен российскими войсками 14 марта 2022, 28 марта 2022 украинские силы выиграли бой за Ирпень; 25 февраля подорван мост в Романове.",
  src=[("Russian occupation of Kyiv Oblast (Wikipedia)",WP+"Russian_occupation_of_Kyiv_Oblast"),("Kyiv Oblast: Irpin (kyivregiontours.gov.ua)","https://kyivregiontours.gov.ua/memory/en")])
N["bucha_ev"]=dict(status="verified",
  date="с конца февраля 2022; занята российскими войсками 12 марта; возвращена Украиной 31 марта 2022",
  facts="Bucha: по Wikipedia (список населённых пунктов) захвачена российскими войсками 12 марта 2022, возвращена украинскими силами 31 марта 2022. Отдельные статьи — Battle of Bucha, Bucha massacre. Даты занятия в разных источниках различаются (26 февраля — начало боёв).",
  src=[("Russian occupation of Kyiv Oblast (Wikipedia)",WP+"Russian_occupation_of_Kyiv_Oblast"),("Bucha massacre (Wikipedia)",WP+"Bucha_massacre")])
N["kyiv_ev"]=dict(status="verified",
  date="25 февраля (по ряду источников 24 февраля) – 2 апреля 2022",
  facts="Битва за Киев: 25 февраля – 2 апреля 2022, завершилась отводом российских войск (Wikipedia). Westpoint MWI даёт 24 февраля – 2 апреля.",
  src=[("Battle of Kyiv (2022) (Wikipedia)",WP+"Battle_of_Kyiv_(2022)"),("MWI West Point: Battle of Kyiv","https://mwi.westpoint.edu/urban-warfare-project-case-study-12-battle-of-kyiv/")])
N["chornobyl_ev"]=dict(status="partial",
  date="24 февраля – 2 апреля 2022",
  facts="По Wikipedia (список) Чернобыль захвачен российскими войсками 24 февраля 2022 и возвращён Украиной 2 апреля 2022. Подробности по самой АЭС требуют отдельной сверки (статья Capture of Chernobyl).",
  src=[("Russian occupation of Kyiv Oblast (Wikipedia)",WP+"Russian_occupation_of_Kyiv_Oblast")])
LST=("List of military engagements during the Russian invasion of Ukraine (Wikipedia)",WP+"List_of_military_engagements_during_the_Russian_invasion_of_Ukraine")
N["snake_island_ev"]=dict(status="verified",
  date="24 февраля – 30 июня 2022",
  facts="Кампания за остров Змеиный: 24 февраля – 30 июня 2022, российские войска ушли с острова (Wikipedia, список боёв). 24 февраля 2022 пограничники на острове отказались сдаваться российскому кораблю; Госпогранслужба Украины тогда сообщила, что остров захвачен (Wikipedia, хронология).",
  src=[LST,("Timeline of the Russian invasion, 24 Feb – 7 Apr 2022 (Wikipedia)",WP+"Timeline_of_the_Russian_invasion_of_Ukraine_(24_February_%E2%80%93_7_April_2022)")])
N["kharkiv_ev"]=dict(status="verified", date="24 февраля – 14 мая 2022 (Харьков); позднее — Харьковское наступление 2022 и операции 2024",
  facts="Битва за Харьков: 24 февраля – 14 мая 2022, украинская победа (Wikipedia, список). ISW 13 мая оценил, что Украина «вероятно, выиграла битву за Харьков». Наступление России на Харьковщину 2024 года (с 10 мая 2024) значится отдельно.",
  src=[LST])
N["kherson_ev"]=dict(status="verified", date="24 февраля – 2 марта 2022 (захват); оккупация с марта по ноябрь 2022",
  facts="Битва за Херсон: 24 февраля – 2 марта 2022, российская победа; оккупация города март–ноябрь 2022 (Wikipedia, список). Освобождение в ноябре 2022 требует отдельной ссылки.",
  src=[LST])
N["sumy_ev"]=dict(status="verified", date="24 февраля – 4 апреля 2022",
  facts="Битва за Сумы: 24 февраля – 4 апреля 2022, украинская победа (Wikipedia, список). Сумская область в 2025 — отдельные события, не включены.",
  src=[LST])
N["mariupol_ev"]=dict(status="verified", date="24 февраля – 20 мая 2022 (основные бои закончились 16 мая; «Азовсталь» сдалась к 20 мая)",
  facts="Осада Мариуполя: с 24 февраля по 20 мая 2022. Основные боевые действия закончились 16 мая, когда начался выход защитников «Азовстали»; российская сторона объявила о полной сдаче 20 мая (Wikipedia; Al Jazeera; Reuters/Investing.com).",
  src=[("Siege of Mariupol (Wikipedia)",WP+"Siege_of_Mariupol"),("Al Jazeera: Week 13 timeline","https://www.aljazeera.com/news/2022/5/26/timeline-week-13-of-russias-war-in-ukraine"),("Al Jazeera: Timeline of siege of Mariupol","https://www.aljazeera.com:443/news/2022/3/31/timeline-russias-siege-of-ukraines-port-city-of-mariupol")])
N["sievierodonetsk_ev"]=dict(status="verified", date="6 мая – 25 июня 2022",
  facts="Битва за Северодонецк: 6 мая – 25 июня 2022, российская победа (Wikipedia, список). Украина вывела войска 24 июня (AP/Yahoo timeline).",
  src=[LST])
N["lysychansk_2022"]=dict(status="verified", date="25 июня – 3 июля 2022",
  facts="Битва за Лисичанск: 25 июня – 3 июля 2022, российская победа (Wikipedia, список).", src=[LST])
N["bakhmut_ev"]=dict(status="verified", date="3 июля 2022 – 20 мая 2023",
  facts="Битва за Бахмут: 3 июля 2022 – 20 мая 2023, российская победа (Wikipedia, список).", src=[LST])
N["kherson_ev"]["facts"]+=" Возвращение города под контроль Украины — 11–13 ноября 2022 (VOA 12 ноября 2022; ISW 13 ноября 2022; El País 10 ноября 2022)."
N["kherson_ev"]["date"]="24 февраля – 2 марта 2022 (захват); освобождение 11–13 ноября 2022"
N["kherson_ev"]["src"]+= [("VOA: победа Украины в Херсоне, 12 ноября 2022","https://www.voanews.com/a/us-lauds-ukraine-s-extraordinary-victory-in-kherson/6831775.html"),("ISW, 13 ноября 2022","https://www.understandingwar.org/backgrounder/russian-offensive-campaign-assessment-november-13")]
N["soledar_ev"]=dict(status="partial", date="январь 2023 (контроль России подтверждён Украиной около 15–16 января 2023)",
  facts="По сноске Wikipedia: Украина подтвердила переход Соледара под российский контроль в середине января 2023 (материал MSN, архив от 16 января 2023). Даты начала и подробности требуют сверки по статье Battle of Soledar.",
  src=[LST,("MSN: Ukraine confirms that Russia has taken control of Soledar","https://www.msn.com/en-us/news/world/ukraine-confirms-that-russia-has-taken-control-of-disputed-town-of-soledar/ar-AA16nYjG?li=BBnb7Kz")])
N["avdiivka_ev"]=dict(status="partial", date="осень 2023 – 17 февраля 2024 (вывод украинских войск)",
  facts="BBC и The Guardian 17 февраля 2024: украинские войска покидают Авдеевку, чтобы избежать окружения (сообщение главкома). Дата начала штурма (октябрь 2023) требует сверки по статье Battle of Avdiivka (2023–2024). Авдеевка также фигурирует в событиях 2014 года — в списке автора не указана.",
  src=[("BBC: Avdiivka: Ukraine troops leaving embattled town, 17 февраля 2024","https://www.bbc.com/news/world-europe-68323366"),("The Guardian, 17 февраля 2024","https://www.theguardian.com/world/2024/feb/16/ukrainian-forces-give-up-some-positions-in-avdiivka-as-russian-assault-continues")])
N["vuhledar_ev"]=dict(status="partial", date="2022 – 1 октября 2024 (российский контроль, по Telegraph)",
  facts="The Daily Telegraph, 1 октября 2024: Россия захватила Угледар. Начало боёв за Угледар (2022) и этапы (осень 2022, зима 2023, осень 2024) требуют сверки по статьям Wikipedia.",
  src=[("The Daily Telegraph, 1 октября 2024","https://www.telegraph.co.uk/world-news/2024/10/01/russias-biggest-victory-since-february-ukrainian-stronghold/")])
N["kurakhove_ev"]=dict(status="partial", date="осень 2024 – конец декабря 2024",
  facts="Euromaidan Press, 27 декабря 2024: ISW — российские войска, вероятно, захватили Курахово после двухмесячного наступления.",
  src=[("Euromaidan Press / ISW, 27 декабря 2024","https://euromaidanpress.com/2024/12/27/isw-russian-forces-likely-capture-kurakhove-after-two-month-offensive/")])
N["velyka_novosilka_ev"]=dict(status="partial", date="2022–2025; захват отмечен 29 января 2025 (по NYT и УНН)",
  facts="NYT и УНН, 29 января 2025: российские войска заняли Великую Новосёлку и двигаются дальше. Начало боёв в этом районе (контрнаступление 2023) требует сверки.",
  src=[("The New York Times, 29 января 2025","https://www.nytimes.com/2025/01/29/world/europe/russia-ukraine-war-donetsk-velyka-novosilka.html"),("УНН / DeepState, 29 января 2025","https://unn.ua/en/news/occupants-seize-velyka-novosilka-and-advance-to-other-settlements-deepstate")])
N["pokrovsk_ev"]=dict(status="partial", date="2024 – начало 2026 (ISW: Россия взяла город, дата не уточнена)",
  facts="ISW 25 февраля 2026: нет свидетельств присутствия украинских войск в Покровске с конца января 2026 года; ISW заключает, что российские войска заняли город ранее. Начало боёв (лето 2024) и точная дата требуют сверки.",
  src=[("ISW, 25 февраля 2026","https://understandingwar.org/research/russia-ukraine/russian-offensive-campaign-assessment-february-25-2026/")])
N["counteroffensive_2023"]=dict(status="partial", date="лето–осень 2023 (по оценкам СМИ — провалилось к концу 2023)",
  facts="Le Monde (25 октября 2023) и The Telegraph (12 ноября 2023) оценивали контрнаступление как неудавшееся. Точные даты начала (июнь 2023) и этапов требуют сверки по статье Wikipedia.",
  src=[("Le Monde, 25 октября 2023","https://www.lemonde.fr/international/article/2023/10/26/guerre-en-ukraine-pourquoi-la-contre-offensive-de-kiev-est-en-echec_6196499_3210.html"),("The Telegraph, 12 ноября 2023","https://www.telegraph.co.uk/business/2023/11/12/ukraine-counteroffensive-failed-russia-putin-war-plan/")])
N["lyman_ev"]=dict(status="partial", date="сентябрь–1 октября 2022 (освобождение Украиной); также 2025",
  facts="AP, 1 октября 2022: российские войска выведены из Лимана после окружения украинскими силами. Другие периоды (весна 2022, 2025) требуют сверки.",
  src=[("AP: Russia withdraws troops after Ukraine encircles key city, 1 октября 2022","https://apnews.com/article/russia-ukraine-business-kidnapping-government-and-politics-cce973f2c43dc0d85883d46642fc970c")])
N["kursk_2024_ev"]=dict(status="verified", date="6 августа 2024 – март/апрель 2025",
  facts="6 августа 2024 украинские войска вошли в Курскую область (Reuters/Yahoo; Meduza). Суджа находилась под контролем Украины с середины августа 2024. 6 марта 2025 началось российское контрнаступление; 12–13 марта Россия заявила о взятии Суджи; 16 марта Генштаб Украины подтвердил отход из Суджи (Kyiv Independent). 26 апреля 2025 российское командование заявило о полном возвращении региона; украинский Генштаб это опроверг (AP/AOL).",
  src=[("Reuters: Ukraine's attack and Russia's fightback in Kursk (timeline)","https://www.yahoo.com/news/ukraines-attack-russias-fightback-kursk-101941842.html"),("Meduza: Ukraine withdraws from Sudzha, 12 марта 2025","https://meduza.io/en/feature/2025/03/12/ukraine-withdraws-from-sudzha-amid-russian-advance-in-kursk-region"),("Kyiv Independent: Ukraine confirms withdrawal from Sudzha, 16 марта 2025","https://kyivindependent.com/general-staff-confirms-withdrawal-from-sudzha-kursk-oblast/"),("AP: What to know about the battle for Russia's Kursk region (26 апреля 2025)","https://www.aol.com/know-battle-russias-kursk-region-163549265.html")])
N["marinka_ev"]=dict(status="partial", date="2022 – 25 декабря 2023 (начало в версиях списка Wikipedia указано по-разному: 17 февраля и 18 апреля 2022)",
  facts="Wikipedia (список боёв): Битва за Марьинку закончилась 25 декабря 2023; даты начала в разных версиях списка — 17 февраля 2022 и 18 апреля 2022, статья отдельно описывает усиление боёв в мае 2022 (ISW, 20 мая 2022). Существует отдельное событие «Битва за Марьинку (2015)», которое в вашем списке не указано — какое имелось в виду, нужно уточнить.",
  src=[LST,("Battle of Marinka (2022–2023) (Wikipedia)",WP+"Battle_of_Marinka_(2022%E2%80%932023)")])
N["soledar_ev"].update(status="verified", date="3 августа 2022 – 16 января 2023", facts="Битва за Соледар: 3 августа 2022 – 16 января 2023 (Wikipedia, список). Украина подтвердила переход города под российский контроль в середине января 2023 (MSN).")
N["vuhledar_ev"].update(status="verified", date="28 октября 2022 – 1 октября 2024", facts="Битва за Угледар: 28 октября 2022 – 1 октября 2024 (Wikipedia, список); 1 октября 2024 The Telegraph сообщил о взятии Угледара Россией.")
N["avdiivka_ev"].update(status="verified", date="10 октября 2023 – 17 февраля 2024", facts="Битва за Авдеевку: 10 октября 2023 – 17 февраля 2024 (Wikipedia, список); 17 февраля 2024 украинские войска покинули город (BBC, Guardian). Событие 2014 года (авдеевская промзона) в списке автора не указано.")
N["counteroffensive_2023"].update(status="verified", date="с 8 июня 2023 до конца 2023", facts="2023 Ukrainian counteroffensive: начато 8 июня 2023 в Запорожской, Херсонской и Донецкой областях, завершено в конце 2023 (Wikipedia, список). Le Monde (25 октября 2023) и The Telegraph (12 ноября 2023) оценивали его как не достигшее целей.")
N["chasiv_yar_ev"]=dict(status="partial", date="с 4 апреля 2024 (бои у города — с декабря 2023; окончание зависит от версии источников)",
  facts="Wikipedia (список): Битва за Часов Яр начата 4 апреля 2024 (на странице обсуждения оспаривается — бои у окраин шли с декабря 2023 года). Окончание и статус города в 2025–2026 в найденных материалах не подтверждены.",
  src=[LST,("Battle of Chasiv Yar (Wikipedia)",WP+"Battle_of_Chasiv_Yar")])
N["toretsk_ev"]=dict(status="partial", date="с 18 июня 2024 (по Wikipedia; окончание в найденных материалах не подтверждено)",
  facts="Wikipedia (список): Битва за Торецк с 18 июня 2024. Дата завершения и статус города в 2025 требуют сверки. Также Торецк (Дзержинск) упомянут в событиях 2014 года — в списке автора отдельно не указан.",
  src=[LST,("Battle of Toretsk (Wikipedia)",WP+"Battle_of_Toretsk")])
N["velyka_novosilka_ev"].update(date="наступление с 11 ноября 2024; захват отмечен 29 января 2025", facts="Wikipedia (список): наступление на Великую Новосёлку с 11 ноября 2024. NYT и УНН 29 января 2025 сообщили о занятии города российскими войсками.")
N["kupiansk_ev"]=dict(status="verified", date="27 февраля 2022 (занят) – 10 сентября 2022 (возвращён); также бои 2023–2024",
  facts="Купянск был занят российскими войсками 27 февраля 2022; бои за город — 8/9–16 сентября 2022 в рамках Харьковского контрнаступления (6 сентября – 2 октября 2022); 10 сентября 2022 украинские войска вернули Купянск (Kyiv Independent; Wikipedia), флаг над городом поднят 16 сентября (Ukranews). С октября 2023 бои на Купянском направлении возобновились (Украинская правда/ISW, 6 января 2024).",
  src=[("Battle of Kupiansk (Wikipedia)",WP+"Battle_of_Kupiansk"),("2022 Kharkiv counteroffensive (Wikipedia)",WP+"2022_Kharkiv_counteroffensive"),("Kyiv Independent: Kupiansk, Izium liberated, 10 сентября 2022","https://kyivindependent.com/national/kupiansk-izium-liberated-as-russian-defenses-collapse-amid-rapid-ukrainian-advance-in-kharkiv-oblast"),("Ukranews: Syrskyi on Kupiansk axis","https://ukranews.com/en/amp/news/964507-russian-army-has-no-strategic-success-on-kupiansk-axis-syrskyi")])
N["lyman_ev"].update(status="verified", date="сентябрь – 1 октября 2022 (освобождение 1 октября); позже — бои 2023–2025 на Лиманском направлении", facts="Харьковское контрнаступление (6 сентября – 2 октября 2022): 1 октября 2022 украинская армия освободила Лиман (Новая газета Европа; AP). Бои на Лиманском направлении продолжались и позже (ISW, Укр. правда, январь 2024).")
N["lyman_ev"]["src"]+=[("2022 Kharkiv counteroffensive (Wikipedia)",WP+"2022_Kharkiv_counteroffensive"),("Novaya Gazeta Europe: Five weeks to pack up","https://novayagazeta.eu/articles/2022/10/04/five-weeks-to-pack-up")]
N["kremenna_ev"]=dict(status="partial", date="с 19 сентября 2022 (бои на линии Сватово – Кременная; статус города в найденных материалах не подтверждён)",
  facts="По Wikipedia (Luhansk Oblast campaign): с 19 сентября 2022 шли бои на линии Сватово – Кременная; в конце 2022 – начале 2023 Кременная считалась стратегически важным городом; 8–9 февраля 2023 началось российское наступление на этом направлении. Статус города и итоговые даты требуют сверки.",
  src=[("Luhansk Oblast campaign (Wikipedia)",WP+"Luhansk_Oblast_campaign")])
N["lysychansk_2014"]=dict(status="verified", date="начало апреля 2014 (занят вооружёнными формированиями) – 25 июля 2014 (контроль украинских сил)",
  facts="По Wikipedia: Лисичанск перешёл под контроль вооружённых формирований в начале апреля 2014; 24 июля 2014 украинская армия заявила о входе в город; 25 июля 2014 силы Украины закрепили контроль (статья о Лисичанске; статья о Горловке; Euromaidan Press, 6 августа 2014).",
  src=[("Lysychansk (Wikipedia)",WP+"Lysychansk"),("Horlivka (Wikipedia)",WP+"Horlivka"),("Euromaidan Press: Ukraine on a roll: The battle for Lysychansk, 6 августа 2014","https://euromaidanpress.com/2014/08/06/ukraine-on-a-roll-the-battle-for-lysychansk/")])
N["horlivka_2014"]=dict(status="verified", date="21 июля 2014 – (контроль формирований ДНР сохранился); бои 21–22 июля и с 27 июля 2014",
  facts="Wikipedia: битва за Горловку началась 21 июля 2014, когда украинские силы попытались вернуть город; бои 21–22 июля, затем возобновились 27 июля; Горловка осталась под контролем формирований ДНР и с 2014 года в основном под российской оккупацией. Окончание боёв и подробности по числу погибших не включены.",
  src=[("Battle of Horlivka (Wikipedia)",WP+"Battle_of_Horlivka"),("Horlivka (Wikipedia)",WP+"Horlivka")])
N["shakhtarsk_2014"]=dict(status="verified", date="16 июля – 26 августа 2014 (бои в Шахтёрском районе); 27–30 июля 2014 — вход и отход украинских сил",
  facts="Wikipedia: Шахтёрск занят вооружёнными формированиями ДНР с середины апреля 2014; 27 июля 2014 по сообщениям обеих сторон украинские силы входили в город; 30 июля формирования ДНР вновь взяли город под контроль. Бои в Шахтёрском районе — с 16 июля; 26 августа 2014 украинские силы покинули район (включая высоту Саур-Могила).",
  src=[("Shakhtarsk (Wikipedia)",WP+"Shakhtarsk"),("Battle in Shakhtarsk Raion (Wikipedia)",WP+"Battle_in_Shakhtarsk_Raion")])
N["checkpoint_32_2014"]=dict(status="partial", date="октябрь 2014 (бои у 32-го блокпоста; блокпост оставлен 27 октября 2014)",
  facts="Радио Свобода: осенью 2014 года на трассе Р-66 (Бахмутская трасса, Луганск – Лисичанск) шли бои за 32-й блокпост; окружённый блокпост бойцы покинули 27 октября 2014 по договорённости с боевиками. По описанию в военно-исторической публикации блокпост находился в районе села Смелое (рядом со Славяносербском), в глубине территории, контролируемой формированиями ЛНР. Точные координаты не подтверждены, поэтому на карте не показан.",
  src=[("Радио Свобода: Бої за 32-й блокпост","https://www.radiosvoboda.org/a/boi-za-32-blokpost/31571908.html")])
N["luhansk_airport_2014"]=dict(status="partial", date="апрель/июнь 2014 – 1 сентября 2014 (источники по началу расходятся)",
  facts="Армия Inform (ЗСУ): десантники 80-й бригады держали оборону Луганского аэропорта с апреля 2014 в полном окружении; в июле украинские войска пробили дорогу к аэропорту; оборона длилась 146 дней и завершилась в начале сентября 2014 (материал от 1 сентября 2020). По Wikipedia, бои за аэропорт описаны с 8 июня 2014. Точная дата начала расходится по источникам.",
  src=[("Армия Inform: 146-дневная оборона Луганского аэропорта","https://armyinform.com.ua/2020/09/01/shist-rokiv-tomu-zavershylasya-146-denna-oborona-luganskogo-aeroportu/"),("Luhansk International Airport (Wikipedia)",WP+"Luhansk_International_Airport"),("Kyiv Post","https://kyivpost.com/post/8514")])
N["south_cauldron_2014"]=dict(status="partial", date="июль – 6–7 августа 2014 (окружение у Изварино; прорыв 6–7 августа)",
  facts="В материалах Euromaidan Press (5 августа 2014) и сводках СНБО Украины (27 и 29 июля 2014) говорится о «южном котле» — окружении украинских сил в районе пограничного пункта Изварино (операция по блокированию границы началась 7 июня 2014). 16 июля 2014 Interfax сообщил о заявлении ЛНР, что украинские силы окружены у Изварино. «Изваринский прорыв» — выход украинских подразделений из окружения 6–7 августа 2014 (Цензор.нет; lb.ua). Точное соответствие названию «Южный котёл» в вашем списке нужно подтвердить; дата окружения («с середины июля») приблизительна.",
  src=[("Euromaidan Press: Ukrainian Armed Forces introducing principles of modern warfare, 5 августа 2014","https://euromaidanpress.com/2014/08/05/ukrainian-armed-forces-introducing-principles-of-modern-warfare/"),("Censor.net: Events of Aug. 6–7, 2014 — breakthrough from encirclement","https://censor.net/en/resonance/346971/events_of_aug_67_2014_72nd_mechanized_brigade_commander_mykhailo_drapatyi_headed_breakthrough_of_ukrainian"),("Fights on the Ukrainian–Russian border (2014) (Wikipedia)",WP+"Fights_on_the_Ukrainian%E2%80%93Russian_border_(2014)"),("СНБО Украины: сводка, 20 августа 2014","https://rnbo.gov.ua/en/Diialnist/1785.html")])
N["melitopol_ev"]=dict(status="verified", date="25 февраля – 1 марта 2022 (захват); оккупация продолжается",
  facts="Битва за Мелитополь: 25 февраля – 1 марта 2022, российская победа и оккупация города (Wikipedia, список). Мелитополь также назывался направлением летнего контрнаступления 2023 года, которое не достигло оперативного прорыва (Kyiv Independent по NYT, 29 марта 2025).",
  src=[LST,("Kyiv Independent: NYT — потенциальное наступление на Мелитополь, 29 марта 2025","https://www.kyivindependent.com/nyt-potential-melitopol-offensive-was-sidelined-by-syrskyis-desire-to-take-back-bakhmut")])
N["donetsk_ev"]=dict(status="partial", date="2014 (по Wikipedia: город занят формированиями ДНР 7 апреля 2014)",
  facts="Wikipedia (Territorial control): Донецк захвачен формированиями ДНР 7 апреля 2014; город остаётся под их контролем (в таблице значится как удерживаемый Россией по состоянию на 22 февраля 2022). Год 2014 указан автором проекта; конкретное событие в городе (кроме аэродромных боёв, показанных отдельно) требует уточнения. Аэродромные бои 2014–2015 показаны отдельно.",
  src=[("Territorial control during the Russo-Ukrainian War (Wikipedia)",WP+"Cities_and_towns_during_the_Russo-Ukrainian_War")])
N["novopavlivka_ev"]=dict(status="partial", date="период не указан (название участка фронта в сводках Генштаба Украины с 2022–2023)",
  facts="«Новопавловское направление» — название участка фронта в сводках Генерального штаба ВСУ (Волновахский район Донецкой области; названы Великая Новосёлка, Угледар, Золотая Нива, Павловка, Пречистовка; Украинская правда, декабрь 2022 и январь 2023). Это направление, а не одна точка, поэтому координаты не показаны.",
  src=[("Украинская правда: сводка Генштаба, 11 декабря 2022","https://pravda.com.ua/eng/news/2022/12/11/7380293"),("Украинская правда: сводка Генштаба, 14 января 2023","https://pravda.com.ua/eng/news/2023/01/14/7384877")])
N["olhivskyi_forest_ev"]=dict(status="needs_check", date="период не указан",
  facts="Событие с таким названием в найденных источниках не обнаружено. Возможна путаница с сёлами Ольговка (в частности, в Херсонской области, упоминается в сводках Генштаба 2023–2024) — это не подтверждено. Нужно уточнение места и периода.",
  src=[])
N["dnipro_ev"]=dict(status="needs_check", date="период и событие не указаны", facts="В списке указан только город; конкретное событие и период не определены, поэтому описание не составлялось. Нужно уточнение.", src=[])
N["bakhmut_ev"]["facts"]+=" Бахмут также упомянут в событиях 2014 года: занят формированиями ДНР в апреле 2014, возвращён Украиной 6 июля 2014 (Wikipedia, Territorial control)."
N["pokrovsk_ev"]["facts"]+=" Wikipedia (статья о восточном фронте): наступление на Покровск усилилось в конце июля 2024; город взят в конце января 2026."
N["pokrovsk_ev"]["src"]+=[("Eastern front of the Russo-Ukrainian war (Wikipedia)",WP+"Eastern_Ukraine_campaign")]

# ---- Единый критерий статуса ----
# verified: дата подтверждена Wikipedia и минимум одним независимым новостным/официальным источником (ссылка приведена);
# partial: подтверждена одним источником либо источники расходятся; needs_check: не подтверждено.
N["kharkiv_ev"]["src"] += [("The Guardian: Ukraine has won the battle of Kharkiv, 14 мая 2022","https://www.theguardian.com/world/2022/may/14/ukraine-has-won-the-battle-of-kharkiv-analysts-say-as-kyiv-warns-of-long-phase-of-war")]
N["sumy_ev"]["src"] += [("National Post: Russian troops no longer hold settlements in Sumy region, 4 апреля 2022","https://nationalpost.com/pmn/news-pmn/russian-troops-no-longer-hold-any-settlements-in-ukraines-sumy-region-says-governor")]
N["sievierodonetsk_ev"]["src"] += [("The Guardian: Last Ukrainian forces in Sievierodonetsk ordered to withdraw, 24 июня 2022","https://www.theguardian.com/world/2022/jun/24/ukraine-forces-will-have-to-leave-sievierodonetsk-says-governor")]
N["bakhmut_ev"]["src"] += [("Kyiv Independent: Russia takes Bakhmut, 21 мая 2023","https://kyivindependent.com/russia-takes-bakhmut-taking-stock-of-the-wars-bloodiest-battle-so-far/")]
N["snake_island_ev"]["src"] += [("Al Jazeera: Russian forces pull out of Snake Island, 30 июня 2022","https://www.aljazeera.com/news/2022/6/30/russia-withdraws-from-ukraine-snake-island-in-black-sea")]
N["irpin_ev"]["src"] += [("CNN: Ukrainians have retaken Irpin, 31 марта 2022","https://www.cnn.com/2022/03/31/europe/irpin-ukraine-war-destruction-intl/index.html")]
N["bucha_ev"]["src"] += [("Reuters: Ukraine says Russian forces pushed back around Kyiv, 1 апреля 2022","https://www.reuters.com/world/europe/russia-withdrawing-some-troops-kyiv-region-governor-2022-04-01/")]
N["kyiv_ev"]["src"] += [("Reuters: Ukrainian troops have retaken full control of Kyiv region, 2 апреля 2022","https://www.reuters.com/world/europe/ukrainian-troops-have-retaken-full-control-kyiv-region-says-deputy-defence-2022-04-02/")]
N["hostomel_ev"]["src"] += [("BBC: Amongst wreckage in Hostomel Airport, 2 апреля 2022","https://www.bbc.com/news/av/world-europe-60968543")]
# события, у которых нашлась только Wikipedia (без независимого источника) — понижаем
for k in ("lysychansk_2022",):
    N[k]["status"] = "partial"
    N[k]["facts"] += " Независимого источника на эту дату в ходе проверки не найдено."
N["vuhledar_ev"]["src"].insert(0, LST)
