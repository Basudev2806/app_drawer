## 0.1.3

### Improvements

- Refined automated pub.dev publishing workflows using OpenID Connect (OIDC).
- Simplified the direct publishing workflow to reduce unnecessary CI overhead.
- Enhanced GitHub Actions authentication diagnostics and publication status reporting.
- Improved separation between automated release pipelines and manual package publication.
- Enhanced publishing security through job-level OIDC permissions and environment-based authentication.

### Fixes

- Addressed interactive Google OAuth authentication during automated package publication.
- Aligned publishing workflows with pub.dev's Git tag-based authorization requirements.
- Improved handling of authentication failures and publication timeouts.
- Maintained compatibility with SHA-256 Git repositories.

## 0.1.2

### Improvements

- Enhanced GitHub Actions publishing workflows with explicit OpenID Connect (OIDC) credential configuration.
- Introduced a dedicated manual publishing workflow for direct publication to pub.dev without running the complete CI pipeline.
- Improved authentication diagnostics and publication status reporting.
- Restricted OIDC token permissions to publishing jobs following the principle of least privilege.
- Enhanced workflow concurrency management to prevent simultaneous publication attempts.
- Improved publication timeout handling and error reporting.
- Maintained compatibility with SHA-256 Git repositories.

### Fixes

- Addressed missing OIDC credential configuration that caused interactive Google OAuth authentication during automated publishing.
- Improved handling of Git tag-based publishing requirements enforced by pub.dev.
- Addressed authentication-related publishing failures in GitHub Actions.
- Improved release pipeline summaries for authentication, validation, and publication results.

## 0.1.1

### Improvements

- Improved package metadata and pub.dev discoverability.
- Enhanced README documentation and package status badges.
- Improved GitHub Actions CI/CD workflows for reliable package verification.
- Introduced automated publishing workflows for pub.dev using OpenID Connect (OIDC).
- Added automated GitHub Release creation with changelog-based release notes.
- Improved GitHub Pages deployment workflow for the interactive web showcase.
- Enhanced release version validation and duplicate publication protection.
- Maintained compatibility with SHA-256 Git repositories.

## 0.1.0

### Initial Release

- Initial public release of `app_drawer` by Basudev Kar.
- Introduced `AppDrawer`, `AppDrawerController`, and `AppDrawerItem` for flexible navigation control.
- Added fourteen drawer transitions: slide, tilt, cube, door, float, parallax, stack, pivot, fold, glass, liquid, reveal, wipe, and classic overlay (`none`).
- Introduced ready-made `AppScaffold` and `AppDrawerShell` with a top bar, animated curved bottom bar, language button, profile header, and footer.
- Added `AppDrawerTheme` for white-label customization, including a dark variant.
- Introduced `AppDrawerStyleController` and `AppDrawerStylePicker` for runtime transition selection.
- Added responsive layouts with centered content, floating dock on wide screens, compact top bar, Escape key support, and configurable menu safe areas.
- Added right-to-left (RTL) layout support.
- Added web and desktop support.