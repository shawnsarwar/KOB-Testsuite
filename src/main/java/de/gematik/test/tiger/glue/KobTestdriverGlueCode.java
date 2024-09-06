package de.gematik.test.tiger.glue;

import static org.awaitility.Awaitility.await;
import de.gematik.test.psTestdriver.dto.*;
import de.gematik.test.tiger.common.config.TigerGlobalConfiguration;
import de.gematik.test.tiger.common.config.TigerTypedConfigurationKey;
import de.gematik.test.tiger.lib.TigerDirector;
import io.cucumber.java.en.And;
import io.cucumber.java.en.When;
import io.restassured.RestAssured;
import io.restassured.response.Response;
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
      new TigerTypedConfigurationKey<>("PS_URL", String.class);
  private final TigerTypedConfigurationKey<Boolean> useTestdriver =
      new TigerTypedConfigurationKey<>("USE_TESTDRIVER", Boolean.class, Boolean.TRUE);
  private final TigerTypedConfigurationKey<Integer> pollingTimeoutInSeconds =
      new TigerTypedConfigurationKey<>("TIMEOUT_SECONDS", Integer.class, 120);
  private final Supplier<RuntimeException> missingKobApiUrl =
      () -> new RuntimeException("Missing configuration: " + kobApiUrl.getKey());
  @Nullable private Action lastActionExecuted = null;

  @And("KOB insert EGK card with KVNR {tigerResolvedString}")
  public void kobInsertEgkCardWithKvnr(String kvnr) {
    executeTestdriverAction(
        () ->
            executeActionAndWaitForCompletion(new InsertEgk().patient(kvnr), "/patient/insert-egk"),
        TigerGlobalConfiguration.resolvePlaceholders(
            "Stecken Sie die Karte mit der KVNR " + kvnr + " ein"));
  }

  @And("KOB reset EPA sessions of Primärsystem")
  public void kobStartOrResetPrimaersystem() {
    executeTestdriverAction(
        () ->
            executeActionAndWaitForCompletion(
                new ResetPrimaersystem().reboot(false).closeAllEpaSessions(true), "/system/reset"),
        "Setzen sie das Primärsystem zurück. Insbesondere müssen Sie alle offenen EPA-Sitzungen schließen.");
  }

  @When("KOB download EML for KVNR {tigerResolvedString} as {tigerResolvedString}")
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

  @When("KOB save screenshot of last action to {tigerResolvedString}")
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

  private Action executeActionAndWaitForCompletion(Object body, String url) {
    final var action =
        RestAssured.with()
            .body(body)
            .contentType("application/gematik.psTestdriver.v0.0.1+json")
            .accept("application/gematik.psTestdriver.v0.0.1+json")
            .post(kobApiUrl.getValue().orElseThrow(missingKobApiUrl) + url)
            .as(Action.class);

    await()
        .given()
        .pollInterval(500, TimeUnit.MILLISECONDS)
        .atMost(pollingTimeoutInSeconds.getValueOrDefault(), TimeUnit.SECONDS)
        .until(() -> isCompleted(retrieveActionStatus(action.getId()).getStatus()));

    lastActionExecuted = action;

    return retrieveActionStatus(action.getId());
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
