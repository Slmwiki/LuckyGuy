# Results (simulation, not a hardware measurement)

Air capacity from 802.11 timings, no collisions (estimate from the standard):

| Sensor rate | us/packet | max packets/s per channel |
|---|---|---|
| 1 Mbit/s (default) | 1958 | 511 |
| 6 Mbit/s | 370 | 2706 |
| 24 Mbit/s | 214 | 4684 |


## E1. Channel and load with fixed gateway memory (queue 6, RX 32, TX 32)

50 sensors, a burst of 10 packets at start (jitter 2 ms), then a rate per sensor, 10 s.

| Uplink | Sensor rate | Hz/sensor | Packets | Loss % | Where lost | p50 ms | p99 ms | Air % | Peak gateway queue | Peak sensor queue |
|---|---|---|---|---|---|---|---|---|---|---|
| Wi-Fi, same air | 1 Mbit/s (default) | burst only | 500 | 76.84 (up to 85.6) | gateway queue | 1183.77 | 1311.7 | 92.98 | 6 | 10 |
| Wi-Fi, same air | 1 Mbit/s (default) | 1 | 1000 | 42.72 (up to 44.6) | gateway queue | 2.65 | 1508.8 | 21.0 | 6 | 12 |
| Wi-Fi, same air | 1 Mbit/s (default) | 2 | 1499 | 34.98 (up to 36.9) | gateway queue | 2.73 | 1696.9 | 29.96 | 6 | 13 |
| Wi-Fi, same air | 1 Mbit/s (default) | 5 | 3000 | 38.04 (up to 39.7) | gateway queue | 4.11 | 2912.2 | 61.04 | 6 | 24 |
| Wi-Fi, same air | 1 Mbit/s (default) | 10 | 5500 | 92.74 | gateway queue | 4500.39 | 9363.5 | 94.64 | 6 | 81 |
| Wi-Fi, same air | 1 Mbit/s (default) | 20 | 10500 | 93.61 | gateway queue | 13469.84 | 20568.0 | 94.74 | 6 | 178 |
| Wi-Fi, same air | 6 Mbit/s | burst only | 500 | 82.04 (up to 91.6) | gateway queue | 245.46 | 267.4 | 83.78 | 6 | 10 |
| Wi-Fi, same air | 6 Mbit/s | 1 | 1000 | 39.4 (up to 43.6) | gateway queue | 0.77 | 273.9 | 4.1 | 6 | 11 |
| Wi-Fi, same air | 6 Mbit/s | 2 | 1499 | 29.52 | gateway queue | 0.76 | 273.0 | 5.92 | 6 | 11 |
| Wi-Fi, same air | 6 Mbit/s | 5 | 3000 | 16.39 | gateway queue | 0.77 | 293.4 | 11.62 | 6 | 12 |
| Wi-Fi, same air | 6 Mbit/s | 10 | 5500 | 10.23 | gateway queue | 0.82 | 306.6 | 21.2 | 6 | 14 |
| Wi-Fi, same air | 6 Mbit/s | 20 | 10500 | 8.45 | gateway queue | 1.12 | 94.6 | 41.44 | 6 | 18 |
| Wi-Fi, same air | 24 Mbit/s | burst only | 500 | 81.16 (up to 91.2) | gateway queue | 127.95 | 144.5 | 70.48 | 6 | 10 |
| Wi-Fi, same air | 24 Mbit/s | 1 | 1000 | 38.82 (up to 43.5) | gateway queue | 0.61 | 147.8 | 2.08 | 6 | 11 |
| Wi-Fi, same air | 24 Mbit/s | 2 | 1499 | 28.22 (up to 31.0) | gateway queue | 0.6 | 153.6 | 3.18 | 6 | 11 |
| Wi-Fi, same air | 24 Mbit/s | 5 | 3000 | 14.68 (up to 16.3) | gateway queue | 0.6 | 152.6 | 6.46 | 6 | 11 |
| Wi-Fi, same air | 24 Mbit/s | 10 | 5500 | 8.65 | gateway queue | 0.62 | 145.5 | 11.96 | 6 | 12 |
| Wi-Fi, same air | 24 Mbit/s | 20 | 10500 | 5.59 | gateway queue | 0.68 | 57.5 | 23.22 | 6 | 13 |
| Ethernet | 1 Mbit/s (default) | burst only | 500 | 0.2 | air (sensor retries) | 714.95 | 1250.4 | 93.4 | 1 | 10 |
| Ethernet | 1 Mbit/s (default) | 1 | 1000 | 0.12 | air (sensor retries) | 146.08 | 1377.0 | 19.74 | 1 | 12 |
| Ethernet | 1 Mbit/s (default) | 2 | 1499 | 0.11 | air (sensor retries) | 3.26 | 1557.8 | 28.38 | 1 | 13 |
| Ethernet | 1 Mbit/s (default) | 5 | 3000 | 0.25 | air (sensor retries) | 4.1 | 2293.1 | 56.52 | 1 | 20 |
| Ethernet | 1 Mbit/s (default) | 10 | 5500 | 1.13 | air (sensor retries) | 2170.71 | 7170.7 | 94.84 | 1 | 80 |
| Ethernet | 1 Mbit/s (default) | 20 | 10500 | 1.19 | air (sensor retries) | 8439.03 | 17911.5 | 94.9 | 1 | 184 |
| Ethernet | 6 Mbit/s | burst only | 500 | 0.96 | air (sensor retries) | 138.77 | 249.1 | 84.1 | 1 | 10 |
| Ethernet | 6 Mbit/s | 1 | 1000 | 0.64 | air (sensor retries) | 5.24 | 245.1 | 3.44 | 1 | 11 |
| Ethernet | 6 Mbit/s | 2 | 1499 | 0.37 | air (sensor retries) | 0.61 | 254.2 | 4.84 | 1 | 11 |
| Ethernet | 6 Mbit/s | 5 | 3000 | 0.12 | air (sensor retries) | 0.59 | 262.1 | 9.0 | 1 | 12 |
| Ethernet | 6 Mbit/s | 10 | 5500 | 0.19 | air (sensor retries) | 0.59 | 273.7 | 16.06 | 1 | 14 |
| Ethernet | 6 Mbit/s | 20 | 10500 | 0.15 | air (sensor retries) | 0.62 | 312.1 | 30.46 | 1 | 17 |
| Ethernet | 24 Mbit/s | burst only | 500 | 1.08 | air (sensor retries) | 70.3 | 126.7 | 69.86 | 1 | 10 |
| Ethernet | 24 Mbit/s | 1 | 1000 | 0.52 | air (sensor retries) | 0.63 | 128.6 | 1.5 | 1 | 11 |
| Ethernet | 24 Mbit/s | 2 | 1499 | 0.41 | air (sensor retries) | 0.45 | 126.8 | 2.1 | 1 | 11 |
| Ethernet | 24 Mbit/s | 5 | 3000 | 0.21 | air (sensor retries) | 0.43 | 125.6 | 3.88 | 1 | 11 |
| Ethernet | 24 Mbit/s | 10 | 5500 | 0.14 | air (sensor retries) | 0.43 | 126.0 | 6.88 | 1 | 12 |
| Ethernet | 24 Mbit/s | 20 | 10500 | 0.07 | air (sensor retries) | 0.43 | 125.9 | 12.96 | 1 | 13 |


