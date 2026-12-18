# roberts-grafana-image

Grafana for the Roberts Cluster: Grafana's distroless image plus the
plugins its dashboards need, so Grafana doesn't download them from
grafana.com when it starts:

- [Infinity](https://grafana.com/grafana/plugins/yesoreyeram-infinity-datasource/),
  for Kueue's waiting workloads;
- [Metrics Drilldown](https://grafana.com/grafana/plugins/grafana-metricsdrilldown-app/),
  for browsing metrics without writing PromQL. Grafana would otherwise
  download it, with its other default apps, when it starts; the
  cluster's values turn that off (`preinstall_disabled`).

Published as `ghcr.io/berkeley-cluster/roberts-grafana-image`, tagged
`<Grafana version>-<short commit>` (such as `13.3.1-a1b2c3d`) and
`latest`. The plugins are in `/usr/share/grafana/roberts-plugins`, not
Grafana's default plugin path: the chart mounts an `emptyDir` over
`/var/lib/grafana`. The cluster's Helm values pin a tag and set
`paths.plugins`; see the config repo's docs, services/metrics.

## Updating

Change the `ARG`s in the `Dockerfile`:

- `GRAFANA_VERSION`: the Grafana that the cluster's
  kube-prometheus-stack chart uses (`helm show chart`: the grafana
  dependency's appVersion). Update it together with the chart.
- `INFINITY_VERSION`, `METRICSDRILLDOWN_VERSION`: from each plugin's
  page on grafana.com (above), for that Grafana version.

Push to a branch and open a pull request. The workflow builds the
image without pushing. Merge to push it, then put the new tag in the
config repo's `apps/monitoring/values.yaml`.

To add a plugin, add another `grafana cli ... plugins install` line.
