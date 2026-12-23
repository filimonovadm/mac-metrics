# Температура Mac и программы в Grafana

Показывает в Grafana то, чего нет в стандартной интеграции macOS:

- **температуру** чипа (самая горячая точка и средняя), SSD и батареи;
- **какие программы** грузят процессор и занимают память.

Работает на Apple Silicon, без `sudo`. Раз в минуту запускается на доли секунды.

![Дашборд «Мой Mac» в Grafana](docs/dashboard.jpg)

*Mac temperature sensors and top apps for Grafana via Alloy's textfile collector. Apple Silicon, no sudo.*

## Как это устроено

```
датчики + ps  →  out/mac.prom  →  Grafana Alloy  →  Grafana
```

| Файл | Зачем нужен |
|---|---|
| `grafana-mac-temperature-and-apps.sh` | собирает показания и пишет их в `out/mac.prom` |
| `read-temperature-sensors.m` | исходник программы, которая читает датчики |
| `install.sh` / `uninstall.sh` | ставит в автозапуск и убирает оттуда |
| `alloy/config-example.alloy` | пример настроек Alloy |
| `grafana/dashboard.json` | готовый дашборд со скриншота |

## Установка

Нужны Mac на Apple Silicon, [Grafana Alloy](https://grafana.com/docs/alloy/latest/) и инструменты Xcode (`xcode-select --install`).

1. Запустите установку из папки проекта:

   ```sh
   ./install.sh
   ```

   Папку после этого не перемещайте. Если переместили, запустите `install.sh` ещё раз.

2. Добавьте папку `out` в настройки Alloy (полный пример в `alloy/config-example.alloy`):

   ```alloy
   prometheus.exporter.unix "mac" {
     textfile {
       directory = "/Users/ИМЯ/Projects/mac-metrics/out"
     }
   }
   ```

   Если в вашем конфиге есть фильтр метрик с `action = "keep"`, добавьте в него `mac_.*`.

3. Перезапустите Alloy. Для версии из Homebrew: `brew services restart alloy`.

4. Импортируйте дашборд: в Grafana откройте **Dashboards → New → Import**, загрузите `grafana/dashboard.json` и выберите свой источник Prometheus.

   Дашборд настроен под M4 с 10 ядрами. На другом Mac поправьте:
   - «Загрузка ядер сейчас» и строка под ней: ядра 0–5 считаются экономными (Э), 6–9 быстрыми (Б);
   - «Что грузит процессор»: деление на 10, это число ядер;
   - «Занято на диске»: размер системы задан числом `53942980608` байт.

## Метрики

| Метрика | Метка | Что значит |
|---|---|---|
| `mac_temperature_celsius` | `sensor`: `chip_max`, `chip_avg`, `ssd`, `battery` | температура, °C |
| `mac_process_cpu_percent` | `program` | загрузка, 100 = одно ядро целиком |
| `mac_process_memory_bytes` | `program` | память программы вместе с помощниками |

Примеры запросов:

```promql
# Самая горячая точка чипа
max(mac_temperature_celsius{sensor="chip_max"})

# Семь программ, которые больше всего грузят процессор (доля от 10 ядер)
topk(7, mac_process_cpu_percent) / 10
```

## Что нужно знать

- **Температуры по ядрам нет.** Apple не документирует, какой датчик к какому ядру относится.
- **Датчики читаются через закрытый интерфейс Apple** (IOHID). После обновления macOS он может измениться. Проверено на M4 и macOS 27.2.
- **Память посчитана приблизительно:** общая память нескольких процессов учитывается по разу для каждого.
- **Названия программ уходят туда, куда их отправляет ваш Alloy.** Пути, аргументы и файлы не собираются.

## Удаление

```sh
./uninstall.sh
```

## Лицензия

[MIT](LICENSE)
