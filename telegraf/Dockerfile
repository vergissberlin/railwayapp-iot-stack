ARG version=1.39.3

FROM telegraf:${version}

LABEL maintainer="VergissBerlin"
LABEL description="Telegraf (mqtt_consumer -> InfluxDB 2) for the Railway IoT stack"

COPY telegraf.conf /etc/telegraf/telegraf.conf

# Railway healthcheck target: Telegraf's health output (HTTP 200 while running).
ENV PORT=8080
EXPOSE 8080

CMD ["telegraf", "--config", "/etc/telegraf/telegraf.conf"]
