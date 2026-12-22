#!/usr/bin/env bash

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$(dirname -- "$SCRIPT_DIR")/.salon_config.sh"

if [[ ! -f "$CONFIG_FILE" ]]; then
  echo "Missing config file: $CONFIG_FILE" >&2
  exit 1
fi

source "$CONFIG_FILE"

RESET() {
  RESET_TABLES=$($PSQL "TRUNCATE TABLE appointments, customers")
  RESET_APPOINTMENT_IDS=$($PSQL "ALTER SEQUENCE appointments_appointment_id_seq RESTART WITH 1;")
  RESET_CUSTOMER_IDS=$($PSQL "ALTER SEQUENCE customers_customer_id_seq RESTART WITH 1;")
}

RESET
