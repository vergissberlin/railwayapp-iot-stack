ARG version=4.1.18-22

FROM nodered/node-red:${version}

LABEL maintainer="VergissBerlin"
LABEL description="Node-RED with authenticated editor and a starter MQTT flow for the Railway IoT stack"

USER root
# Railway mounts fresh volumes as root:root. The entrypoint fixes ownership of /data
# and then drops privileges to the node-red user via su-exec.
RUN apk add --no-cache su-exec

COPY settings.js /usr/src/node-red/railway-settings.js
COPY flows.json /usr/src/node-red/railway-flows.json
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh && chown node-red:root /usr/src/node-red/railway-*

ENV PORT=1880
EXPOSE 1880

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
