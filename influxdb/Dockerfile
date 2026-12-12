ARG version=2.7.12

FROM influxdb:${version}

LABEL maintainer="VergissBerlin"
LABEL description="InfluxDB 2 for the Railway IoT stack"

# Railway routes traffic to $PORT; the wrapper maps it to INFLUXD_HTTP_BIND_ADDRESS.
ENV PORT=8086
EXPOSE 8086

COPY railway-entrypoint.sh /usr/local/bin/railway-entrypoint.sh
RUN chmod +x /usr/local/bin/railway-entrypoint.sh

ENTRYPOINT ["/usr/local/bin/railway-entrypoint.sh"]
CMD ["influxd"]
