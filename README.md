# Software Engineering Rules

Global rules untuk agent CLI (Claude Code, Antigravity, OpenCode, Codex), disusun dari [ciembor/agent-rules-books](https://github.com/ciembor/agent-rules-books) v0.6 (MIT). Isi tiap rule memakai versi **mini** (versi yang direkomendasikan repo tersebut) tanpa diubah, ditambah frontmatter `paths` dan satu file indeks yang mengatur prioritas.

```sh
git clone https://github.com/irfnd/software-engineering-rules.git
cd software-engineering-rules
./install.sh
```

> [!IMPORTANT]
> **Konvensi pribadi diubah di rule nomor 02**, yaitu [`rules/02-personal-conventions.md`](rules/02-personal-conventions.md). Isinya preferensi pemilik repo (komentar seperlunya, commit tanpa atribusi), jadi sesuaikan dulu dengan konvensi Anda, lalu jalankan `./install.sh`. Nama filenya jangan diganti karena dirujuk oleh `00-index.md`.

## Struktur

```text
.
├── install.sh      pemasang untuk semua agent
├── rules/          sumber tunggal isi rules
├── scripts/
│   ├── build.sh    bangun ulang rules buku dari upstream
│   └── test.sh     uji installer di HOME sementara
├── extras/         setting tambahan, digabungkan manual
└── licenses/       lisensi pihak ketiga
```

## Daftar rules

| File                                                                 | Buku                                                          | Kapan dimuat                                                                          |
| -------------------------------------------------------------------- | ------------------------------------------------------------- | ------------------------------------------------------------------------------------- |
| [`00-index.md`](rules/00-index.md)                                   | (aturan prioritas & proporsionalitas)                         | Selalu                                                                                |
| [`01-pragmatic-programmer.md`](rules/01-pragmatic-programmer.md)     | The Pragmatic Programmer                                      | Selalu                                                                                |
| [`02-personal-conventions.md`](rules/02-personal-conventions.md)     | Aturan pribadi: komentar seperlunya, tanpa atribusi di commit | Selalu (mengalahkan aturan buku)                                                      |
| [`10-software-design.md`](rules/10-software-design.md)               | A Philosophy of Software Design                               | Saat membaca/mengedit file kode sumber                                                |
| [`11-refactoring.md`](rules/11-refactoring.md)                       | Refactoring (Fowler)                                          | Saat membaca/mengedit file kode sumber                                                |
| [`12-legacy-code.md`](rules/12-legacy-code.md)                       | Working Effectively with Legacy Code                          | Saat membaca/mengedit file kode sumber                                                |
| [`20-clean-architecture.md`](rules/20-clean-architecture.md)         | Clean Architecture                                            | Saat membaca/mengedit file kode sumber                                                |
| [`30-domain-design.md`](rules/30-domain-design.md)                   | DDD Distilled                                                 | Folder `domain/`, `entities/`, `use-cases/`, `application/`, dll.                     |
| [`40-data-systems.md`](rules/40-data-systems.md)                     | Designing Data-Intensive Applications                         | Migrasi, skema, `.sql`, `.prisma`, repository, queue, cache, event                    |
| [`50-production-reliability.md`](rules/50-production-reliability.md) | Release It!                                                   | Dockerfile, compose, CI, infra/terraform, HTTP client, worker, webhook, config deploy |

Yang selalu aktif hanya ±10,8 KB (sekitar 2.700 token). Begitu menyentuh kode sumber, totalnya menjadi ±34 KB (sekitar 8.500 token). Sisanya dimuat sesuai file yang sedang disentuh agent.

## Instalasi

```sh
./install.sh                      # semua agent yang terdeteksi
./install.sh codex opencode       # agent tertentu saja
```

Butuh `bash` (macOS, Linux, atau WSL). Pilihan agent: `claude`, `codex`, `opencode`, `antigravity`. Agent dianggap terdeteksi jika perintahnya ada di `PATH` atau folder konfigurasinya sudah ada. Jalankan ulang setelah `git pull` untuk memperbarui.

| Agent       | Lokasi pemasangan                                                        | Rules bersyarat                             |
| ----------- | ------------------------------------------------------------------------ | ------------------------------------------- |
| Claude Code | `~/.claude/rules/engineering/`                                           | Native lewat `paths`                        |
| Antigravity | Plugin `~/.gemini/config/plugins/software-engineering-rules/`            | Native lewat `trigger: glob`                |
| OpenCode    | `~/.config/opencode/AGENTS.md` + `~/.config/opencode/engineering-rules/` | Dibaca agent saat polanya cocok (instruksi) |
| Codex       | `~/.codex/AGENTS.md` + `~/.codex/engineering-rules/`                     | Dibaca agent saat polanya cocok (instruksi) |

`CLAUDE_CONFIG_DIR`, `CODEX_HOME`, dan `XDG_CONFIG_HOME` dihormati.

Hal yang perlu diketahui:

- **File `AGENTS.md` milik Anda aman.** Installer hanya mengelola blok di antara penanda `software-engineering-rules:begin` dan `:end`, dan membuat `AGENTS.md.bak.<waktu>` sebelum mengubah file yang sudah ada.
- **Versi lama dibackup** ke folder `rules-backup/` (Antigravity: `plugins-backup/`), di luar folder yang dimuat agent.
- **Codex** hanya membaca `AGENTS.override.md` jika file itu ada isinya, jadi blok ditulis ke sana.
- **OpenCode** berhenti membaca `~/.claude/CLAUDE.md` begitu `~/.config/opencode/AGENTS.md` ada.
- **Uninstall:** hapus folder pemasangan di tabel, atau hapus blok penanda dari `AGENTS.md`.

Cek apakah rules dimuat di Claude Code: jalankan `/memory`, atau `claude --debug`.

### Matikan atribusi commit di Claude Code (disarankan)

Rule `02-personal-conventions.md` sudah melarang `Co-Authored-By`, tapi cara paling pasti adalah lewat setting `attribution`. Gabungkan isi [`extras/settings-attribution.json`](extras/settings-attribution.json) ke `~/.claude/settings.json`:

```json
{
  "attribution": {
    "commit": "",
    "pr": "",
    "sessionUrl": false
  }
}
```

`commit: ""` menghapus trailer `Co-Authored-By`, `pr: ""` menghapus baris "Generated with Claude Code" di deskripsi PR, dan `sessionUrl: false` menghapus trailer `Claude-Session` di sesi cloud/Remote Control.

## Kenapa buku-buku ini

Repo sumber punya matriks kompatibilitas 14 buku. Yang dipilih di sini semuanya berstatus ✅ (saling melengkapi) satu sama lain. Satu buku per lapisan keputusan:

- **Tidak dipakai, karena tumpang tindih:** Clean Code dan Code Complete (bertumpuk dengan APoSD/Pragmatic), Refactoring.Guru (bertumpuk dengan Refactoring), DDD (Evans) dan Implementing DDD (bertumpuk dengan DDD Distilled / Clean Architecture).
- **Tidak dipakai, karena bertentangan:** Patterns of Enterprise Application Architecture (❌ dengan DDD/IDDD, 🔁 dengan Clean Architecture).

Kalau butuh buku yang tidak dipakai, pasang sebagai _skill_ (dimuat hanya saat relevan), bukan rule:

```sh
npx skills add ciembor/agent-rules-books --skill clean-code
```

## Kustomisasi

Sumber tunggal ada di `rules/`; format tiap agent diturunkan saat instalasi. Setelah mengubahnya, jalankan `./scripts/test.sh` lalu `./install.sh`.

- **Mengubah konvensi pribadi:** edit [`rules/02-personal-conventions.md`](rules/02-personal-conventions.md). Rule ini mengalahkan aturan buku.
- **Mengubah cakupan file:** edit pola `paths` di frontmatter. Pola memakai awalan `**/` supaya cocok di proyek mana pun.
- **Konteks lebih hemat:** ganti isi file dengan versi `*.nano.md` dari repo sumber, atau hapus file yang tidak relevan.
- **Rules proyek tetap menang:** `00-index.md` meminta Claude mengikuti `CLAUDE.md` / `.claude/rules/` proyek bila bentrok. Meski begitu, dokumentasi Claude Code menyebut tidak ada mekanisme override otomatis, jadi tetap jaga agar keduanya konsisten.
- **Memperbarui dari upstream:** jalankan `./scripts/build.sh` (butuh clone repo sumber di `SRC`).

## Lisensi

MIT License untuk keduanya:

- **Isi rule dari buku** (`01-*` dan `10-*` sampai `50-*`, kecuali frontmatter `paths`): agent-rules-books, (c) 2026 Maciej Ciemborowicz. Lihat [`licenses/agent-rules-books.txt`](licenses/agent-rules-books.txt).
- **Tambahan di repo ini** (script, `00-index.md`, `02-personal-conventions.md`, frontmatter `paths`, dan dokumentasi): (c) 2026 Irfandi Iqbal Abimanyu. Lihat [`LICENSE`](LICENSE).
