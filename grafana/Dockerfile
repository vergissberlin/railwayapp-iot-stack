ARG version=13.0.2

FROM grafana/grafana-oss:${version}

LABEL maintainer="VergissBerlin"
LABEL description="Grafana with a provisioned InfluxDB datasource and IoT dashboard for the Railway IoT stack"

# The entrypoint needs root to fix ownership of the Railway volume before handing
# over to UID 472 (su-exec on Alpine, gosu on the -ubuntu variant).
USER root
RUN if command -v apk >/dev/null 2>&1; then \
        apk add --no-cache su-exec; \
    else \
        apt-get update && \
        apt-get install -y --no-install-recommends gosu && \
        rm -rf /var/lib/apt/lists/*; \
    fi

COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

# Provisioning: datasource + dashboard provider + sample dashboard (read-only, from the image).
COPY provisioning/ /etc/grafana/provisioning/
COPY dashboards/ /var/lib/grafana-dashboards/
RUN chown -R 472:0 /etc/grafana/provisioning /var/lib/grafana-dashboards

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["/run.sh"]
