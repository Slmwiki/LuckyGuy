#!/usr/bin/env python3
# ‡ Machine-written code (simulation, not a hardware measurement).
# Author: Claude (Anthropic AI model), author_type AI; commissioned by A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy).
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy)
"""gw_sim.py: discrete-event SIMULATION of an ESP32 gateway under the load of N sensors.

This is not a measurement on hardware and not an emulation. The model is built from:
  * ESP32 datasheet values (ESP32 Series Datasheet v5.3) and ESP-IDF v5.4.2 defaults
    (Kconfig, esp_now.h, esp_wifi.h): see SPEC below, every number names its source;
  * standard IEEE 802.11 timings (DSSS 1 Mbit/s and ERP-OFDM 2.4 GHz);
  * ASSUMPTIONS about the CPU cost of processing a packet on the gateway (not in the datasheet): set by a profile
    and run over a range.

Chain: sensors --(ESP-NOW, shared channel, DCF with collisions and retries)--> ESP32 radio
  -> Wi-Fi RX buffers -> Wi-Fi task (recv cb) -> application queue -> gateway task
  (format check Id(a;b;c+t), time mark into the tail, batch) -> Wi-Fi TX queue
  --(Wi-Fi STA, same channel, same DCF)--> access point -> Raspberry Pi.

Python 3 standard library only. Deterministic for a given seed.
"""
import argparse, heapq, json, math, random, re, sys
from collections import deque

# ---------------------------------------------------------------- datasheet / ESP-IDF
SPEC = {
    "cpu": "2x Xtensa LX6, up to 240 MHz (ESP32 Series Datasheet v5.3)",
    "sram_kb": 520,            # Datasheet v5.3: 520 KB on-chip SRAM
    "wifi": "802.11 b/g/n, 2.4 GHz, up to 150 Mbit/s (Datasheet v5.3)",
    "espnow_default_rate_mbps": 1,       # ESP-IDF esp_now.rst: default bit rate is 1 Mbps
    "espnow_max_data_v1": 250,           # esp_now.h ESP_NOW_MAX_DATA_LEN
    "espnow_max_data_v2": 1470,          # esp_now.h ESP_NOW_MAX_DATA_LEN_V2
    "espnow_frame_overhead": 24 + 1 + 3 + 4 + 7 + 4,  # esp_now.rst frame format = 43 B
    "softap_max_conn": 15,               # esp_wifi.h ESP_WIFI_MAX_CONN_NUM for ESP32 (v5.4.2)
    "softap_default_conn": 10,           # wifi.rst max_connection default
    "wifi_dynamic_rx_buf": 32,           # Kconfig ESP_WIFI_DYNAMIC_RX_BUFFER_NUM default
    "wifi_dynamic_tx_buf": 32,           # Kconfig ESP_WIFI_DYNAMIC_TX_BUFFER_NUM default
    "lwip_udp_recvmbox": 6,              # Kconfig LWIP_UDP_RECVMBOX_SIZE default (range 6..64)
    "espnow_example_queue": 6,           # examples/wifi/espnow ESPNOW_QUEUE_SIZE
    "udp_frame_overhead": 24 + 4 + 8 + 20 + 8,  # 802.11 hdr+FCS, LLC/SNAP, IPv4, UDP = 64 B
}

# IEEE 802.11 timings (us). DSSS: long preamble 192 us; OFDM: preamble 20 us, symbol 4 us,
# signal extension 6 us (2.4 GHz). ACK 14 B.
def phy(name):
    if name == "eth100":  # wired uplink (the ESP32 has an Ethernet MAC, Datasheet v5.3): no air
        return dict(name=name, kind="eth", rate=100, slot=0, sifs=0, cwmin=0, cwmax=0)
    if name == "dsss1":
        return dict(name=name, kind="dsss", rate=1, slot=20, sifs=10, cwmin=31, cwmax=1023)
    r = int(name.replace("ofdm", ""))
    return dict(name=name, kind="ofdm", rate=r, slot=9, sifs=10, cwmin=15, cwmax=1023)

