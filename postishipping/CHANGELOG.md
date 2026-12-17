# Changelog

All notable changes to this module are documented in this file.

## [1.1.0] - 2026-12-17
### Added
- Unify pickup point selection with WooCommerce
- Add setting to disable custom pickup address in checkout
- Add setting to log API requests to PrestaShop logs
- Write Posti API requests and responses to PrestaShop logs
- Match checkout pickup point selection to WooCommerce module design
- Restore custom pickup address and selection when returning to shipping step
### Fixed
- Validate pickup point search limit as positive integer
- Search SE/DK pickup points by service code and accept alphanumeric IDs
- Keep XML tags visible and decode library data in API logs
- Clear stored pickup point when it is no longer in the list

## [1.0.1] - 2026-11-10
### Added
- Pass sender system name to Posti API client

## [1.0.0]
### Added
- Initial release.
