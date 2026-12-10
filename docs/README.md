---
type: overview
updated: 2026-12-11
---

# Documentation

Wget downloads files from the Shell over HTTP, HTTPS and FTP: single files, whole
directory trees (`-r`), with resuming (`-c`) and time-stamping (`-N`). This port is
GNU Wget 1.25.0. The options are those of the GNU manual
(<https://www.gnu.org/software/wget/manual/>); `wget --help` lists them.

- [Development](development.md): contributor setup, build, and verification.
- [Patching](patching.md): upstream source and patch series.

## Requirements

- AROS x86_64 ABIv1 (mainline; checked on nightly 2026-12-08), AROS on the Raspberry Pi
  (AArch64 ABIv1; checked on nightly 2026-12-07) or an AROS x86_64 ABIv11 distribution
  (checked on AROS One). A program built for one does not run on the others.
- A running network (`bsdsocket.library`).
- For HTTPS: the system's CA certificates in `ENV:SYS/Certificates/ca-bundle.crt`,
  which both systems install.

## Use

```
wget https://ftp.gnu.org/gnu/wget/wget-1.25.0.tar.gz
wget -O RAM:index.html https://www.gnu.org/
wget -r -l1 -np -P RAM:mirror https://example.org/files/
```

In a Shell, quote arguments that contain `*`, `?` or `#`; inside double quotes the
Shell treats `*` as its escape character, so write `**` for a literal asterisk.

## What differs on AROS

- Settings are read from the file named by the `WGETRC` variable, otherwise from
  `ENV:wgetcfg` when it exists. The file is optional.
- The home directory is `HOME` when set, otherwise `SYS:Prefs/Env-Archive`; Wget keeps
  `.wget-hsts` there (and reads `.netrc` from there).
- HTTPS servers are verified against `ENV:SYS/Certificates/ca-bundle.crt` unless
  `--ca-certificate` or `--ca-directory` names something else.
- `--timeout` and `--connect-timeout` limit the connection attempt, and
  `--read-timeout` limits waiting for data. A name lookup that hangs is not
  interrupted (`--dns-timeout` has no effect).
- The progress bar fits the width of the Shell window and follows a changed
  window size.
- In a [Limpet](https://github.com/tomaszstaniak/limpet) window the title shows the
  percentage and the file name while a download runs. For Limpet's TAB completion
  copy `Completions/wget` into a `Completions` drawer beside the program (or into
  `ENVARC:Limpet/Completions/`): TAB then offers the options with a line of
  description and the values of options such as `--secure-protocol`.
- No background mode (`-b` continues in the foreground) and no `--use-askpass`.
- Built without IPv6, international domain names (IRI), NTLM, Metalink and
  translations.

## Known issue

Setting a file's date fails on FAT volumes on ABIv11 (`utime(...)` in the log); the
download itself is complete.

## Licences

Wget is under the GNU GPL version 3 or later. The program contains OpenSSL:
version 4.0.1 (Apache License 2.0) in the mainline and Raspberry Pi archives,
version 1.1.0h (OpenSSL and SSLeay licences) in the ABIv11 archive. The licence
text is in the `Licenses` drawer of the archive and in `packaging/licenses/`. zlib
is not built in: Wget uses the system's `z1.library`.
