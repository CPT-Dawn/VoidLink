# Security

VoidLink answers Bluetooth pairing requests on your behalf, so a flaw there matters.

## Supported versions

Fixes go into the latest release only.

## Reporting a vulnerability

Report it privately through [GitHub's private vulnerability reporting](https://github.com/CPT-Dawn/VoidLink/security/advisories/new), not in a public issue. Include the version (`voidlink --version`), what you did and what happened.

Once a fix ships, the advisory is published with credit to you, unless you'd rather stay anonymous.

## Checking a release

GitHub Actions makes the releases, and no maintainer signs them. What proves that a file is ours is GitHub's build attestation: it records the repository, the workflow and the branch that built the file. Check it with the [GitHub CLI](https://cli.github.com/):

```sh
gh attestation verify FILE --repo CPT-Dawn/VoidLink \
  --signer-workflow CPT-Dawn/VoidLink/.github/workflows/release.yml \
  --source-ref refs/heads/main
```

The attestation covers the tarballs on the release page, which `voidlink-bin` installs. The AUR package `voidlink` builds from GitHub's source archive of the tag, and its PKGBUILD pins that archive's checksum.

Versions 1.1.0 and 1.1.1, and any release a maintainer makes by hand, have a signed tag (`git verify-tag vX.Y.Z`). To check the tarballs of 1.1.1 or of a release made by hand, use `--source-ref refs/tags/vX.Y.Z`. Older tarballs have no attestation. An automatic release's tag isn't signed, and its message and release notes say so.