## E2. Gateway memory on a fixed channel (1 Mbit/s, uplink over Wi-Fi)

| Hz/sensor | Queue, items | Static, B | Loss % | Where lost | p50 ms | p99 ms | Peak queue | Peak bytes in gateway |
|---|---|---|---|---|---|---|---|---|
| 1 | 6 | 1536 | 42.72 (up to 44.6) | gateway queue | 2.65 | 1508.8 | 6 | 6889 |
| 1 | 16 | 4096 | 41.72 (up to 43.6) | gateway queue | 2.65 | 1509.8 | 16 | 7874 |
| 1 | 64 | 16384 | 36.92 (up to 38.8) | gateway queue | 2.72 | 1535.4 | 64 | 12445 |
| 1 | 256 | 65536 | 17.72 (up to 19.6) | gateway queue | 26.17 | 1595.0 | 256 | 30477 |
| 1 | 1024 | 262144 | 0.18 | air (sensor retries) | 999.71 | 1648.4 | 450 | 48290 |
| 5 | 6 | 1536 | 38.04 (up to 39.7) | gateway queue | 4.11 | 2912.2 | 6 | 6864 |
| 5 | 16 | 4096 | 37.7 (up to 39.5) | gateway queue | 4.17 | 2816.2 | 16 | 7852 |
| 5 | 64 | 16384 | 35.99 (up to 37.1) | gateway queue | 4.21 | 3201.5 | 64 | 12526 |
| 5 | 256 | 65536 | 29.16 (up to 30.2) | gateway queue | 4.82 | 3534.0 | 256 | 30483 |
| 5 | 1024 | 262144 | 3.56 (up to 4.6) | gateway queue | 25.48 | 3807.4 | 1024 | 102587 |
| 10 | 6 | 1536 | 92.74 | gateway queue | 4500.39 | 9363.5 | 6 | 6937 |
| 10 | 16 | 4096 | 91.78 | gateway queue | 4703.57 | 9054.3 | 16 | 7818 |
| 10 | 64 | 16384 | 91.89 | gateway queue | 5532.91 | 11009.6 | 64 | 12329 |
| 10 | 256 | 65536 | 88.81 (up to 90.4) | gateway queue | 7810.44 | 13965.9 | 256 | 30413 |
| 10 | 1024 | 262144 | 74.84 (up to 76.4) | gateway queue | 12820.1 | 14221.2 | 1024 | 102421 |