def airtime(p, nbytes):
    if p["kind"] == "eth":
        return (nbytes + 38) * 8 / p["rate"]  # preamble + IFG + Ethernet header
    if p["kind"] == "dsss":
        return 192 + nbytes * 8 / p["rate"]
    return 20 + math.ceil((16 + 6 + 8 * nbytes) / (4 * p["rate"])) * 4 + 6

def ack_time(p):
    if p["kind"] == "dsss":
        return 192 + 14 * 8
    return airtime(dict(p, rate=min(p["rate"], 24)), 14)

RETRY_LIMIT = 7  # dot11ShortRetryLimit

# ---------------------------------------------------------------- atom packets
ATOM_RE = re.compile(r'^([^()]+)\(([^;]*);([^;]*);([^+]*)\+(\{.*\})\)$')
KINDS = [("temp", "C"), ("hum", "pct"), ("lux", "lx"), ("co2", "ppm"), ("door", "bool")]

def make_packet(rng, sid, seq, lo, hi):
    k, unit = KINDS[sid % len(KINDS)]
    val = f"{rng.uniform(0, 1000):.2f}"
    base = f'S{sid:02d}({k};{val};{unit}+{{"n":{seq},"v":1}})'
    target = rng.randint(lo, hi)
    if len(base.encode()) < target:  # pad to the target size with a config field in the tail
        pad = target - len(base.encode()) - len(',"cfg":""')
        if pad > 0:
            base = base[:-2] + ',"cfg":"' + "x" * pad + '"})'
    return base

def gateway_stamp(pkt, ts):
    m = ATOM_RE.match(pkt)
    if not m:
        return None  # • invalid packet: goes to LOG, not forwarded
    return pkt[:-2] + f',"ts":"{ts}"' + "})"

# ---------------------------------------------------------------- CPU profiles (ASSUMPTIONS)
CPU = {
    # c_rx: Wi-Fi task + recv cb (copy into the queue); c_app: parse + time mark;
    # c_send: send call (sendto/lwIP) per batch. Microseconds at 240 MHz. Not from the datasheet.
    "fast": dict(c_rx=30, c_app=30, c_send=120),
    "slow": dict(c_rx=150, c_app=300, c_send=600),
}

# ---------------------------------------------------------------- simulator
class Sta:
    __slots__ = ("sid", "q", "cw", "att", "rem", "fire", "phy", "is_gw")
    def __init__(self, sid, p, is_gw=False):
        self.sid, self.phy, self.is_gw = sid, p, is_gw
        self.q, self.cw, self.att, self.rem, self.fire = deque(), p["cwmin"], 0, None, None

