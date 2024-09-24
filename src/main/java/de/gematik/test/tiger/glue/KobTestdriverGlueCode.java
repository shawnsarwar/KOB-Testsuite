/*
 * Copyright 2024.  gematik GmbH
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

import static org.awaitility.Awaitility.await;
import de.gematik.test.psTestdriver.dto.*;
import de.gematik.test.tiger.common.config.TigerGlobalConfiguration;
import de.gematik.test.tiger.common.config.TigerTypedConfigurationKey;
import de.gematik.test.tiger.lib.TigerDirector;
import io.cucumber.java.Before;
import io.cucumber.java.de.Und;
import io.cucumber.java.en.And;
import io.cucumber.java.en.When;
import io.restassured.RestAssured;
import io.restassured.response.Response;
import io.restassured.specification.ProxySpecification;
import java.io.File;
import java.io.IOException;
import java.util.UUID;
import java.util.concurrent.TimeUnit;
import java.util.function.Supplier;
import javax.annotation.Nullable;
import lombok.extern.slf4j.Slf4j;
import lombok.val;
import org.apache.commons.io.FileUtils;

@Slf4j
public class KobTestdriverGlueCode {

  private final TigerTypedConfigurationKey<String> kobApiUrl =
      new TigerTypedConfigurationKey<>("kob.psUrl", String.class);
  private final TigerTypedConfigurationKey<Boolean> useTestdriver =
      new TigerTypedConfigurationKey<>("kob.useTestdriverApi", Boolean.class, Boolean.TRUE);
  private final TigerTypedConfigurationKey<Integer> pollingTimeoutInSeconds =
      new TigerTypedConfigurationKey<>("kob.polling.timeoutInSeconds", Integer.class, 120);
  private final TigerTypedConfigurationKey<Integer> pollingIntervalInMilliseconds =
      new TigerTypedConfigurationKey<>("kob.polling.intervalInMilliseconds", Integer.class, 500);
  private final Supplier<RuntimeException> missingKobApiUrl =
      () -> new RuntimeException("Missing configuration: " + kobApiUrl.getKey().downsampleKey());
  @Nullable private Action lastActionExecuted = null;

  @Before
  public void beforeScenario() {
    RestAssured.proxy((ProxySpecification) null);
  }

  @Und("KOB stecke EGK mit der KVNR {tigerResolvedString}")
  public void kobInsertEgkCardWithKvnr(String kvnr) {
    executeTestdriverAction(
        () ->
            executeActionAndWaitForCompletion(new InsertEgk().patient(kvnr), "/patient/insert-egk"),
        TigerGlobalConfiguration.resolvePlaceholders(
            "Stecken Sie die Karte mit der KVNR " + kvnr + " ein"));
  }

  @And("KOB setze alle EPA sessions des Primärsystems zurück")
  public void kobResetPrimaersystem() {
    executeTestdriverAction(
        () ->
            executeActionAndWaitForCompletion(
                new ResetPrimaersystem().reboot(false).closeAllEpaSessions(true), "/system/reset"),
        "Setzen sie das Primärsystem zurück. Insbesondere müssen Sie alle offenen EPA-Sitzungen schließen.");
  }

  @When("KOB downloade die EML für die KVNR {tigerResolvedString} im Format {tigerResolvedString}")
  public void kobDownloadEmlForKvnrAs(String kvnr, String emlTypeString) {
    EmlType emlType = EmlType.fromValue(emlTypeString.toLowerCase());
    executeTestdriverAction(
        () ->
            executeActionAndWaitForCompletion(
                new EmlRetrieval().emlType(emlType).patient(kvnr),
                "/patient/medication/medication-service/eml"),
        "Laden Sie für den Patienten mit der KVNR "
            + kvnr
            + " die EML-Datei als "
            + emlTypeString
            + " herunter.");
  }

  @When("KOB speichere einen Screenshot der letzten Aktion in der Datei {tigerResolvedString}")
  public void kobSaveScreenshotOfLastActionTo(String filename) throws IOException {
    if (lastActionExecuted == null || !useTestdriver.getValueOrDefault()) {
      log.info("No action executed yet or testdriver is disabled. Skipping screenshot.");
    }

    final Response response =
        RestAssured.with()
            .get(
                kobApiUrl.getValue().orElseThrow(missingKobApiUrl)
                    + "/actions/"
                    + lastActionExecuted.getId()
                    + "/screenshot");

    if (response.statusCode() != 200) {
      throw new AssertionError("Failed to retrieve screenshot: " + response.body().asString());
    }

    val screenshotData = response.then().extract().asByteArray();

    FileUtils.writeByteArrayToFile(new File(filename), screenshotData);

    log.info("Successfully saved screenshot of last action to {}", filename);
  }

  private void executeTestdriverAction(Runnable testdriverAction, String message) {
    if (useTestdriver.getValueOrDefault()) {
      testdriverAction.run();
    } else {
      TigerDirector.pauseExecution(message);
    }
  }

  private void executeActionAndWaitForCompletion(Object body, String url) {
    final var action =
        RestAssured.with()
            .body(body)
            .contentType("application/gematik.psTestdriver.v0.1.0+json")
            .accept("application/gematik.psTestdriver.v0.1.0+json")
            .post(kobApiUrl.getValue().orElseThrow(missingKobApiUrl) + url)
            .as(Action.class);

    await()
        .given()
        .pollInterval(pollingIntervalInMilliseconds.getValueOrDefault(), TimeUnit.MILLISECONDS)
        .atMost(pollingTimeoutInSeconds.getValueOrDefault(), TimeUnit.SECONDS)
        .until(() -> isCompleted(retrieveActionStatus(action.getId()).getStatus()));

    lastActionExecuted = action;
  }

  private Action retrieveActionStatus(UUID id) {
    return RestAssured.with()
        .get(kobApiUrl.getValue().orElseThrow(missingKobApiUrl) + "/actions/" + id)
        .as(Action.class);
  }

  private boolean isCompleted(Status status) {
    return status == Status.FAILED || status == Status.SUCCESSFUL;
  }
}
