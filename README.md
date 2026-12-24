# mac-metrics

Mac temperature and top CPU/memory apps in Grafana. Apple Silicon, no sudo.

![Dashboard](docs/dashboard.jpg)

## Install

Requires [Grafana Alloy](https://grafana.com/docs/alloy/latest/) and Xcode Command Line Tools.

```sh
git clone https://github.com/filimonovadm/mac-metrics.git
cd mac-metrics
./install.sh
```

1. Point Alloy at the `out` folder: [config example](alloy/config-example.alloy).
2. Import [`grafana/dashboard.json`](grafana/dashboard.json) into Grafana.

The dashboard is tuned for a 10-core M4. App names are sent to your Grafana.

Adjust the `system_bytes` variable at the top of the dashboard to the size of the macOS system volumes on your Mac.

Uninstall: `./uninstall.sh`

[MIT](LICENSE)
