#!/usr/bin/env bash
# Bootstrap: single-node etcd, auth ENABLED, users root/alice/bob/mallory.
set -u
B=~/workspace/bug-bounty/sorona-etcd/release-proof/etcd-v3.6.17-linux-amd64
E="$B/etcdctl --endpoints=127.0.0.1:2379 --command-timeout=5s"
ROOT="$E --user root:rootpass123"

$E user add root --new-user-password rootpass123 2>&1 | tail -1
$E user grant-role root root 2>&1 | tail -1
$E role add app-rw 2>&1 | tail -1
$E role grant-permission app-rw readwrite /app/ /app0 2>&1 | tail -1
$E role add secret-ro 2>&1 | tail -1
$E role grant-permission secret-ro read /secret/ /secret0 2>&1 | tail -1
$E user add alice --new-user-password alicepass123 2>&1 | tail -1
$E user grant-role alice app-rw 2>&1 | tail -1
$E user add bob --new-user-password bobpass123 2>&1 | tail -1
$E user grant-role bob secret-ro 2>&1 | tail -1
$E user add mallory --new-user-password mallorypass123 2>&1 | tail -1

# seed data (pre-auth-enable, still open)
LEASE=$($E lease grant 3600 | awk '{print $2}')
echo "SEED_LEASE=$LEASE" | tee ~/workspace/bug-bounty/sorona-etcd/poc/seed.env
$E put /secret/api-key TOPSECRET-VALUE --lease "$LEASE" 2>&1 | tail -1
$E put /secret/plain second-secret 2>&1 | tail -1
$E put /app/config app-value 2>&1 | tail -1

$ROOT auth enable 2>&1 | tail -1
$ROOT auth status 2>&1 | tail -2
