#!/usr/bin/with-contenv bashio
# shellcheck shell=bash
# ==============================================================================
# Home Assistant App: yarr
#
# Launch yarr
# ------------------------------------------------------------------------------

create_auth() {
  bashio::log.trace "${FUNCNAME[0]}"

  declare username
  declare password

  # Check user credentials
  bashio::config.require.username 'login.username'
  bashio::config.require.password 'login.password'

  # Load user credentials
  username=$(bashio::config 'login.username')
  password=$(bashio::config 'login.password')

  # Create auth file
  echo "$username:$password" > /usr/local/bin/auth
  chmod 600 /usr/local/bin/auth

  bashio::log.info "Created auth file successfully"
}

main() {
  bashio::log.trace "${FUNCNAME[0]}"

  # Create auth
  create_auth

  # Set YARR environment variables
  export YARR_ADDR="127.0.0.1:7099"
  export YARR_AUTHFILE="/usr/local/bin/auth"
  export YARR_DB="/data/yarr.db"

  # Override database path if configured
  if bashio::config.has_value 'db_path'; then
    YARR_DB="$(bashio::config 'db_path')"
    export YARR_DB
  fi

  # Show yarr version in log
  /usr/local/bin/yarr -version

  # Run yarr
  exec /usr/local/bin/yarr
}

main "$@"
