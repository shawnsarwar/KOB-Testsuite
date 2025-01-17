FROM alpine:3.14

COPY ./config/root.p12 /etc/vau-proxy-client/config/root.p12
COPY ./config/vau-proxy-ps-sim.yaml /etc/vau-proxy-client/config/application-client-ru-dev.yaml