def run(cfg):
    rng = random.Random(cfg["seed"])
    ps, pu = phy(cfg["sensor_phy"]), phy(cfg["uplink_phy"])
    slot = max(ps["slot"], pu["slot"]); sifs = 10; difs = sifs + 2 * slot
    cpu = CPU[cfg["cpu"]]
    N, T = cfg["sensors"], cfg["duration_s"] * 1e6
    ovh_s = SPEC["espnow_frame_overhead"] if cfg["transport"] == "espnow" else SPEC["udp_frame_overhead"]
    ovh_u = SPEC["udp_frame_overhead"]

    ev, seqc = [], [0]
    def push(t, kind, data=None):
        seqc[0] += 1; heapq.heappush(ev, (t, seqc[0], kind, data))

    sensors = [Sta(i, ps) for i in range(N)]
    gw = Sta(N, pu, is_gw=True)
    wired = pu["kind"] == "eth"
    stas = sensors if wired else sensors + [gw]
    eth = dict(busy=False)
    pkts = {}  # id -> dict(gen, size, sid, phase)
    st = dict(gen=0, delivered=0, drop_sensor_retry=0, drop_rx_buf=0, drop_app_q=0,
              drop_uplink_retry=0, drop_bad_format=0, collisions=0, tx_ok=0, busy_us=0.0,
              peak_rx_buf=0, peak_sensor_q=0, peak_app_q=0, peak_tx_q=0, peak_bytes=0, burst_done_t=None)
    lat, lat_burst = [], []
    chan = dict(busy=False, token=0)
    gwst = dict(rx_in_use=0, rx_bytes=0, wq=deque(), wbusy=False, appq=deque(), app_bytes=0,
                abusy=False, batch=[], batch_bytes=0, blocked=None, txq_bytes=0)
    burst_ids = set()

    # --- load generation: simultaneous start (jitter), a burst, then periodic
    pid = 0
    for s in sensors:
        t0 = rng.uniform(0, cfg["start_jitter_ms"] * 1e3)
        seq = 0
        for _ in range(cfg["burst"]):
            pkt = make_packet(rng, s.sid, seq, cfg["size_lo"], cfg["size_hi"]); seq += 1
            pkts[pid] = dict(gen=t0, sid=s.sid, pkt=pkt, phase="burst"); burst_ids.add(pid)
            push(t0, "gen", pid); pid += 1
        if cfg["rate_hz"] > 0:
            per = 1e6 / cfg["rate_hz"]
            t = t0 + rng.uniform(0, per)
            while t < T:
                pkt = make_packet(rng, s.sid, seq, cfg["size_lo"], cfg["size_hi"]); seq += 1
                pkts[pid] = dict(gen=t, sid=s.sid, pkt=pkt, phase="steady")
                push(t, "gen", pid); pid += 1
                t += per
    st["gen"] = pid
    burst_left = [len(burst_ids)]

    def finish_burst(p, now):
        if p in burst_ids:
            burst_left[0] -= 1
            if burst_left[0] == 0:
                st["burst_done_t"] = now

    def mem_now():
        return gwst["rx_bytes"] + gwst["app_bytes"] + gwst["batch_bytes"] + gwst["txq_bytes"]

    def note_mem():
        st["peak_rx_buf"] = max(st["peak_rx_buf"], gwst["rx_in_use"])
        st["peak_app_q"] = max(st["peak_app_q"], len(gwst["appq"]))
        st["peak_tx_q"] = max(st["peak_tx_q"], len(gw.q))
        st["peak_bytes"] = max(st["peak_bytes"], mem_now())

    # --- channel (simplified DCF: shared slot counter, collision when slots coincide)
    def new_backoff(s):
        s.rem = rng.randint(0, s.cw)

    def arm(now):
        if chan["busy"]:
            return
        cands = [s for s in stas if s.q]
        if not cands:
            return
        for s in cands:
            if s.rem is None: new_backoff(s)
            if s.fire is None: s.fire = now + difs + s.rem * slot
        tmin = min(s.fire for s in cands)
        chan["token"] += 1
        push(tmin, "tx", chan["token"])

    def eth_kick(now):
        if not eth["busy"] and gw.q:
            eth["busy"] = True
            push(now + airtime(pu, gw.q[0]["air"]), "eth_end", None)

    def on_eth_end(now, _):
        eth["busy"] = False
        on_tx_end_gw_ok(now)
        eth_kick(now)

    def on_tx_end_gw_ok(now):
        f = gw.q.popleft(); st["tx_ok"] += 1
        gwst["txq_bytes"] -= f["air"]
        for p in f["ids"]:
            st["delivered"] += 1
            d = (now - pkts[p]["gen"]) / 1e3
            lat.append(d)
            if p in burst_ids: lat_burst.append(d)
            finish_burst(p, now)
        if gwst["blocked"] is not None:
            fr = gwst["blocked"]; gwst["blocked"] = None
            push_gw_tx(fr, now)

    def enqueue_mac(s, frame, now):
        if not s.is_gw and len(s.q) >= st["peak_sensor_q"]:
            st["peak_sensor_q"] = len(s.q) + 1
        if s.is_gw and wired:
            s.q.append(frame); eth_kick(now); return
        s.q.append(frame)
        if len(s.q) == 1:
            s.att, s.cw = 0, s.phy["cwmin"]; new_backoff(s); s.fire = None
        arm(now)

    def on_tx(now, token):
        if token != chan["token"] or chan["busy"]:
            return
        cands = [s for s in stas if s.q and s.fire is not None]
        if not cands:
            return
        tmin = min(s.fire for s in cands)
        txers = [s for s in cands if s.fire - tmin < slot]
        for s in cands:
            if s not in txers:
                s.rem = max(0, round((s.fire - now) / slot))
            s.fire = None
        chan["busy"] = True
        if len(txers) == 1:
            s = txers[0]; f = s.q[0]
            dur = airtime(s.phy, f["air"]) + sifs + ack_time(s.phy)
            push(now + dur, "tx_end", ("ok", [s]))
        else:
            st["collisions"] += 1
            dur = max(airtime(s.phy, s.q[0]["air"]) for s in txers) + sifs + ack_time(ps)
            push(now + dur, "tx_end", ("coll", txers))
        st["busy_us"] += dur

    def on_tx_end(now, data):
        res, txers = data
        chan["busy"] = False
        for s in txers:
            if res == "ok":
                s.att, s.cw = 0, s.phy["cwmin"]; new_backoff(s)
                if s.is_gw:
                    on_tx_end_gw_ok(now)  # a place in the TX queue is free
                else:
                    f = s.q.popleft(); st["tx_ok"] += 1
                    gw_radio_rx(f, now)
            else:
                s.att += 1
                if s.att >= RETRY_LIMIT:
                    f = s.q.popleft()
                    if s.is_gw:
                        gwst["txq_bytes"] -= f["air"]
                        st["drop_uplink_retry"] += len(f["ids"])
                        for p in f["ids"]: finish_burst(p, now)
                        if gwst["blocked"] is not None:
                            fr = gwst["blocked"]; gwst["blocked"] = None
                            push_gw_tx(fr, now)
                    else:
                        st["drop_sensor_retry"] += 1; finish_burst(f["ids"][0], now)
                    s.att, s.cw = 0, s.phy["cwmin"]
                else:
                    s.cw = min(2 * s.cw + 1, s.phy["cwmax"])
                new_backoff(s)
        arm(now)

    # --- gateway
    def gw_radio_rx(f, now):
        p = f["ids"][0]
        if gwst["rx_in_use"] >= cfg["rx_buf"]:
            st["drop_rx_buf"] += 1; finish_burst(p, now); return
        gwst["rx_in_use"] += 1; gwst["rx_bytes"] += f["air"]
        gwst["wq"].append(f); note_mem()
        if not gwst["wbusy"]: start_wifi_task(now)

    def start_wifi_task(now):
        if gwst["wq"]:
            gwst["wbusy"] = True; push(now + cpu["c_rx"], "w_done", gwst["wq"].popleft())
        else:
            gwst["wbusy"] = False

    def on_w_done(now, f):
        gwst["rx_in_use"] -= 1; gwst["rx_bytes"] -= f["air"]
        p = f["ids"][0]
        if len(gwst["appq"]) >= cfg["app_q"]:
            st["drop_app_q"] += 1; finish_burst(p, now)
        else:
            gwst["appq"].append(p); gwst["app_bytes"] += len(pkts[p]["pkt"].encode()); note_mem()
            if not gwst["abusy"] and gwst["blocked"] is None: start_app(now)
        start_wifi_task(now)

    def start_app(now):
        if gwst["blocked"] is not None:
            gwst["abusy"] = False; return
        if gwst["appq"]:
            p = gwst["appq"].popleft(); gwst["app_bytes"] -= len(pkts[p]["pkt"].encode())
            gwst["abusy"] = True; push(now + cpu["c_app"], "a_done", p)
        elif gwst["batch"]:
            flush(now)
        else:
            gwst["abusy"] = False

    def on_a_done(now, p):
        ts = f"{int(now):017d}"  # gateway time mark (in the simulation: model time, us)
        out = gateway_stamp(pkts[p]["pkt"], ts)
        if out is None:
            st["drop_bad_format"] += 1; finish_burst(p, now); start_app(now); return
        n = len(out.encode())
        if gwst["batch"] and gwst["batch_bytes"] + n + 1 > cfg["batch_bytes"]:
            flush(now, then=(p, n)); return
        gwst["batch"].append(p); gwst["batch_bytes"] += n + 1; note_mem()
        if len(gwst["batch"]) >= cfg["batch_max"]:
            flush(now)
        else:
            start_app(now)

    def flush(now, then=None):
        ids, b = gwst["batch"], gwst["batch_bytes"]
        gwst["batch"], gwst["batch_bytes"] = [], 0
        gwst["abusy"] = True
        push(now + cpu["c_send"], "s_done", (ids, b, then))

    def on_s_done(now, data):
        ids, b, then = data
        fr = dict(ids=ids, air=b + ovh_u)
        if then is not None:
            p, n = then; gwst["batch"].append(p); gwst["batch_bytes"] += n + 1
        push_gw_tx(fr, now)
        if gwst["blocked"] is None:
            start_app(now)
        else:
            gwst["abusy"] = False

    def push_gw_tx(fr, now):
        if len(gw.q) >= cfg["tx_buf"]:
            gwst["blocked"] = fr; return  # the gateway task waits for space (back pressure)
        gwst["txq_bytes"] += fr["air"]; enqueue_mac(gw, fr, now); note_mem()
        if not gwst["abusy"]: start_app(now)

    # --- event loop
    H = {"tx": on_tx, "tx_end": on_tx_end, "w_done": on_w_done, "a_done": on_a_done,
         "s_done": on_s_done, "eth_end": on_eth_end}
    tlast = 0
    while ev:
        t, _, kind, data = heapq.heappop(ev)
        tlast = t
        if kind == "gen":
            p = data
            f = dict(ids=[p], air=len(pkts[p]["pkt"].encode()) + ovh_s)
            enqueue_mac(sensors[pkts[p]["sid"]], f, t)
        else:
            H[kind](t, data)

    lat.sort(); lat_burst.sort()
    def pct(a, q):
        return round(a[min(len(a) - 1, int(q * len(a)))], 2) if a else None
    lost = st["gen"] - st["delivered"]
    return dict(
        cfg=cfg, generated=st["gen"], delivered=st["delivered"], lost=lost,
        loss_pct=round(100 * lost / st["gen"], 3) if st["gen"] else 0,
        drops=dict(sensor_retry=st["drop_sensor_retry"], rx_buf=st["drop_rx_buf"],
                   app_q=st["drop_app_q"], uplink_retry=st["drop_uplink_retry"],
                   bad_format=st["drop_bad_format"]),
        lat_ms=dict(p50=pct(lat, .5), p95=pct(lat, .95), p99=pct(lat, .99), max=pct(lat, 1)),
        burst_lat_ms=dict(p50=pct(lat_burst, .5), p99=pct(lat_burst, .99), max=pct(lat_burst, 1)),
        burst_drain_ms=round(st["burst_done_t"] / 1e3, 1) if st["burst_done_t"] else None,
        peak=dict(rx_buf=st["peak_rx_buf"], app_q=st["peak_app_q"], tx_q=st["peak_tx_q"],
                  queue_bytes=st["peak_bytes"], sensor_q=st["peak_sensor_q"]),
        collisions=st["collisions"], channel_util_pct=round(100 * st["busy_us"] / max(tlast, 1), 1),
        sim_end_ms=round(tlast / 1e3, 1))

DEFAULT = dict(seed=1, sensors=50, transport="espnow", sensor_phy="dsss1", uplink_phy="ofdm54",
               cpu="fast", duration_s=10, start_jitter_ms=2, burst=10, rate_hz=1,
               size_lo=66, size_hi=121, rx_buf=SPEC["wifi_dynamic_rx_buf"],
               app_q=SPEC["espnow_example_queue"], tx_buf=SPEC["wifi_dynamic_tx_buf"],
               batch_max=1, batch_bytes=1400)

if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    for k, v in DEFAULT.items():
        ap.add_argument("--" + k, type=type(v), default=v)
    a = vars(ap.parse_args())
    print(json.dumps(run(a), ensure_ascii=False, indent=1))
