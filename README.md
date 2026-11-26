# SOR-TMQZ9H — release-proof supplement evidence

Finding: established etcd watches keep streaming after role revocation
and after user deletion (authorization checked only at watch creation).

This package re-proves the finding on the **official etcd release
binary**, per the release-proof standard:

- Binary: official `etcd-v3.6.17-linux-amd64.tar.gz` from
  github.com/etcd-io/etcd releases — `etcd Version: 3.6.17,
  Git SHA: 0689586`. No locally built code anywhere in the run.
- Topology: real single-node etcd server from that binary,
  authentication ENABLED (`Authentication Status: true`), seeded by
  root; the watchers are separate low-privilege users.
- Root cause in the release tag: in
  `server/etcdserver/api/v3rpc/watch.go` (v3.6.17, file included as
  `watch-v3.6.17.go`), `isWatchPermitted()` is defined at line 230
  and called exactly once, at line 280 — the watch-create path only.

## What the video shows (h3-release-v3.6.17.mp4, 29s)

Part 1 — role revocation. User `frank` holds only role `secret-ro`
(READ on prefix `/secret/`). Control read returns `TOPSECRET-VALUE`;
his watch receives an authorized write. Admin revokes the role;
frank's fresh read is then **permission denied** (control:
revocation works for reads). Admin rotates both secrets — frank's
still-open watch receives `ROTATED-AFTER-REVOKE` and
`rotated-after-revoke`.

Part 2 — user deletion. User `eve` (same role) opens a watch; admin
**deletes the account entirely**; her watch still receives
`POST-DELETE-VALUE` and `POST-DELETE-SECRET`.

## Files
- `h3-release-v3.6.17.mp4` / `.cast` — recorded take (asciinema source)
- `shot-24.png` — single frame showing both results end-to-end
- `shot-6.png` — setup/control frame
- `setup-release.sh`, `demo-full-release.sh` — exact scripts used
- `frank-watch-release.log`, `eve-watch-release.log` — raw watch output
- `rehearsal2.log` — full unrecorded rehearsal run, same result
- `watch-v3.6.17.go` — release-tag source of the vulnerable file
