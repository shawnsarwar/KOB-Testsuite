/*
 * Copyright 2025 gematik GmbH
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

package de.gematik.test.tiger.glue;

import de.gematik.test.tiger.common.data.config.tigerproxy.ForwardProxyInfo;
import de.gematik.test.tiger.common.web.InsecureTrustAllManager;
import de.gematik.test.tiger.util.NoProxyUtils;
import java.io.IOException;
import java.net.*;
import java.net.Proxy.Type;
import java.util.List;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;

@AllArgsConstructor
@Slf4j
public class AlternateRouteSelector {
  private final List<String> routeDestinations;
  private final ForwardProxyInfo forwardProxyInfo;

  public String selectFirstReachableDestination() {
    if (routeDestinations.isEmpty()) {
      throw new IllegalStateException("No route destinations provided");
    }
    if (routeDestinations.size() == 1) {
      return routeDestinations.get(0);
    }
    return routeDestinations.parallelStream()
        .filter(this::isReachable)
        .findAny()
        .orElseThrow(
            () ->
                new IllegalStateException(
                    "No reachable destination found among " + routeDestinations));
  }

  private boolean isReachable(String destination) {
    try {
      log.info("Checking if destination '{}' is reachable", destination);
      URL url = new URL(destination);
      String host = url.getHost();
      int port = url.getPort() != -1 ? url.getPort() : url.getDefaultPort();

      if (forwardProxyInfo != null) {
        final InetAddress targetHost = InetAddress.getByName(forwardProxyInfo.getHostname());
        if (NoProxyUtils.shouldUseProxyForHost(targetHost, forwardProxyInfo.getNoProxyHosts())) {
          log.info(
              "Using forward proxy '{}:{}' for destination '{}'",
              forwardProxyInfo.getHostname(), forwardProxyInfo.getPort(),
              destination);
          host = forwardProxyInfo.getHostname();
          port = forwardProxyInfo.getPort();
        }
      }

      try (Socket socket = new Socket()) {
        log.info("Connecting to {}:{}", host, port);
        socket.connect(new InetSocketAddress(host, port), 5000);
        log.info("Successfully connected to destination '{}'", destination);
        return true;
      }
    } catch (IOException e) {
      log.warn("Destination '{}' is not reachable", destination, e);
      return false;
    } catch (Exception e) {
      log.error("Error checking reachability for destination '{}'", destination, e);
      return false;
    } finally {
      log.info("Finished checking reachability for destination '{}'", destination);
    }
  }
}
