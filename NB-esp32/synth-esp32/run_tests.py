#!/usr/bin/env python3
# ‡ Machine-written code (simulation, not a hardware measurement).
# Author: Claude (Anthropic AI model), author_type AI; commissioned by A. Lunev.
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 A. Lunev
"""run_tests.py — прогон набора сценариев gw_sim.py (СИМУЛЯЦИЯ, не замер железа).

Запуск:  python3 run_tests.py            -> results.json, results.md рядом со скриптом
Каждая конфигурация прогоняется на SEEDS сидах; в таблицах: средние потери, худший p99/макс.
"""
import json, os, statistics, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gw_sim import run, DEFAULT, SPEC, CPU, phy, airtime, ack_time

SEEDS = [1, 2, 3, 4, 5]
ITEM_BYTES = 256  # элемент очереди приложения: буфер 250 B (ESP-NOW v1) + длина/метка

def agg(cfg):
    rs = [run(dict(DEFAULT, **cfg, seed=s)) for s in SEEDS]
    m = lambda f: round(statistics.mean(f(r) for r in rs), 2)
    w = lambda f: round(max(f(r) for r in rs), 1)
    drops = {k: sum(r["drops"][k] for r in rs) for k in rs[0]["drops"]}
    return dict(cfg=cfg, gen=rs[0]["generated"], loss_pct=m(lambda r: r["loss_pct"]),
                loss_pct_max=w(lambda r: r["loss_pct"]), drops_sum=drops,
                p50=m(lambda r: r["lat_ms"]["p50"] or 0), p99=w(lambda r: r["lat_ms"]["p99"] or 0),
                lat_max=w(lambda r: r["lat_ms"]["max"] or 0),
                drain_ms=w(lambda r: r["burst_drain_ms"] or 0),
                peak_app_q=max(r["peak"]["app_q"] for r in rs),
                peak_tx_q=max(r["peak"]["tx_q"] for r in rs),
                peak_rx_buf=max(r["peak"]["rx_buf"] for r in rs),
                peak_bytes=max(r["peak"]["queue_bytes"] for r in rs),
                peak_sensor_q=max(r["peak"]["sensor_q"] for r in rs),
                util=m(lambda r: r["channel_util_pct"]),
                app_q_alloc=cfg.get("app_q", DEFAULT["app_q"]) * ITEM_BYTES)

def where(d):
    top = max(d, key=d.get)
    return "—" if d[top] == 0 else {"sensor_retry": "эфир (повторы датчика)", "rx_buf": "RX-буферы",
            "app_q": "очередь шлюза", "uplink_retry": "эфир (аплинк)", "bad_format": "формат"}[top]

def table(rows, cols):
    h = "| " + " | ".join(c[0] for c in cols) + " |\n|" + "---|" * len(cols) + "\n"
    return h + "".join("| " + " | ".join(str(c[1](r)) for c in cols) + " |\n" for r in rows)

PHYS = {"dsss1": "1 Мбит/с (по умолч.)", "ofdm6": "6 Мбит/с", "ofdm24": "24 Мбит/с"}
UPS = {"ofdm54": "Wi-Fi, тот же эфир", "eth100": "Ethernet"}

