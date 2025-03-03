FROM alpine

# for VAU Proxy Client (for PS-Sim)
COPY ./jenkinsfiles/docker/config/root.p12 /etc/vau-proxy-client/config/root.p12
COPY ./jenkinsfiles/docker/config/vau-proxy-ps-sim.yaml /etc/vau-proxy-client/config/application-client-ru-dev.yaml