## E3. Gateway CPU (assumption) and batches on forwarding, 5 Hz, queue 64

| Uplink | CPU | Batch up to | Loss % | Where lost | p50 ms | p99 ms | Peak queue |
|---|---|---|---|---|---|---|---|
| Wi-Fi, same air | fast | 1 | 35.99 (up to 37.1) | gateway queue | 4.21 | 3201.5 | 64 |
| Wi-Fi, same air | fast | 20 | 13.15 (up to 18.6) | gateway queue | 7.28 | 3244.0 | 64 |
| Wi-Fi, same air | slow | 1 | 35.44 | gateway queue | 5.31 | 3201.5 | 64 |
| Wi-Fi, same air | slow | 20 | 11.01 (up to 18.7) | gateway queue | 8.31 | 2981.6 | 64 |
| Ethernet | fast | 1 | 0.25 | air (sensor retries) | 4.1 | 2293.1 | 1 |
| Ethernet | fast | 20 | 0.25 | air (sensor retries) | 4.1 | 2293.1 | 1 |
| Ethernet | slow | 1 | 0.25 | air (sensor retries) | 4.97 | 2293.9 | 1 |
| Ethernet | slow | 20 | 0.25 | air (sensor retries) | 4.97 | 2293.9 | 1 |


## E4. Packets ~1 KB (ESP-NOW v2), 1 Hz, queue 64

| Uplink | Sensors | Rate | Loss % | Where lost | p50 ms | p99 ms | Air % | Peak bytes in gateway |
|---|---|---|---|---|---|---|---|---|
| Wi-Fi, same air | 20 | 1 Mbit/s (default) | 20.15 (up to 23.0) | gateway queue | 896.78 | 3341.2 | 44.12 | 101162 |
| Wi-Fi, same air | 20 | 24 Mbit/s | 18.25 (up to 22.2) | gateway queue | 1.1 | 179.9 | 2.84 | 101192 |
| Wi-Fi, same air | 30 | 1 Mbit/s (default) | 45.3 (up to 50.0) | gateway queue | 1616.63 | 6122.6 | 70.38 | 101297 |
| Wi-Fi, same air | 30 | 24 Mbit/s | 24.17 (up to 26.8) | gateway queue | 1.09 | 268.3 | 4.24 | 101212 |
| Wi-Fi, same air | 50 | 1 Mbit/s (default) | 78.86 (up to 86.1) | gateway queue | 10287.21 | 13426.6 | 98.76 | 101249 |
| Wi-Fi, same air | 50 | 24 Mbit/s | 37.1 (up to 41.2) | gateway queue | 1.07 | 426.3 | 6.84 | 101161 |
| Ethernet | 20 | 1 Mbit/s (default) | 0.0 | — | 456.78 | 2870.6 | 41.66 | 1114 |
| Ethernet | 20 | 24 Mbit/s | 0.0 | — | 2.02 | 133.6 | 2.02 | 1114 |
| Ethernet | 30 | 1 Mbit/s (default) | 0.07 | air (sensor retries) | 1171.14 | 5454.9 | 66.74 | 1114 |
| Ethernet | 30 | 24 Mbit/s | 0.03 | air (sensor retries) | 4.43 | 207.7 | 3.1 | 1114 |
| Ethernet | 50 | 1 Mbit/s (default) | 0.58 | air (sensor retries) | 3705.56 | 12477.8 | 98.88 | 1114 |
| Ethernet | 50 | 24 Mbit/s | 0.5 | air (sensor retries) | 16.69 | 363.0 | 5.24 | 1114 |
<!--{"d2": ["ATOM", "NB-esp32"], "d3": ["results", "simulation", "nb-esp32"], "T": {"ver": 1, "owner": "SLM", "nb": "grant", "public": true, "machine_mark": "‡", "fmt": 1, "lang": "en", "title": "Results of the synthetic test of the ESP32 gateway", "chk": "sha256:89F871C633558271"}}-->
