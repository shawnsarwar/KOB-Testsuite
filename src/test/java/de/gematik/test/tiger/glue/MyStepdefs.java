package de.gematik.test.tiger.glue;

import de.gematik.test.tiger.common.config.TigerGlobalConfiguration;
import de.gematik.test.tiger.common.config.TigerTypedConfigurationKey;
import io.cucumber.java.en.And;
import io.restassured.RestAssured;
import java.util.function.Supplier;

public class MyStepdefs {

  private final TigerTypedConfigurationKey<String> kobApiUrl =
      new TigerTypedConfigurationKey<>("PS_URL", String.class);
  private final Supplier<RuntimeException> missingKobApiUrl =
      () -> new RuntimeException("Missing configuration: " + kobApiUrl.getKey());

  @And("KOB insert EGK card with KVNR {string}")
  public void kobInsertEgkCardWithKvnr(String kvnr) {
    RestAssured.with()
        .body(TigerGlobalConfiguration.resolvePlaceholders("{\"patient\":\"" + kvnr + "\"}"))
        .contentType("application/gematik.psTestdriver.v0.0.1+json")
        .accept("application/gematik.psTestdriver.v0.0.1+json")
        .post(kobApiUrl.getValue().orElseThrow(missingKobApiUrl) + "/patient/insert-egk");
  }
}
