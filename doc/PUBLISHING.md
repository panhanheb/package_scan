# Publishing

The package is published to pub.dev with GitHub Actions and short-lived OIDC credentials. No pub.dev token or other long-lived publishing secret is stored in GitHub.

## One-time setup

1. Sign in to pub.dev with an account that can administer `mobileapp_scanner`, then open [the package Admin page](https://pub.dev/packages/mobileapp_scanner/admin).
2. Enable publishing from GitHub Actions for repository `panhanheb/package_scan`.
3. Set the tag pattern to `mobileapp_scanner-v{{version}}`.
4. Require the GitHub Actions environment `pub.dev` for publishing.
5. In GitHub repository settings, create the `pub.dev` environment. Add required reviewers if releases need approval.

## Publish a release

The workflow runs only for stable version tags. It reruns the CI checks, verifies the tag version matches `pubspec.yaml`, then publishes through pub.dev's trusted GitHub Actions workflow.

For each release:

1. Update `version` in `pubspec.yaml` and add a matching entry to `CHANGELOG.md`. Version `0.1.0` is already published; the next version must be higher.
2. Merge the release changes to the default branch.
3. Create and push a matching tag. For example, for version `0.1.1`:

   ```sh
   git tag mobileapp_scanner-v0.1.1
   git push origin mobileapp_scanner-v0.1.1
   ```

The tag must match the version in `pubspec.yaml`. The workflow does not publish from branch pushes, pull requests, or manual runs.
