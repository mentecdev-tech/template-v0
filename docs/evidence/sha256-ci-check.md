# SHA-256 CI check

Probe PR: verifies that `.github/workflows/ci.yml` runs on a repository using the SHA-256 git object format.

- Object format: sha256 (`git rev-parse --show-object-format`)
- Expected: `checks` and `audit` jobs start and complete checkout.
