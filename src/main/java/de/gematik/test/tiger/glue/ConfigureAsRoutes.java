/*
 * Copyright 2024 gematik GmbH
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
import de.gematik.test.tiger.lib.TigerDirector;
import de.gematik.test.tiger.proxy.TigerProxy;
import de.gematik.test.tiger.proxy.TigerRouteSelector;
import de.gematik.test.tiger.util.NoProxyUtils;
import java.util.stream.Collectors;
import java.util.stream.Stream;
import lombok.AccessLevel;
import lombok.NoArgsConstructor;
import lombok.extern.slf4j.Slf4j;

import javax.net.ssl.*;
import java.io.IOException;
import java.net.*;
import java.net.Proxy.Type;
import java.security.cert.X509Certificate;
import java.util.List;

@Slf4j
@NoArgsConstructor(access = AccessLevel.PRIVATE)
public class ConfigureAsRoutes {
  private static TigerProxy tigerProxy;
  private static ForwardProxyInfo forwardProxyInfo;
  private static boolean foundAktenSystem = false;

  public static synchronized void configureRoutes() {
    if (!foundAktenSystem) {
      tigerProxy =
          TigerDirector.getTigerTestEnvMgr()
              .getLocalTigerProxyOptional()
              .orElseThrow(() -> new IllegalStateException("TigerProxy not available"));
      forwardProxyInfo = tigerProxy.getTigerProxyConfiguration().getForwardToProxy();
      selectOnlineIpForRouteWithHost(
          "epa-as-1.dev",
          Stream.of("10.30.19.70", "10.30.19.135").map(ip -> "https://" + ip).toList());
      foundAktenSystem = true;
    }
  }

  private static void selectOnlineIpForRouteWithHost(
      String hostPartialHit, List<String> potentialIpAdresses) {
    log.info("Selecting target for host {} from list {}", hostPartialHit, potentialIpAdresses);
    tigerProxy.getRoutes().stream()
        .filter(route -> route.getHosts().stream().anyMatch(host -> host.contains(hostPartialHit)))
        .findFirst()
        .ifPresentOrElse(
            route -> {
              log.info("Selecting online IP for route {}", route.createShortDescription());
              route.setTo(findFirstOnlineHost(potentialIpAdresses));
            },
            () ->
                log.info("No route found with host containing '{}', skipping...", hostPartialHit));
  }

  private static String findFirstOnlineHost(List<String> potentialIpAdresses) {
    return new TigerRouteSelector(potentialIpAdresses, forwardProxyInfo)
        .selectFirstReachableDestination();
  }
}