def main():
    out, md = {}, []
    # аналитика по таймингам 802.11: эфирное время одного пакета датчика (без коллизий)
    cap = {}
    for p in PHYS:
        P = phy(p); avg = (66 + 121) / 2 + SPEC["espnow_frame_overhead"]
        t = P["sifs"] + 2 * P["slot"] + P["cwmin"] / 2 * P["slot"] + airtime(P, avg) + P["sifs"] + ack_time(P)
        cap[p] = dict(us_per_pkt=round(t), max_pkt_s=round(1e6 / t))
    out["capacity_estimate"] = cap

    # E1: канал x нагрузка, память шлюза фиксирована (очередь 6, RX 32, TX 32)
    e1 = []
    for up in ["ofdm54", "eth100"]:
        for p in PHYS:
            for r in [0, 1, 2, 5, 10, 20]:
                e1.append(agg(dict(sensor_phy=p, uplink_phy=up, rate_hz=r)))
    out["E1_channel_x_load"] = e1
    # E2: память шлюза при фиксированном канале (1 Мбит/с, аплинк по Wi-Fi)
    e2 = []
    for r in [1, 5, 10]:
        for q in [6, 16, 64, 256, 1024]:
            e2.append(agg(dict(rate_hz=r, app_q=q)))
    out["E2_memory"] = e2
    # E3: CPU-профиль (допущение) и пачки на пересылке
    e3 = []
    for up in ["ofdm54", "eth100"]:
        for c in CPU:
            for b in [1, 20]:
                e3.append(agg(dict(rate_hz=5, uplink_phy=up, cpu=c, batch_max=b, app_q=64)))
    out["E3_cpu_batch"] = e3
    # E4: сверка с описанием Andrea: 20/30 датчиков по ~1 КБ (ESP-NOW v2 до 1470 B)
    e4 = []
    for up in ["ofdm54", "eth100"]:
        for n in [20, 30, 50]:
            for p in ["dsss1", "ofdm24"]:
                e4.append(agg(dict(sensors=n, size_lo=1000, size_hi=1024, sensor_phy=p, rate_hz=1,
                                   uplink_phy=up, app_q=64)))
    out["E4_1kb"] = e4

    json.dump(dict(spec=SPEC, cpu_profiles=CPU, seeds=SEEDS, default=DEFAULT, **out),
              open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "results.json"), "w"),
              ensure_ascii=False, indent=1)

    L = lambda r: f'{r["loss_pct"]}' + (f' (до {r["loss_pct_max"]})' if r["loss_pct_max"] - r["loss_pct"] >= 1 else "")
    md.append("# Результаты (симуляция, не замер железа)\n")
    md.append("Эфирная ёмкость по таймингам 802.11, без коллизий (оценка по стандарту):\n")
    md.append(table([dict(p=k, **v) for k, v in cap.items()],
                    [("Скорость датчиков", lambda r: PHYS[r["p"]]), ("мкс/пакет", lambda r: r["us_per_pkt"]),
                     ("макс. пакетов/с на канал", lambda r: r["max_pkt_s"])]))
    md.append("\n## E1. Канал и нагрузка при фиксированной памяти шлюза (очередь 6, RX 32, TX 32)\n")
    md.append("50 датчиков, пачка 10 пакетов на старте (джиттер 2 мс), затем частота на датчик, 10 с.\n")
    md.append(table(e1, [("Аплинк", lambda r: UPS[r["cfg"]["uplink_phy"]]),
                         ("Скорость датчиков", lambda r: PHYS[r["cfg"]["sensor_phy"]]),
                         ("Гц/датчик", lambda r: r["cfg"]["rate_hz"] or "только пачка"),
                         ("Пакетов", lambda r: r["gen"]), ("Потери %", L),
                         ("Где теряется", lambda r: where(r["drops_sum"])),
                         ("p50 мс", lambda r: r["p50"]), ("p99 мс", lambda r: r["p99"]),
                         ("Эфир %", lambda r: r["util"]), ("Пик очереди шлюза", lambda r: r["peak_app_q"]),
                         ("Пик очереди датчика", lambda r: r["peak_sensor_q"])]))
    md.append("\n## E2. Память шлюза при фиксированном канале (1 Мбит/с, аплинк по Wi-Fi)\n")
    md.append(table(e2, [("Гц/датчик", lambda r: r["cfg"]["rate_hz"]), ("Очередь, элементов", lambda r: r["cfg"]["app_q"]),
                         ("Статически, Б", lambda r: r["app_q_alloc"]), ("Потери %", L),
                         ("Где теряется", lambda r: where(r["drops_sum"])),
                         ("p50 мс", lambda r: r["p50"]), ("p99 мс", lambda r: r["p99"]),
                         ("Пик очереди", lambda r: r["peak_app_q"]), ("Пик байт в шлюзе", lambda r: r["peak_bytes"])]))
    md.append("\n## E3. CPU шлюза (допущение) и пачки на пересылке, 5 Гц, очередь 64\n")
    md.append(table(e3, [("Аплинк", lambda r: UPS[r["cfg"]["uplink_phy"]]), ("CPU", lambda r: r["cfg"]["cpu"]),
                         ("Пачка до", lambda r: r["cfg"]["batch_max"]), ("Потери %", L),
                         ("Где теряется", lambda r: where(r["drops_sum"])),
                         ("p50 мс", lambda r: r["p50"]), ("p99 мс", lambda r: r["p99"]),
                         ("Пик очереди", lambda r: r["peak_app_q"])]))
    md.append("\n## E4. Пакеты ~1 КБ (ESP-NOW v2), 1 Гц, очередь 64\n")
    md.append(table(e4, [("Аплинк", lambda r: UPS[r["cfg"]["uplink_phy"]]), ("Датчиков", lambda r: r["cfg"]["sensors"]), ("Скорость", lambda r: PHYS[r["cfg"]["sensor_phy"]]),
                         ("Потери %", L), ("Где теряется", lambda r: where(r["drops_sum"])),
                         ("p50 мс", lambda r: r["p50"]), ("p99 мс", lambda r: r["p99"]),
                         ("Эфир %", lambda r: r["util"]), ("Пик байт в шлюзе", lambda r: r["peak_bytes"])]))
    body = "\n".join(md).rstrip("\n")
    tail = {"d2": ["ATOM", "NB-esp32"], "d3": ["results", "simulation", "nb-esp32"],
            "T": {"ver": 1, "owner": "SLM", "nb": "grant", "public": True, "machine_mark": "‡", "fmt": 1,
                  "title": "Результаты синтетического теста шлюза ESP32"}}
    # chk по формуле .t.md: id = имя файла, content = текст до перевода строки перед хвостом
    o = {"id": "results.md", "title": tail["T"]["title"], "tags": tail["d3"], "content": body, "links": tail["d2"]}
    import hashlib
    tail["T"]["chk"] = "sha256:" + hashlib.sha256(json.dumps(o, separators=(",", ":"),
                                                             ensure_ascii=False).encode("utf-8")).hexdigest()[:16].upper()
    open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "results.md"), "w", encoding="utf-8").write(
        body + "\n<!--" + json.dumps(tail, ensure_ascii=False) + "-->\n")
    print("\n".join(md))

if __name__ == "__main__":
    main()
