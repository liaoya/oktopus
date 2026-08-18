#!/bin/bash

set -e

THIS_DIR=$(readlink -f "${BASH_SOURCE[0]}")
THIS_DIR=$(dirname "${THIS_DIR}")

# sudo apt install -yq libnss3-tools
# curl -JLO "https://dl.filippo.io/mkcert/latest?for=linux/amd64"
# chmod +x mkcert-v*-linux-amd64
# sudo mv mkcert-v*-linux-amd64 /usr/local/bin/mkcert
_commands=(certutil mkcert)
for _cmd in "${_commands[@]}"; do
    if ! command -v "${_cmd}" 1>/dev/null 2>&1; then
        echo "${_commands[@]}" "are required and ${_cmd} is missing"
        exit 1
    fi
done

export CAROOT=${THIS_DIR}
mkcert -install || true # make nats work without --tlsca
MKCERT_OPTS=()
if [[ $(openssl x509 -text -noout -in "${THIS_DIR}/rootCA.pem" | grep "Signature Algorithm:" | cut -d: -f2 | tr -d ' ' | sort | uniq | tr '[:lower:]' '[:upper:]') == "ED25519" ]]; then
    MKCERT_OPTS+=(-ecdsa)
fi
if [[ ! -f "${THIS_DIR}/server-key.pem" ]]; then
    # shellcheck disable=SC2046
    mkcert "${MKCERT_OPTS[@]}" -cert-file "${THIS_DIR}/server.pem" -key-file "${THIS_DIR}/server-key.pem" localhost 127.0.0.1 ::1 $(hostname -i) "$(hostname)"
fi
if [[ ! -f "${THIS_DIR}/client-key.pem" ]]; then
    mkcert "${MKCERT_OPTS[@]}" -cert-file "${THIS_DIR}/client.pem" -key-file "${THIS_DIR}/client-key.pem" -client client
fi
