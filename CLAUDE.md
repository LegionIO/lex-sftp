# lex-sftp: SFTP File Transfer Extension for LegionIO

**Repository Level 3 Documentation**
- **Parent**: `/Users/miverso2/rubymine/legion/extensions-other/CLAUDE.md`
- **Grandparent**: `/Users/miverso2/rubymine/legion/CLAUDE.md`

## Purpose

Legion Extension for SFTP file operations. Designed for healthcare file exchange (HL7, EDI, FHIR bundles). Provides runners for uploading, downloading, and managing files on SFTP servers via Net::SFTP.

**Version**: 0.1.0
**GitHub**: https://github.com/LegionIO/lex-sftp
**License**: MIT

## Architecture

```
Legion::Extensions::Sftp
├── Runners/
│   ├── FileOps    # upload, download, delete, rename, stat
│   ├── Directory  # list, mkdir, rmdir, entries (glob pattern filter)
│   └── Transfer   # batch_upload, batch_download, sync (upload/download)
├── Helpers/
│   └── Connection # Net::SFTP session factory (password, key_path, key_data auth)
└── Client         # Standalone client class (includes all runners)
```

## Key Files

| Path | Purpose |
|------|---------|
| `lib/legion/extensions/sftp.rb` | Entry point, extension registration |
| `lib/legion/extensions/sftp/runners/file_ops.rb` | upload, download, delete, rename, stat |
| `lib/legion/extensions/sftp/runners/directory.rb` | list, mkdir, rmdir, entries |
| `lib/legion/extensions/sftp/runners/transfer.rb` | batch_upload, batch_download, sync |
| `lib/legion/extensions/sftp/helpers/connection.rb` | `connection(**opts)` — Net::SFTP.start wrapper |
| `lib/legion/extensions/sftp/client.rb` | Standalone `Client` class |

## Connection Options

| Key | Default | Description |
|-----|---------|-------------|
| `host` | settings or required | SFTP server hostname |
| `user` | `'sftp'` | SFTP username |
| `port` | `22` | SFTP port |
| `password` | nil | Password auth |
| `key_path` | nil | Private key file path |
| `key_data` | nil | Inline private key data |
| `timeout` | `30` | Connection timeout (seconds) |

## Dependencies

| Gem | Purpose |
|-----|---------|
| `net-sftp` (~> 4.0) | SFTP client (built on net-ssh) |

## Development

46 specs total.

```bash
bundle install
bundle exec rspec
bundle exec rubocop
```

---

**Maintained By**: Matthew Iverson (@Esity)
