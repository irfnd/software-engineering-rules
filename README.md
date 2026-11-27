# Software Engineering Rules

Repositori ini berisi kumpulan aturan kerja (*rules*) untuk agent coding berbasis AI yang dijalankan lewat terminal: Claude Code, Antigravity, OpenCode, dan Codex. Setelah dipasang, aturan ini berlaku di semua proyek Anda, jadi petunjuk yang sama tidak perlu diulang setiap kali memulai pekerjaan baru.

Sebagian besar aturan diambil dari [ciembor/agent-rules-books](https://github.com/ciembor/agent-rules-books) versi 0.6 (lisensi MIT), yang merangkum buku-buku rekayasa perangkat lunak. Yang dipakai adalah versi *mini*, sesuai rekomendasi sumbernya, dan teks aturannya tidak diubah. Tambahan dari repositori ini berupa pola file (`paths`) yang menentukan kapan sebuah aturan dibaca, urutan prioritas antaraturan, dan konvensi pribadi pemiliknya. Semua file aturan ditulis dalam bahasa Inggris.

## Mulai cepat

Anda memerlukan `git` dan `bash`. Installer sudah diuji di macOS, tetapi belum diuji di Linux maupun WSL (Linux di dalam Windows).

```sh
git clone https://github.com/irfnd/software-engineering-rules.git
cd software-engineering-rules
./install.sh
```

> [!IMPORTANT]
> Konvensi pribadi diubah di rule nomor 02, yaitu [`rules/02-personal-conventions.md`](rules/02-personal-conventions.md). Isinya kebiasaan pemilik repositori: komentar kode ditulis seperlunya, dan pesan commit tidak mencantumkan atribusi AI. Sesuaikan dengan kebiasaan Anda sebelum memasang. Kalau sudah telanjur memasang, ubah file tersebut lalu jalankan `./install.sh` sekali lagi.
>
> Jangan ganti nama file maupun judul `# Personal Conventions`. Nama filenya dirujuk oleh `00-index.md`, dan judulnya diperiksa oleh `scripts/test.sh`.

## Daftar rules

Aturan nomor 00 sampai 02 selalu dibaca agent. Aturan lainnya baru dipakai saat agent membuka atau mengubah file yang berkaitan.

| File                                                                 | Membahas apa                                       | Sumber                                | Kapan dipakai                                                                   |
| -------------------------------------------------------------------- | -------------------------------------------------- | ------------------------------------- | ------------------------------------------------------------------------------- |
| [`00-index.md`](rules/00-index.md)                                   | Urutan prioritas dan takaran penerapan aturan      | Ditulis untuk repositori ini          | Selalu                                                                          |
| [`01-pragmatic-programmer.md`](rules/01-pragmatic-programmer.md)     | Cara kerja sehari-hari yang bertanggung jawab      | The Pragmatic Programmer              | Selalu                                                                          |
| [`02-personal-conventions.md`](rules/02-personal-conventions.md)     | Komentar kode dan pesan commit                     | Konvensi pribadi                      | Selalu                                                                          |
| [`10-software-design.md`](rules/10-software-design.md)               | Merancang modul dan API agar tetap sederhana       | A Philosophy of Software Design       | File kode                                                                       |
| [`11-refactoring.md`](rules/11-refactoring.md)                       | Merapikan kode tanpa mengubah perilakunya          | Refactoring (Martin Fowler)           | File kode                                                                       |
| [`12-legacy-code.md`](rules/12-legacy-code.md)                       | Mengubah kode yang minim test dengan aman          | Working Effectively with Legacy Code  | File kode                                                                       |
| [`20-clean-architecture.md`](rules/20-clean-architecture.md)         | Batas antarbagian aplikasi dan arah dependensinya  | Clean Architecture                    | File kode                                                                       |
| [`30-domain-design.md`](rules/30-domain-design.md)                   | Memodelkan aturan bisnis                           | Domain-Driven Design Distilled        | Folder seperti `domain/`, `entities/`, `use-cases/`, dan `application/`         |
| [`40-data-systems.md`](rules/40-data-systems.md)                     | Database, antrean, cache, dan event                | Designing Data-Intensive Applications | Migrasi, skema, file `.sql` dan `.prisma`, repository, queue, cache, event      |
| [`50-production-reliability.md`](rules/50-production-reliability.md) | Menjaga aplikasi tetap andal saat dipakai pengguna | Release It!                           | Dockerfile, compose, CI, infrastruktur, HTTP client, worker, webhook, deployment |

Kalau ada petunjuk yang saling bertentangan, urutan yang diutamakan adalah:

1. permintaan Anda dalam percakapan,
2. aturan milik proyek (misalnya `CLAUDE.md` atau `AGENTS.md`),
3. kebenaran program, keamanan, dan keselamatan data,
4. konvensi pribadi,
5. aturan dari buku.

Aturan yang selalu dibaca berukuran sekitar 10,8 KB, atau kira-kira 2.700 token (satuan teks yang dihitung model AI). Saat agent bekerja dengan file kode, totalnya menjadi sekitar 34 KB atau 8.500 token. OpenCode dan Codex memerlukan sedikit tambahan untuk daftar pola file.

## Instalasi

```sh
./install.sh                      # semua agent yang terdeteksi
./install.sh codex opencode       # agent tertentu saja
```

Nama agent yang bisa dipakai adalah `claude`, `codex`, `opencode`, dan `antigravity`. Jika Anda tidak menyebut nama, installer memasang aturan ke setiap agent yang perintahnya bisa dijalankan dari terminal atau yang folder pengaturannya sudah ada. Untuk memperbarui, jalankan `git pull` lalu `./install.sh`.

| Agent       | Lokasi pemasangan                                                        | Cara aturan bersyarat dimuat          |
| ----------- | ------------------------------------------------------------------------ | ------------------------------------- |
| Claude Code | `~/.claude/rules/engineering/`                                           | Otomatis, lewat `paths`               |
| Antigravity | Plugin `~/.gemini/config/plugins/software-engineering-rules/`            | Otomatis, lewat `trigger: glob`       |
| OpenCode    | `~/.config/opencode/AGENTS.md` dan `~/.config/opencode/engineering-rules/` | Agent diminta membaca file yang cocok |
| Codex       | `~/.codex/AGENTS.md` dan `~/.codex/engineering-rules/`                   | Agent diminta membaca file yang cocok |

Di OpenCode dan Codex, aturan bersyarat hanya berupa instruksi, sehingga penerapannya bergantung pada kepatuhan agent. Jika folder pengaturan Anda dipindahkan lewat `CLAUDE_CONFIG_DIR`, `CODEX_HOME`, atau `XDG_CONFIG_HOME`, installer akan mengikutinya.

### Pengaturan yang sudah Anda miliki

- Tulisan Anda di `AGENTS.md` tetap utuh. Installer hanya mengelola bagian di antara penanda `software-engineering-rules:begin` dan `software-engineering-rules:end`. Sebelum mengubah file yang sudah ada, installer menyimpan salinannya sebagai `AGENTS.md.bak.<waktu>`.
- Saat aturan diperbarui, versi lamanya dipindahkan ke `rules-backup/` (untuk Antigravity: `plugins-backup/`). Folder cadangan ini berada di luar folder yang dibaca agent sebagai aturan.
- Jika `AGENTS.override.md` milik Codex ada isinya, Codex hanya membaca file itu. Karena itu, installer menulis ke sana.
- OpenCode berhenti membaca `~/.claude/CLAUDE.md` begitu `~/.config/opencode/AGENTS.md` ada. Kalau Anda masih membutuhkan isi `CLAUDE.md`, salin ke `AGENTS.md` di luar kedua penanda.

### Memeriksa hasil pemasangan

- Claude Code: jalankan `/memory`, atau mulai dengan `claude --debug`.
- Antigravity: jalankan `agy plugin list`, lalu pastikan `software-engineering-rules` muncul.
- OpenCode dan Codex: buka `AGENTS.md` dan cari penanda `software-engineering-rules`.

### Menghapus pemasangan

Untuk Claude Code dan Antigravity, hapus folder yang tercantum di tabel. Untuk OpenCode dan Codex, hapus bagian di antara kedua penanda (termasuk penandanya) dari `AGENTS.md`, lalu hapus folder `engineering-rules/`. Jika `AGENTS.md` menjadi kosong, file itu boleh dihapus.

### Mematikan atribusi commit di Claude Code (disarankan)

Rule nomor 02 sudah melarang atribusi di pesan commit. Cara yang paling pasti adalah mematikannya lewat pengaturan Claude Code. Salin bagian `attribution` dari [`extras/settings-attribution.json`](extras/settings-attribution.json) ke `~/.claude/settings.json` tanpa menghapus pengaturan lain:

```json
{
  "attribution": {
    "commit": "",
    "pr": "",
    "sessionUrl": false
  }
}
```

| Pengaturan          | Yang dihilangkan                                      |
| ------------------- | ----------------------------------------------------- |
| `commit: ""`        | Baris `Co-Authored-By` di pesan commit                |
| `pr: ""`            | Baris "Generated with Claude Code" di deskripsi PR    |
| `sessionUrl: false` | Baris `Claude-Session` pada sesi cloud/Remote Control |

## Isi folder

```text
.
├── install.sh      memasang aturan ke semua agent
├── rules/          sumber utama seluruh aturan
├── scripts/
│   ├── build.sh    menyusun ulang aturan buku dari repositori sumber
│   └── test.sh     menguji installer di folder sementara
├── extras/         pengaturan tambahan yang disalin secara manual
└── licenses/       lisensi pihak ketiga
```

## Mengapa buku-buku ini

Repositori sumber menyediakan [tabel kecocokan](https://github.com/ciembor/agent-rules-books/blob/main/docs/COMPATIBILITY.md) untuk 14 buku. Delapan buku yang dipakai di sini dinilai saling melengkapi, dan masing-masing mengisi satu peran. Buku lain tidak disertakan karena menurut tabel tersebut pembahasannya tumpang tindih:

| Tidak disertakan                          | Tumpang tindih dengan                                    |
| ----------------------------------------- | -------------------------------------------------------- |
| Clean Code                                | A Philosophy of Software Design, The Pragmatic Programmer |
| Code Complete                             | The Pragmatic Programmer                                 |
| Refactoring.Guru                          | Refactoring                                              |
| Domain-Driven Design (Evans)              | DDD Distilled                                            |
| Implementing Domain-Driven Design         | DDD Distilled, Clean Architecture                        |
| Patterns of Enterprise Application Architecture | DDD Distilled, Clean Architecture                  |

Kalau Anda tetap membutuhkan salah satunya, pasang sebagai *skill* (hanya dimuat saat diperlukan), bukan sebagai rule. Perintah ini memerlukan Node.js:

```sh
npx skills add ciembor/agent-rules-books --skill clean-code
```

## Menyesuaikan isi

Semua perubahan dilakukan di folder `rules/`. Format khusus tiap agent dibuat otomatis saat pemasangan. Setelah mengubah sesuatu, jalankan `./scripts/test.sh`, kemudian `./install.sh`.

- Konvensi pribadi ada di [`rules/02-personal-conventions.md`](rules/02-personal-conventions.md).
- Cakupan sebuah aturan ditentukan oleh pola `paths` di bagian atas filenya. Awalan `**/` membuat pola itu berlaku di proyek mana pun.
- Untuk menghemat konteks, ganti isi file dengan versi `*.nano.md` dari repositori sumber, atau hapus aturan yang tidak Anda perlukan. Perlu diingat, `test.sh` memeriksa file nomor 00, 02, dan 11, jadi menghapus salah satunya membuat pengujian gagal.
- Aturan milik proyek tetap diutamakan karena `00-index.md` meminta agent mengikutinya. Namun, menurut dokumentasi Claude Code, tidak ada mekanisme yang menimpa aturan secara otomatis. Jaga agar keduanya tidak bertentangan.
- Untuk mengambil pembaruan dari sumber, salin repositorinya ke `~/agent-rules-books` (atau tentukan lokasi lain lewat variabel `SRC`), lalu jalankan `./scripts/build.sh`. Script ini menimpa semua file aturan buku, termasuk pola `paths` yang Anda ubah. Supaya perubahan pola tidak hilang, ubah juga di `scripts/build.sh`.

## Lisensi

Seluruh isi repositori memakai lisensi MIT, dengan dua pemegang hak cipta:

- Teks aturan buku (file `01` dan `10` sampai `50`, selain bagian `paths`) berasal dari agent-rules-books, (c) 2026 Maciej Ciemborowicz. Lihat [`licenses/agent-rules-books.txt`](licenses/agent-rules-books.txt).
- Tambahan di repositori ini (script, `00-index.md`, `02-personal-conventions.md`, pola `paths`, dan dokumentasi) milik Irfandi Iqbal Abimanyu, (c) 2026. Lihat [`LICENSE`](LICENSE).
