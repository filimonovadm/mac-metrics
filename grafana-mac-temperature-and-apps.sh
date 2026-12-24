#!/bin/sh
# Writes temperatures and top apps for the Alloy textfile collector, once a minute.
# Started by ~/Library/LaunchAgents/com.user.grafana-mac-temperature-and-apps.plist
export LC_ALL=C
cd "$(dirname "$0")" || exit 1
mkdir -p out || exit 1
T=out/.mac.tmp
# Read sensors first: a pipeline would hide the reader's exit status.
rc=0
temps=$(./read-temperature-sensors) || {
  echo "read-temperature-sensors failed with status $?" >&2
  temps=
  rc=1
}
{
  printf '%s\n' "$temps" | awk -F'\t' '
    $2 < 1 || $2 > 130 { next }
    $1 ~ /tdie/ { n++; s += $2; if ($2 > m) m = $2 }
    $1 ~ /^NAND/ { if ($2 > d) d = $2 }
    $1 ~ /battery/ { if ($2 > b) b = $2 }
    END {
      print "# TYPE mac_temperature_celsius gauge"
      if (n) { printf "mac_temperature_celsius{sensor=\"chip_max\"} %.1f\nmac_temperature_celsius{sensor=\"chip_avg\"} %.1f\n", m, s/n }
      if (d) printf "mac_temperature_celsius{sensor=\"ssd\"} %.1f\n", d
      if (b) printf "mac_temperature_celsius{sensor=\"battery\"} %.1f\n", b
    }'
  # App name only, no paths or arguments; helpers are summed into their app.
  ps -Axo pcpu=,rss=,comm= | awk '
    { c = $1; r = $2; $1 = ""; $2 = ""; sub(/^ +/, ""); p = $0
      if (match(p, /[^\/]+\.app\//)) p = substr(p, RSTART, RLENGTH - 5); else sub(/^.*\//, "", p)
      gsub(/[\\"]/, "", p); if (p == "") next
      cpu[p] += c; mem[p] += r * 1024 }
    function top(a, k,   i, x, best, done) {
      for (i = 0; i < k; i++) { best = ""; for (x in a) if (!(x in done) && (best == "" || a[x] > a[best])) best = x; if (best == "") return; done[best] = 1; keep[best] = 1 } }
    END { top(cpu, 10); top(mem, 10)
      print "# TYPE mac_process_cpu_percent gauge"; for (x in keep) printf "mac_process_cpu_percent{program=\"%s\"} %.1f\n", x, cpu[x]
      print "# TYPE mac_process_memory_bytes gauge"; for (x in keep) printf "mac_process_memory_bytes{program=\"%s\"} %.0f\n", x, mem[x] }'
} > "$T" && mv "$T" out/mac.prom && exit "$rc"
exit 1
