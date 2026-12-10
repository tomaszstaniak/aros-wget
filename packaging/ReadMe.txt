GNU Wget 1.25.0 for AROS, revision @REV@ (@DATE@)

Wget downloads files from the Shell over HTTP, HTTPS and FTP.

Install: copy "wget" to C: (or anywhere on your path). Nothing else is needed.
A running network is required; HTTPS uses the system certificates in
ENV:SYS/Certificates/ca-bundle.crt.

Examples:
  wget https://ftp.gnu.org/gnu/wget/wget-1.25.0.tar.gz
  wget -O RAM:index.html https://www.gnu.org/
  wget -r -l1 -np -P RAM:mirror https://example.org/files/
  wget --help

On AROS:
- The progress bar fits the width of the Shell window.
- In a Limpet window the title shows the percentage and the file name while
  a download runs. For TAB completion of the options copy Completions/wget
  to ENVARC:Limpet/Completions/ (or keep the Completions drawer beside the
  program).
- Optional settings file: the one named by WGETRC, otherwise ENV:wgetcfg.
- Home directory: HOME when set, otherwise SYS:Prefs/Env-Archive
  (Wget keeps .wget-hsts there).
- --timeout limits connecting and waiting for data; a name lookup that
  hangs is not interrupted.
- No background mode (-b), IPv6, international domain names or NTLM.

Known issues, please report what you see:
- FTP downloads from some servers start after a pause of about 40 seconds.
- On ABIv11 the file date is not set on FAT volumes.

Each archive is for one system only: x86_64 ABIv1 (mainline nightly of
2026-12-08 or newer), Raspberry Pi (nightly of 2026-12-07 or newer), or
x86_64 ABIv11 distributions.

Wget is free software under the GNU GPL version 3 or later; see COPYING.
Source of this port: the GNU release plus the patches of the port's repository.

The program contains OpenSSL: version 4.0.1 (Apache License 2.0) in the
mainline and Raspberry Pi archives, version 1.1.0h (OpenSSL and SSLeay
licences) in the ABIv11 archive. The licence is in the Licenses drawer.
zlib is not built in: Wget uses the system's z1.library.
