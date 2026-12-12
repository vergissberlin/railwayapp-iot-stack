ARG version=2.0.23

FROM eclipse-mosquitto:${version}

LABEL maintainer="VergissBerlin"
LABEL description="Mosquitto MQTT broker for the Railway IoT stack"

COPY mosquitto.conf /mosquitto/config/mosquitto.conf
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

# MQTT is plain TCP (no HTTP endpoint): health = authenticated publish round-trip against the local broker.
HEALTHCHECK --interval=30s --timeout=10s --start-period=10s --retries=3 \
  CMD mosquitto_pub -h localhost -u "$MQTT_USER" -P "$MQTT_PASS" -t healthcheck -m ping -q 0

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["/usr/sbin/mosquitto", "-c", "/mosquitto/config/mosquitto.conf"]
