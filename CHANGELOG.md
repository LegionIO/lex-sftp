# Changelog

## [0.1.2] - 2026-03-22

### Changed
- Add legion-cache, legion-crypt, legion-data, legion-json, legion-logging, legion-settings, legion-transport as runtime dependencies
- Update spec_helper with real sub-gem helper stubs

## [0.1.0] - 2026-03-21

### Added
- Initial release
- `Helpers::Connection` — Net::SFTP session factory with password, key_path, key_data auth
- `Runners::FileOps` — upload, download, delete, rename, stat
- `Runners::Directory` — list, mkdir, rmdir, entries (with glob pattern filter)
- `Runners::Transfer` — batch_upload, batch_download, sync (upload/download directions)
- Standalone `Client` class including all runner modules
- 46 specs, 0 failures
