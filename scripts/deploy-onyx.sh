#!/bin/sh
# Deploy Luma Lantern to the Onyx testnet (chain onyx-1) and smoke-test it.
#
# Before running: fund the deployer address with test GNOT from
# https://faucet.gno.land (select Onyx, captcha required, 100 GNOT per
# claim at time of writing). Deploy + smoke calls need well under 1 GNOT.
#
# Usage: KEY=lumacreator ./scripts/deploy-onyx.sh
set -eu

export PATH="$HOME/.gno/bin:$PATH"
: "${GNOROOT:=$HOME/.gno/src/gno-1.8.1}"
export GNOROOT

KEY="${KEY:-lumacreator}"
ADDR="g1c60h0z8k778kvn2r8kst63w7yjn2s2t346ek48"
PKG="gno.land/r/$ADDR/lumalantern"
REMOTE="https://rpc.onyx.testnets.gno.land:443"
cd "$(dirname "$0")/../realm"

echo "== tests first =="
gno test .
gno lint .

echo "== balance of $ADDR =="
gnokey query "bank/balances/$ADDR" -remote "$REMOTE"

echo "== deploy $PKG =="
gnokey maketx addpkg \
  -pkgpath "$PKG" -pkgdir . \
  -gas-fee 100000ugnot -gas-wanted 20000000 -max-deposit 5000000ugnot \
  -broadcast -chainid onyx-1 -remote "$REMOTE" "$KEY"

echo "Packages start inert on Onyx and are enabled by the automatic"
echo "package approver after a few seconds. If the smoke call below"
echo "fails immediately, wait a bit and rerun just that call."
sleep 10

echo "== smoke: register the first series =="
gnokey maketx call -pkgpath "$PKG" -func RegisterSeries \
  -args 'Portal Terakhir di Hutan Luma' -args 'fantasy shorts' \
  -gas-fee 10000ugnot -gas-wanted 10000000 \
  -broadcast -chainid onyx-1 -remote "$REMOTE" "$KEY"

echo "== board =="
gnokey query vm/qrender -data "$PKG:" -remote "$REMOTE"
echo "Live at: https://onyx.testnets.gno.land/r/$ADDR/lumalantern"
