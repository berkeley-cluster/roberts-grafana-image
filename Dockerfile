# The Roberts Cluster's Grafana image: Grafana's distroless image, plus
# the plugins its dashboards need, so Grafana doesn't download them
# from grafana.com when it starts. GRAFANA_VERSION must match the
# Grafana that the cluster's kube-prometheus-stack chart uses; the
# image's tag starts with it.
ARG GRAFANA_VERSION=13.3.1

# Grafana's regular image has a shell; the distroless one has none, so
# the plugins are installed here and copied over.
FROM docker.io/grafana/grafana:${GRAFANA_VERSION} AS plugins
# Infinity: Kueue's waiting workloads. Metrics Drilldown: browsing
# metrics without writing PromQL, one of the apps Grafana otherwise
# installs from grafana.com when it starts (the cluster's values turn
# that off: preinstall_disabled).
ARG INFINITY_VERSION=4.1.9
ARG METRICSDRILLDOWN_VERSION=3.4.0
RUN grafana cli --pluginsDir /tmp/plugins plugins install \
      yesoreyeram-infinity-datasource ${INFINITY_VERSION}
RUN grafana cli --pluginsDir /tmp/plugins plugins install \
      grafana-metricsdrilldown-app ${METRICSDRILLDOWN_VERSION}

# Outside /var/lib/grafana, which the chart mounts as an emptyDir; the
# cluster's values set Grafana's plugin path (paths.plugins) to this.
FROM docker.io/grafana/grafana:${GRAFANA_VERSION}-distroless
COPY --from=plugins /tmp/plugins /usr/share/grafana/roberts-plugins
