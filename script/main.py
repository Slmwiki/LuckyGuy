# ‡ NB-gateway for ESP32 (MicroPython): sensors --ESP-NOW--> gateway --UART--> Raspberry Pi.
# Author: Claude (Anthropic AI model), author_type AI; commissioned by A. Lunev.
# ‡ Machine-written code. NOT run on ESP32 hardware (no board available); see README "Not verified".
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 A. Lunev

import time
import network
import espnow
import binascii
from machine import UART, RTC
from nbgw import Gateway, parse

# ---- config: the tail of the atom in config.t (one line), read from the end
with open("config.t") as f:
    _, _, _, _, CFG = parse(f.read().strip())

rtc = RTC()
_set = [False]  # RTC set by Pi?


def clock():
    # ts in the T.mod form YYYYMMDDhhmmssmmm; until Pi sets the clock: "boot+<ms>"
    if not _set[0]:
        return "boot+%d" % time.ticks_ms()
    y, mo, d, _, h, mi, s, us = rtc.datetime()
    return "%04d%02d%02d%02d%02d%02d%03d" % (y, mo, d, h, mi, s, us // 1000)


def set_clock(now):
    # now = "YYYYMMDDhhmmssmmm" from Pi
    n = [int(now[0:4]), int(now[4:6]), int(now[6:8]), int(now[8:10]),
         int(now[10:12]), int(now[12:14]), int(now[14:17] or 0)]
    rtc.datetime((n[0], n[1], n[2], 0, n[3], n[4], n[5], n[6] * 1000))
    _set[0] = True


gw = Gateway(CFG, clock)

# ---- radio: STA interface only for ESP-NOW, no AP connection; uplink is NOT on the air
sta = network.WLAN(network.STA_IF)
sta.active(True)
sta.config(channel=int(CFG.get("ch", 1)))
en = espnow.ESPNow()
en.active(True)
en.config(rxbuf=int(CFG.get("rxbuf", 64 * 260)))  # driver buffer ~ 64 packets of <=250 B

# ---- wire to Pi
uart = UART(int(CFG.get("uart", 2)), baudrate=int(CFG.get("baud", 921600)),
            tx=int(CFG.get("tx", 17)), rx=int(CFG.get("rx", 16)), txbuf=4096, rxbuf=1024)
uart.write(gw.cfg["id"] + "(boot;" + binascii.hexlify(sta.config("mac")).decode()
           + ";" + str(gw.cfg["q"]) + "+" + '{"ts":"' + clock() + '"})\n')

_line = b""
_t_stat = time.ticks_ms()

while True:
    # 1. radio -> queue (wait at most 10 ms so the wire side keeps moving)
    mac, msg = en.irecv(10)
    while msg:
        gw.handle(bytes(msg), binascii.hexlify(mac).decode())
        mac, msg = en.irecv(0)

    # 2. queue -> wire
    gw.drain(uart.write)

    # 3. control lines from Pi: NB-gw(...+{"now":"...", ...})
    if uart.any():
        _line += uart.read()
        while b"\n" in _line:
            ln, _line = _line.split(b"\n", 1)
            try:
                T = gw.control(ln.decode().strip())
                if "now" in T:
                    set_clock(T["now"])
                if "ch" in T:
                    sta.config(channel=int(T["ch"]))
            except Exception as e:
                gw._log("ctl:" + str(e), ln.decode("utf-8", "ignore")[:64])
        if len(_line) > 512:
            _line = b""

    # 4. stat atom
    if gw.cfg["stat_s"] and time.ticks_diff(time.ticks_ms(), _t_stat) > gw.cfg["stat_s"] * 1000:
        _t_stat = time.ticks_ms()
        uart.write(gw.stat() + "\n")
