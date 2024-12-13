#!/usr/bin/env bash

touch .env  # create .env file if it doesn't exist due to Maven Properties Plugin
mvn clean verify -DskipTests
