# PowerGym — Dokumentasi Lengkap Sistem

PowerGym Mobile adalah aplikasi berbasis Flutter yang dikembangkan untuk mendukung operasional internal pusat kebugaran. Aplikasi ini terhubung dengan PowerGym Laravel REST API untuk mengakses data dan menjalankan proses bisnis. Seluruh akses database dilakukan melalui backend, sehingga aplikasi Mobile tidak berkomunikasi langsung dengan database.

PowerGym Mobile ditujukan untuk pengguna internal dengan peran Owner, Admin, dan Kasir. Aplikasi ini bukan aplikasi login mandiri yang digunakan oleh anggota gym.

Target platform yang tersedia pada repositori ini adalah Android.

**Repositori terkait:**
- **PowerGym API:** https://github.com/alhilalakbar/powergym-api
- **PowerGym Mobile:** https://github.com/alhilalakbar/powergym_mobile

## Daftar Isi

- [Fitur](#fitur)
- [Teknologi yang Digunakan](#teknologi-yang-digunakan)
- [Arsitektur](#arsitektur)
- [Struktur Proyek](#struktur-proyek)
- [Penyiapan Repositori](#penyiapan-repositori)
- [Lingkungan Pengembangan](#lingkungan-pengembangan)
- [Penyiapan Backend](#penyiapan-backend)
- [Penyiapan Aplikasi Mobile](#penyiapan-aplikasi-mobile)
- [Konfigurasi API](#konfigurasi-api)
- [Firebase, NFC, RFID, dan Bluetooth](#firebase-nfc-rfid-dan-bluetooth)
- [Persyaratan Perangkat Android](#persyaratan-perangkat-android)
- [Menghubungkan Perangkat Android](#menghubungkan-perangkat-android)
- [Menjalankan Aplikasi](#menjalankan-aplikasi)
- [Hasil Build Android](#hasil-build-android)
- [Pengujian dan Kualitas Kode](#pengujian-dan-kualitas-kode)
- [Dukungan Platform](#dukungan-platform)
- [Pemecahan Masalah](#pemecahan-masalah)
- [Keterbatasan yang Diketahui](#keterbatasan-yang-diketahui)
- [Dokumentasi Resmi](#dokumentasi-resmi)
- [Kebijakan Proyek](#kebijakan-proyek)

## Fitur

PowerGym Mobile menyediakan berbagai modul untuk mendukung kegiatan operasional pusat kebugaran.

Fitur yang tersedia dalam kode sumber meliputi:

- **Autentikasi dan operasional:** login, pemulihan sesi, logout, perubahan profil dan kata sandi, dashboard, manajemen member, membership, kunjungan, status member, serta check-in member.
- **RFID dan transaksi:** manajemen kartu RFID, pembayaran membership, penjualan, dan riwayat transaksi.
- **Master data:** manajemen paket membership, produk, kategori, pemasok, dan pengguna.
- **Pembelian dan persediaan:** permintaan pembelian, pembelian stok, penerimaan pembelian, stok awal, laporan, dan pengelolaan data melalui Recycle Bin.
- **Fitur perangkat dan pendukung:** registrasi Firebase Cloud Messaging, pembacaan UID NFC, pencetakan termal melalui Bluetooth, pembuatan dan pratinjau struk PDF, berbagi dokumen, serta pengaturan aplikasi.

Ketersediaan modul dalam source code tidak selalu berarti seluruh alur operasional telah diuji pada setiap kombinasi perangkat dan lingkungan backend.

## Teknologi yang Digunakan

| Komponen | Penggunaan | Teknologi |
|---|---|---|
| Flutter | Kerangka kerja aplikasi | Stable 3.47.8 |
| Dart | Bahasa pemrograman | 3.13.7 |
| State Management | Pengelolaan state dan dependensi | `flutter_riverpod` |
| HTTP Client | Komunikasi dengan REST API | `dio` |
| Routing | Navigasi dan pengalihan rute | `go_router` |
| Secure Storage | Penyimpanan token akses | `flutter_secure_storage` |
| NFC | Pembacaan tag dan UID NFC | `flutter_nfc_kit` 3.7.0 |
| Firebase | Inisialisasi dan notifikasi push | `firebase_core`, `firebase_messaging` |
| Bluetooth Printer | Pencetakan termal | `flutter_esc_pos_bluetooth_universal` |
| PDF | Pembuatan dan pratinjau dokumen | `pdf`, `pdfx`, `share_plus` |
| Backend | REST API dan logika bisnis | Laravel, Sanctum |
| Database | Penyimpanan data operasional | MySQL/MariaDB |

Daftar dependency aplikasi dikelola melalui `pubspec.yaml`, sedangkan `pubspec.lock` menyimpan versi package yang telah diselesaikan.

Pertahankan `pubspec.lock` di repositori agar setiap developer menggunakan versi dependency yang konsisten.

## Arsitektur

PowerGym Mobile menggunakan pendekatan **Feature-First Architecture** untuk memisahkan kode berdasarkan tanggung jawab dan modul bisnis.

Alur komunikasi aplikasi:

```text
Halaman / Widget
       |
       v
Riverpod Provider / Notifier
       |
       v
Feature Repository
       |
       v
ApiClient
       |
       v
Dio HTTP Client
       |
       v
PowerGym Laravel REST API
       |
       v
MySQL / MariaDB
```

Pembagian direktori utama:

- `core/` berisi infrastruktur lintas fitur, seperti penyimpanan autentikasi, networking, penanganan exception, routing, navigasi, tema, formatter, NFC, notifikasi, dan layanan printer.
- `features/` berisi modul bisnis. Setiap feature umumnya memiliki `data/models`, `data/repositories`, file payload atau query opsional, serta `presentation/pages`, `presentation/widgets`, dan `presentation/viewmodels`.
- `shared/` berisi model yang dapat digunakan ulang dan layanan dokumen transaksi.
- `widgets/` berisi komponen antarmuka Mobile yang dapat digunakan ulang serta komponen untuk menangani status asinkron.

### Komunikasi dengan Backend

Konfigurasi alamat API dikelola melalui `ApiConfig`, yang membaca Dart define bernama `API_BASE_URL`.

Repository mengirimkan path relatif kepada `ApiClient`, kemudian `ApiClient` menggunakan Dio untuk berkomunikasi dengan Laravel REST API.

Setelah proses login berhasil, token autentikasi Laravel Sanctum disimpan menggunakan `flutter_secure_storage`. Interceptor Dio menambahkan token Bearer pada setiap request yang memerlukan autentikasi.

Apabila server mengembalikan respons tanpa otorisasi, sesi lokal akan dihapus sesuai mekanisme penanganan autentikasi aplikasi.

### Autentikasi dan Otorisasi

Aplikasi mendukung tiga peran pengguna internal:

- Owner
- Admin
- Kasir

Pembatasan rute dan penyembunyian menu pada Flutter merupakan bagian dari pengelolaan pengalaman pengguna (UX). Backend tetap bertanggung jawab sebagai batas keamanan utama dengan memvalidasi autentikasi dan otorisasi pada setiap endpoint yang memerlukan perlindungan.

## Struktur Proyek

Struktur utama repositori:

```text
powergym_mobile/
├── android/
│   ├── app/
│   │   ├── src/main/AndroidManifest.xml
│   │   ├── src/main/kotlin/com/powergym/mobile/MainActivity.kt
│   │   ├── build.gradle.kts
│   │   └── google-services.json
│   ├── build.gradle.kts
│   ├── gradle.properties
│   ├── gradle/wrapper/gradle-wrapper.properties
│   └── settings.gradle.kts
├── assets/
│   └── images/
│       └── power_gym_logo.png
├── lib/
│   ├── core/
│   ├── features/
│   ├── shared/
│   ├── widgets/
│   ├── firebase_options.dart
│   └── main.dart
├── test/
│   ├── auto_sizing_title_test.dart
│   ├── dashboard_model_test.dart
│   └── report_value_formatter_test.dart
├── analysis_options.yaml
├── pubspec.lock
└── pubspec.yaml
```

Entry point aplikasi berada pada `lib/main.dart`.

File tersebut bertanggung jawab untuk menginisialisasi Firebase, membuat Riverpod scope, menginisialisasi notifikasi setelah autentikasi, dan menjalankan `MaterialApp.router`.

Direktori seperti `build/` dan `.dart_tool/` merupakan hasil generate atau build sehingga tidak dicantumkan sebagai bagian dari struktur source code utama.

## Penyiapan Repositori

PowerGym Mobile dan PowerGym API merupakan dua repositori terpisah. Keduanya dapat disimpan dalam direktori kerja yang berbeda.

### Mendapatkan Kode Sumber PowerGym Mobile

Repositori resmi PowerGym Mobile:

https://github.com/alhilalakbar/powergym_mobile

Buka terminal Linux atau Windows PowerShell, kemudian buat direktori kerja.

**Linux:**

```bash
mkdir -p ~/projects
cd ~/projects

git clone https://github.com/alhilalakbar/powergym_mobile.git

cd powergym_mobile
```

**Windows PowerShell:**

```powershell
New-Item -ItemType Directory -Force "$HOME\projects" | Out-Null

Set-Location "$HOME\projects"

git clone https://github.com/alhilalakbar/powergym_mobile.git

Set-Location .\powergym_mobile
```

Setelah proses clone selesai, terminal harus berada di direktori `powergym_mobile`, yaitu direktori yang berisi `pubspec.yaml`.

Jika source code Mobile berada di dalam monorepo, gunakan direktori yang sesuai:

```bash
cd ~/power-gym/frontend/mobile/powergym_mobile
```

Pastikan direktori proyek sudah benar:

```bash
pwd
ls
test -f pubspec.yaml
```

Perintah terakhir harus berhasil dan file `pubspec.yaml` harus tersedia.

### Mendapatkan PowerGym API

Repositori resmi backend:

https://github.com/alhilalakbar/powergym-api

**Linux:**

```bash
mkdir -p ~/projects
cd ~/projects

git clone https://github.com/alhilalakbar/powergym-api.git

cd powergym-api
```

**Windows PowerShell:**

```powershell
New-Item -ItemType Directory -Force "$HOME\projects" | Out-Null

Set-Location "$HOME\projects"

git clone https://github.com/alhilalakbar/powergym-api.git

Set-Location .\powergym-api
```

PowerGym API diperlukan untuk autentikasi, otorisasi, operasi CRUD, transaksi, laporan, dan pengelolaan data operasional.

Backend bertanggung jawab atas akses database dan penerapan aturan bisnis aplikasi.

## Lingkungan Pengembangan

### Perangkat yang Diperlukan

Sebelum menjalankan proyek, siapkan perangkat pengembangan berikut:

- Git.
- Flutter SDK dan Dart SDK.
- JDK yang kompatibel dengan konfigurasi Flutter, Gradle, dan Android pada proyek.
- Android SDK Command-line Tools.
- Android SDK Platform, Build-Tools, dan Platform-Tools.
- Android NDK apabila diperlukan oleh native plugin.
- PHP dan Composer untuk menjalankan backend.
- Database yang kompatibel dengan MySQL. PowerGym API menggunakan MariaDB sebagai database operasional.

Android Studio tidak wajib digunakan. Android SDK dapat dikelola secara mandiri menggunakan Android SDK Command-line Tools dan `sdkmanager`.

### Referensi Lingkungan Pengembangan

Berikut konfigurasi komputer pengembangan yang digunakan:

| Perangkat | Konfigurasi |
|---|---|
| Sistem operasi | Linux Mint 22.3 |
| Flutter | Stable 3.47.8 |
| Dart | 3.13.7 |
| Android SDK | `/home/hillal/Android/Sdk` |
| Android Platform | `android-36` |
| Build-Tools | `36.0.0` |
| NDK | `28.2.13676358` |
| Java | OpenJDK 21.0.13.1 |
| Gradle Wrapper | 9.3.1 |
| Android Gradle Plugin | 9.1.0 |
| Kotlin Plugin | 2.4.0 |

Konfigurasi tersebut merupakan referensi lingkungan pengembangan, bukan persyaratan minimum untuk seluruh komputer yang menjalankan proyek.

### Memasang Flutter dan Memeriksa Kesiapan Komputer

Flutter SDK merupakan perangkat utama untuk mengembangkan aplikasi ini.

Dart SDK sudah disertakan dalam Flutter SDK sehingga tidak perlu dipasang secara terpisah apabila Flutter telah terinstal dengan benar.

1. Buka dokumentasi instalasi resmi Flutter:

   https://docs.flutter.dev/install

2. Pilih sistem operasi yang digunakan, kemudian ikuti petunjuk pengunduhan Flutter SDK.

3. Ekstrak Flutter SDK ke direktori yang mudah diakses.

4. Tambahkan direktori `bin` Flutter ke `PATH`.

   Contoh apabila Flutter diekstrak ke `~/flutter` pada Linux:

   ```bash
   export PATH="$HOME/flutter/bin:$PATH"
   ```

   Simpan konfigurasi tersebut pada file konfigurasi shell, misalnya `~/.bashrc` untuk Bash.

   Pada Windows, tambahkan direktori `bin` Flutter melalui Environment Variables.

5. Buka kembali terminal, kemudian jalankan pemeriksaan:

   ```bash
   git --version
   flutter --version
   dart --version
   java -version
   flutter doctor -v
   ```

Keterangan:

- `git --version` memeriksa instalasi Git.
- `flutter --version` menampilkan versi Flutter yang digunakan.
- `dart --version` memeriksa Dart SDK.
- `java -version` menampilkan versi Java.
- `flutter doctor -v` memeriksa kesiapan Flutter dan perangkat pengembangan Android.

Perhatikan setiap bagian yang menampilkan error atau warning. Pastikan komponen yang dibutuhkan sudah tersedia sebelum menjalankan build Android.

Android Studio tidak wajib untuk mengedit atau menjalankan perintah Flutter, tetapi Android SDK tetap diperlukan untuk membangun aplikasi Android.

### Instalasi Android SDK Tanpa Android Studio

Android SDK dapat dipasang dan dikelola melalui Android SDK Command-line Tools.

1. Unduh Android SDK Command-line Tools melalui dokumentasi resmi:

   https://developer.android.com/tools

2. Buat direktori SDK:

   ```bash
   mkdir -p "$HOME/Android/Sdk/cmdline-tools"
   ```

3. Ekstrak archive yang telah diunduh.

4. Tempatkan file hasil ekstraksi ke direktori:

   ```text
   $HOME/Android/Sdk/cmdline-tools/latest/bin/sdkmanager
   ```

5. Atur variabel lingkungan dan `PATH`:

   ```bash
   export ANDROID_HOME="$HOME/Android/Sdk"
   export ANDROID_SDK_ROOT="$ANDROID_HOME"

   export PATH="$HOME/flutter/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"
   ```

   Simpan konfigurasi tersebut pada file konfigurasi shell agar tetap tersedia pada terminal berikutnya.

   `ANDROID_HOME` dan `ANDROID_SDK_ROOT` harus menunjuk ke direktori SDK yang sama.

6. Instal komponen Android SDK:

   ```bash
   sdkmanager \
     "platform-tools" \
     "platforms;android-36" \
     "build-tools;36.0.0" \
     "ndk;28.2.13676358"
   ```

7. Terima lisensi Android SDK:

   ```bash
   sdkmanager --licenses
   flutter doctor --android-licenses
   ```

8. Periksa kembali kesiapan Android SDK:

   ```bash
   flutter doctor -v
   flutter devices
   ```

#### Memeriksa Instalasi ADB

Apabila terdapat lebih dari satu instalasi Android Debug Bridge (ADB), periksa terlebih dahulu:

```bash
type -a adb
adb version
flutter devices
```

Pastikan direktori `$ANDROID_HOME/platform-tools` berada lebih awal pada `PATH` agar ADB dari Android SDK yang digunakan menjadi prioritas.

Jangan menghapus instalasi Android SDK lain tanpa memastikan bahwa instalasi tersebut tidak digunakan oleh aplikasi atau perangkat pengembangan lainnya.

## Penyiapan Backend

PowerGym Mobile memerlukan PowerGym API untuk menjalankan sebagian besar fungsi operasional.

Bagian ini menjelaskan penyiapan backend Laravel untuk lingkungan pengembangan lokal.

### Persyaratan PHP dan Composer

PowerGym API menggunakan teknologi berikut:

- PHP `^8.3`.
- Laravel Framework `^13.17`.
- Laravel Sanctum `^4.3`.
- PHPUnit `^12.5.12` sebagai dependency pengembangan.
- Database MySQL/MariaDB.

Dependensi yang digunakan backend memerlukan ekstensi PHP berikut:

```text
ctype
dom
fileinfo
filter
gd
hash
iconv
json
libxml
mbstring
openssl
phar
session
simplexml
sodium
tokenizer
xml
xmlreader
xmlwriter
zip
zlib
```

Nama paket sistem operasi dapat berbeda bergantung pada distribusi Linux dan versi PHP yang digunakan.

Periksa lingkungan PHP dan Composer:

```bash
php -v
php -m
composer --version
composer check-platform-reqs
```

Perintah `composer check-platform-reqs` digunakan untuk memastikan bahwa platform lokal memenuhi persyaratan dependency backend.

### Instalasi dan Konfigurasi API

Masuk ke direktori backend:

```bash
cd ~/projects/powergym-api
```

Pasang dependency:

```bash
composer install
```

Buat file konfigurasi lingkungan:

```bash
cp .env.example .env
```

Generate application key:

```bash
php artisan key:generate
```

Buat database pengembangan menggunakan perangkat administrasi database, kemudian sesuaikan konfigurasi `.env`.

Contoh konfigurasi database:

```dotenv
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=power_gym
DB_USERNAME=your_local_database_user
DB_PASSWORD=your_local_database_password
```

File `.env.example` juga menyediakan konfigurasi Sanctum stateful domain, session, queue, cache, dan penyimpanan dokumen.

Sesuaikan seluruh nilai tersebut dengan lingkungan lokal.

Jangan menyimpan kredensial database, token, application key, atau informasi rahasia lainnya ke README maupun repositori Git.

### Migrasi Database

Pastikan database pengembangan sudah dibuat dan konfigurasi `.env` menunjuk ke database yang benar.

Untuk database pengembangan kosong, jalankan:

```bash
cd ~/projects/powergym-api

php artisan migrate
```

Perintah tersebut menjalankan migration untuk membentuk struktur database sesuai definisi backend.

**Perhatian:** jangan menjalankan `migrate:fresh`, `migrate:refresh`, `db:wipe`, atau perintah destruktif lainnya terhadap database yang belum diketahui atau database operasional.

Gunakan perintah migrasi sesuai prosedur pengembangan backend dan pastikan target database sudah benar.

### Role dan Seeder Aplikasi

PowerGym API menyediakan `DatabaseSeeder` yang menjalankan beberapa seeder utama.

Urutan seeder yang digunakan:

1. `RoleSeeder` — membuat peran Owner, Admin, dan Kasir dengan ID masing-masing 1, 2, dan 3.
2. `UserSeeder` — membuat akun pengembangan dan menggunakan role yang telah tersedia.
3. `CategorySeeder`.
4. `SupplierSeeder`.
5. `ProductSeeder`.
6. `MemberSeeder`.
7. `MembershipPackageSeeder`.

Terdapat juga `MembershipFixtureSeeder` dan `PurchasingFixtureSeeder` pada source code backend. Kedua fixture tersebut tidak dipanggil oleh `DatabaseSeeder`, sehingga tidak otomatis dijalankan ketika seeder standar aplikasi digunakan.

Setelah migration berhasil dan database dipastikan merupakan database pengembangan yang benar, jalankan:

```bash
cd ~/projects/powergym-api

php artisan db:seed --class='Database\Seeders\DatabaseSeeder'
```

### Akun Pengembangan Awal

`UserSeeder` membuat beberapa akun pengembangan untuk peran Owner, Admin, dan Kasir.

Username yang tersedia antara lain:

- `owner`
- `admin1`
- `kasir1`

Terdapat pula beberapa akun pengembangan tambahan yang didefinisikan di dalam source code backend.

Kredensial tersebut hanya digunakan untuk pengembangan lokal. Jangan menggunakan kredensial pengembangan pada lingkungan produksi, lingkungan bersama, atau deployment publik.

Untuk alasan keamanan, README ini tidak mencantumkan kata sandi yang ditulis langsung di dalam seeder. Developer dapat memeriksa source code backend atau mengikuti prosedur kredensial internal yang telah disetujui untuk mendapatkan akses lokal.

**Catatan konfigurasi password:**

`.env.example` memiliki variabel berikut:

```dotenv
SEED_OWNER_PASSWORD=
SEED_ADMIN_PASSWORD=
SEED_KASIR_PASSWORD=
```

Namun, implementasi `UserSeeder` saat ini tidak membaca ketiga variabel tersebut. Mengubah nilainya tidak akan mengubah kata sandi yang digunakan oleh implementasi seeder saat ini.

Setelah seeder selesai dijalankan, gunakan akun pengembangan yang tersedia untuk menguji autentikasi aplikasi.

Apabila login gagal, periksa database yang digunakan, hasil seeding, username, kata sandi pengembangan, dan konfigurasi rute API.

### Menjalankan Laravel API

Jalankan server Laravel menggunakan binding yang dapat menerima koneksi dari emulator atau perangkat Android melalui jaringan:

```bash
cd ~/projects/powergym-api

php artisan serve --host=0.0.0.0 --port=8000
```

Binding `0.0.0.0` memungkinkan server menerima koneksi melalui antarmuka jaringan komputer host.

Konfigurasi ini digunakan untuk pengembangan lokal dan bukan untuk deployment produksi.

Lingkungan produksi memerlukan web server atau reverse proxy, HTTPS, serta konfigurasi deployment yang sesuai.

Alamat dasar API secara bawaan:

```text
http://localhost:8000/api/v1
```

Jika backend menggunakan host atau port berbeda, sesuaikan nilai `API_BASE_URL` pada aplikasi Mobile.

### Memeriksa Rute dan Konektivitas API

Untuk melihat daftar rute API yang tersedia:

```bash
cd ~/projects/powergym-api

php artisan route:list --path=api/v1
```

Endpoint publik yang dapat digunakan untuk pemeriksaan awal:

```text
GET  /api/v1/health
POST /api/v1/auth/login
```

Endpoint `GET /api/v1/health` tidak memerlukan autentikasi dan dapat digunakan untuk memeriksa keterjangkauan API.

Untuk menguji dari komputer host Linux, jalankan ketika server Laravel aktif:

```bash
curl http://127.0.0.1:8000/api/v1/health
```

#### Menggunakan Android Emulator

Android Emulator menyediakan alamat khusus `10.0.2.2` untuk mengakses loopback komputer host.

Jalankan aplikasi menggunakan:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

Alamat `10.0.2.2` digunakan oleh aplikasi yang berjalan di dalam Android Emulator. Alamat tersebut bukan pengganti `127.0.0.1` ketika menguji API dari terminal Linux host.

#### Menggunakan Perangkat Android Fisik

Untuk perangkat Android fisik, gunakan alamat IP LAN komputer yang menjalankan backend.

Format URL:

```text
http://YOUR_COMPUTER_LAN_IP:8000/api/v1/health
```

Jalankan aplikasi:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://YOUR_COMPUTER_LAN_IP:8000/api/v1
```

Ganti `YOUR_COMPUTER_LAN_IP` dengan alamat IP komputer yang dapat dijangkau perangkat Android.

Pastikan:

- Komputer dan perangkat Android memiliki konektivitas jaringan.
- Server Laravel berjalan dengan binding yang sesuai.
- Firewall mengizinkan koneksi ke port backend.
- Perangkat Android dapat menjangkau alamat IP komputer.

Keberadaan endpoint pada source code tidak otomatis menjamin server dapat diakses. Konektivitas tetap bergantung pada konfigurasi dan kondisi lingkungan pengembangan.

## Penyiapan Aplikasi Mobile

Setelah repository berhasil di-clone, masuk ke direktori PowerGym Mobile.

Contoh pada Linux:

```bash
cd ~/projects/powergym_mobile
```

Jika menggunakan monorepo:

```bash
cd ~/power-gym/frontend/mobile/powergym_mobile
```

Contoh pada Windows PowerShell:

```powershell
Set-Location "$HOME\projects\powergym_mobile"
```

Pastikan terminal berada pada direktori yang berisi `pubspec.yaml`.

Linux:

```bash
pwd
ls
test -f pubspec.yaml
```

Windows PowerShell:

```powershell
Get-Location
Get-ChildItem
Test-Path pubspec.yaml
```

### Memasang Dependency

Setelah mendapatkan source code, jalankan:

```bash
flutter pub get
```

Perintah tersebut mengambil package yang sudah dideklarasikan di `pubspec.yaml` dan menyelesaikan dependency berdasarkan batas versi yang ditentukan.

`flutter pub get` tidak menambahkan package baru ke daftar dependency proyek.

Jalankan perintah ini ketika:

- Baru selesai melakukan `git clone`.
- Baru membuka proyek di komputer lain.
- `pubspec.yaml` atau `pubspec.lock` berubah setelah mengambil pembaruan dari Git.
- Flutter meminta dependency diselesaikan kembali.

Pastikan proses selesai tanpa error sebelum melanjutkan ke tahap berikutnya.

### Memahami Perintah Pengelolaan Package Flutter

Flutter menggunakan Pub untuk mengelola package Dart dan Flutter.

| Perintah | Kegunaan | Kapan Digunakan |
|---|---|---|
| `flutter pub get` | Mengambil package yang telah dideklarasikan | Setelah clone atau perubahan konfigurasi dependency |
| `flutter pub add nama_package` | Menambahkan package baru ke `pubspec.yaml` | Ketika proyek membutuhkan dependency baru |
| `flutter pub upgrade` | Memperbarui dependency sesuai batas versi yang diizinkan | Ketika developer ingin memperbarui dependency |
| `flutter pub outdated` | Memeriksa ketersediaan versi dependency yang lebih baru | Sebelum merencanakan pembaruan dependency |

Contoh penggunaan `flutter pub add`:

```bash
flutter pub add http
```

Perintah tersebut akan menambahkan package `http` ke `pubspec.yaml` dan memperbarui `pubspec.lock`.

Contoh ini hanya menjelaskan penggunaan perintah. PowerGym Mobile sudah menggunakan Dio sebagai HTTP client sehingga tidak perlu menambahkan `http` hanya untuk menjalankan aplikasi.

**Setelah clone, cukup gunakan `flutter pub get`.** Tidak perlu memasang seluruh package satu per satu menggunakan `flutter pub add`.

### Perintah Pemeliharaan Proyek

Beberapa perintah yang dapat digunakan untuk memelihara proyek:

```bash
flutter pub outdated
flutter analyze
flutter test
```

Keterangan:

- `flutter pub outdated` menampilkan status dependency dan versi yang tersedia.
- `flutter analyze` memeriksa masalah statis pada source code Dart.
- `flutter test` menjalankan automated test yang tersedia.

#### Membersihkan Hasil Build

Jika mengalami masalah cache atau hasil build yang tidak konsisten, gunakan:

```bash
flutter clean
flutter pub get
```

`flutter clean` menghapus hasil build dan cache tertentu agar proses build berikutnya dibuat ulang.

Perintah tersebut tidak menghapus source code, tetapi build selanjutnya mungkin membutuhkan waktu lebih lama.

Jangan menghapus `pubspec.lock` sebagai langkah troubleshooting rutin.

Pertahankan `pubspec.lock` di Git untuk menjaga konsistensi versi dependency antarlingkungan pengembangan.

### Konfigurasi Firebase

Repositori PowerGym Mobile menyediakan konfigurasi Firebase berikut:

- `firebase.json`
- `lib/firebase_options.dart`
- `android/app/google-services.json`
- Konfigurasi Google Services Gradle Plugin.

File tersebut digunakan untuk menghubungkan aplikasi dengan proyek Firebase PowerGym.

Jika menggunakan proyek Firebase lain, buat ulang konfigurasi Flutter dan Android melalui prosedur resmi FlutterFire.

Pastikan Android application ID yang didaftarkan adalah:

```text
com.powergym.mobile
```

Jangan memasukkan token, private key, atau informasi rahasia ke dalam dokumentasi dan repositori Git.

Pengiriman notifikasi FCM memerlukan konfigurasi Firebase dan backend yang sesuai. Pastikan kedua komponen tersebut tersedia sebelum menggunakan fitur notifikasi.

## Konfigurasi API

PowerGym Mobile menggunakan Dart define berikut untuk menentukan alamat backend:

```text
API_BASE_URL
```

Aplikasi tidak membaca variabel `API_URL`.

Alamat bawaan yang ditentukan dalam source code:

```text
http://localhost:8000/api/v1
```

Pastikan alamat API selalu menyertakan akhiran `/api/v1`.

### Android Emulator

Gunakan alamat khusus Android Emulator untuk mengakses komputer host:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

`10.0.2.2` memetakan koneksi dari Android Emulator menuju loopback komputer host.

### Perangkat Android Fisik

Gunakan alamat IP LAN komputer yang menjalankan backend:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://YOUR_COMPUTER_LAN_IP:8000/api/v1
```

`localhost` pada perangkat fisik menunjuk ke perangkat itu sendiri, bukan komputer developer.

Ganti placeholder dengan alamat IP LAN komputer yang dapat dijangkau perangkat.

### Keterbatasan HTTP Cleartext

Konfigurasi Android saat ini tidak secara eksplisit mengatur:

```xml
android:usesCleartextTraffic="true"
```

atau `networkSecurityConfig`.

Karena itu, koneksi HTTP LAN pada APK release dapat dipengaruhi kebijakan keamanan jaringan Android.

Untuk produksi, gunakan HTTPS.

Jika lingkungan pengembangan memerlukan HTTP, konfigurasi manifest atau Network Security Configuration mungkin diperlukan dengan pembatasan khusus untuk pengembangan.

Jangan mengaktifkan cleartext traffic secara global untuk aplikasi produksi.

Perubahan konfigurasi keamanan jaringan tersebut harus dilakukan secara terpisah dari proses penyiapan aplikasi.

## Firebase, NFC, RFID, dan Bluetooth

### NFC dan RFID

PowerGym Mobile menggunakan `flutter_nfc_kit` versi 3.7.0 untuk menangani pembacaan NFC.

Implementasinya berada pada:

```text
lib/core/nfc/nfc_reader.dart
```

Layanan tersebut menangani:

- Pemeriksaan ketersediaan perangkat NFC.
- Polling tag NFC.
- Pembacaan `tag.id`.
- Normalisasi UID menggunakan `normalizeRfidUid`.
- Pengiriman UID ke alur kerja RFID dan check-in member.

Implementasi saat ini membaca UID tag dan tidak membaca payload NDEF. Kode sumber juga tidak mendefinisikan filter teknologi yang menjamin dukungan untuk seluruh jenis chip atau standar kartu.

RFID merupakan keluarga teknologi identifikasi radio yang lebih luas, sedangkan aplikasi menggunakan perangkat keras NFC pada smartphone untuk alur kerja RFID yang kompatibel.

Manifest Android mendeklarasikan:

```xml
<uses-permission android:name="android.permission.NFC" />

<uses-feature
    android:name="android.hardware.nfc"
    android:required="false" />
```

NFC tidak wajib untuk menginstal atau menjalankan aplikasi secara umum.

Namun, perangkat harus memiliki perangkat keras NFC dan NFC harus diaktifkan untuk menggunakan fitur registrasi kartu serta check-in member berbasis RFID.

Kompatibilitas kartu dan chip tertentu perlu diperiksa menggunakan perangkat fisik.

### Printer Termal Bluetooth

PowerGym Mobile menyediakan pencetakan termal melalui Bluetooth.

Fitur ini menggunakan package:

```text
flutter_esc_pos_bluetooth_universal
```

Bluetooth bersifat opsional dan hanya diperlukan ketika operator menggunakan printer termal.

Manifest Android mendeklarasikan izin:

```xml
<uses-permission
    android:name="android.permission.BLUETOOTH_SCAN"
    android:usesPermissionFlags="neverForLocation" />

<uses-permission
    android:name="android.permission.BLUETOOTH_CONNECT" />
```

Untuk menggunakan printer, pastikan:

- Bluetooth perangkat aktif.
- Printer sudah dipasangkan melalui pengaturan Android apabila diperlukan.
- Izin Bluetooth telah diberikan.
- Printer mendukung protokol pencetakan yang digunakan aplikasi.

Kompatibilitas tetap bergantung pada model printer dan implementasi Bluetooth yang digunakan.

### Firebase Cloud Messaging

PowerGym Mobile menggunakan Firebase Cloud Messaging (FCM) untuk mendukung notifikasi push.

Setelah autentikasi, aplikasi:

1. Menginisialisasi Firebase Messaging.
2. Meminta izin notifikasi.
3. Mendaftarkan token perangkat ke API.
4. Menangani navigasi ketika notifikasi dibuka.

Pengiriman notifikasi memerlukan proyek Firebase aktif, konfigurasi backend, dan koneksi perangkat yang sesuai.

## Persyaratan Perangkat Android

### Persyaratan Minimum

| Komponen | Persyaratan |
|---|---|
| Sistem operasi | Android API 24 atau lebih baru (Android 7.0+) |
| CPU | Android ABI yang didukung |
| Jaringan | Koneksi ke PowerGym API untuk fitur operasional |
| NFC | Opsional, diperlukan untuk alur RFID |
| Bluetooth | Opsional, diperlukan untuk pencetakan termal |

### Rekomendasi Perangkat

| Komponen | Rekomendasi |
|---|---|
| Sistem operasi | Versi Android modern yang didukung produsen |
| CPU | ARM64 |
| Jaringan | Wi-Fi atau data seluler yang stabil |
| RAM | Memadai untuk menjalankan aplikasi Flutter modern |
| Penyimpanan | Ruang untuk instalasi, cache, dokumen, dan pembaruan |

Konfigurasi Android proyek menggunakan `minSdkVersion` 24 dan target SDK 36.

Angka minimum RAM dan penyimpanan perangkat belum ditetapkan. Kebutuhan aktual dapat berbeda bergantung pada perangkat dan penggunaan aplikasi.

### Persyaratan NFC

Untuk menggunakan fitur RFID dan check-in berbasis NFC, perangkat harus:

- Memiliki perangkat keras NFC.
- Mengaktifkan NFC melalui pengaturan Android.
- Mendukung kartu atau chip yang kompatibel dengan implementasi pembaca aplikasi.

NFC tidak diwajibkan untuk operator yang tidak menggunakan alur kerja tersebut.

### Redmi 13C

Ketersediaan NFC pada Xiaomi Redmi 13C dapat berbeda menurut pasar dan varian perangkat.

Jangan menganggap seluruh Redmi 13C memiliki NFC.

Untuk memastikan ketersediaannya:

1. Buka Pengaturan Android.
2. Cari menu NFC.
3. Pastikan menu tersedia.
4. Aktifkan NFC jika tersedia.
5. Uji pembacaan kartu melalui aplikasi.

Spesifikasi resmi:

https://www.mi.com/global/product/redmi-13c/specs/

## Menghubungkan Perangkat Android

Untuk menggunakan smartphone fisik sebagai perangkat pengembangan:

1. Aktifkan Developer Options.
2. Aktifkan USB Debugging.
3. Hubungkan smartphone ke komputer menggunakan kabel USB.
4. Terima permintaan otorisasi USB Debugging pada perangkat.

Periksa perangkat menggunakan:

```bash
adb devices
flutter devices
```

`adb devices` menampilkan perangkat Android yang dikenali Android Debug Bridge.

`flutter devices` menampilkan perangkat yang dapat digunakan oleh Flutter.

Untuk Android Emulator, jalankan emulator terlebih dahulu sebelum menjalankan aplikasi.

## Menjalankan Aplikasi

Pastikan PowerGym API sudah berjalan dan dapat dijangkau oleh perangkat Android.

### Memeriksa dan Memilih Perangkat

Jalankan dari direktori Mobile:

```bash
flutter devices
adb devices
```

Jika hanya terdapat satu perangkat yang terhubung, Flutter biasanya dapat memilihnya secara otomatis.

Jika terdapat beberapa perangkat, gunakan parameter `-d` dengan ID perangkat yang ditampilkan oleh `flutter devices`.

Contoh:

```bash
flutter run -d DEVICE_ID
```

Ganti `DEVICE_ID` dengan ID perangkat yang tersedia.

### Menjalankan pada Android Emulator

```bash
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

### Menjalankan pada Perangkat Android Fisik

```bash
flutter run \
  --dart-define=API_BASE_URL=http://YOUR_COMPUTER_LAN_IP:8000/api/v1
```

Ganti `YOUR_COMPUTER_LAN_IP` dengan alamat IP LAN komputer yang menjalankan backend.

Login dan fitur operasional membutuhkan koneksi ke PowerGym API.

### Menghentikan Aplikasi

Ketika `flutter run` sedang berjalan di terminal:

- Tekan `q` untuk menghentikan sesi Flutter.
- Gunakan `Ctrl+C` untuk menghentikan proses.
- Tekan `r` untuk menjalankan hot reload selama sesi Flutter masih aktif.

Hot reload memungkinkan perubahan source code tertentu diterapkan tanpa harus menjalankan ulang seluruh aplikasi.

## Hasil Build Android

### Membuat APK Release

Untuk menghasilkan APK release yang digunakan dalam pengujian internal:

```bash
flutter build apk --release \
  --dart-define=API_BASE_URL=http://YOUR_COMPUTER_LAN_IP:8000/api/v1
```

File APK dihasilkan pada:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Alamat API pada contoh tersebut merupakan alamat jaringan LAN pengembangan.

Koneksi HTTP LAN pada APK release memiliki keterbatasan konfigurasi cleartext yang dijelaskan pada bagian [Konfigurasi API](#konfigurasi-api).

### Memasang APK ke Perangkat

Hubungkan perangkat Android melalui USB, kemudian jalankan:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Parameter `-r` digunakan untuk memasang ulang aplikasi tanpa menghapus data aplikasi yang sudah ada apabila memungkinkan.

### Membuat Android App Bundle

Untuk menghasilkan Android App Bundle:

```bash
flutter build appbundle --release \
  --dart-define=API_BASE_URL=https://api.example.com/api/v1
```

Output yang dihasilkan:

```text
build/app/outputs/bundle/release/app-release.aab
```

`api.example.com` hanya merupakan placeholder. Ganti dengan alamat backend HTTPS yang benar sebelum menggunakan konfigurasi untuk deployment.

### Konfigurasi Penandatanganan Rilis

Konfigurasi Gradle saat ini menggunakan:

```kotlin
signingConfig = signingConfigs.getByName("debug")
```

Artinya, build release masih menggunakan konfigurasi penandatanganan debug.

Repositori belum menyediakan:

- `key.properties` untuk produksi.
- Keystore produksi.
- Konfigurasi signing release terpisah.
- Pengelolaan kredensial signing produksi.

Untuk distribusi produksi, diperlukan konfigurasi penandatanganan release menggunakan keystore khusus produksi.

Persiapan distribusi produksi mencakup:

1. Membuat keystore produksi.
2. Menentukan alias kunci.
3. Mengatur password keystore dan password kunci.
4. Mengonfigurasi Gradle untuk release signing.
5. Menyimpan informasi rahasia secara aman.
6. Menyiapkan prosedur pencadangan keystore.
7. Menggunakan Google Play App Signing jika mendistribusikan aplikasi melalui Google Play.

Jangan melakukan commit terhadap keystore, password, token, maupun informasi rahasia penandatanganan ke repositori Git.

APK dan AAB yang dihasilkan menggunakan konfigurasi signing debug ditujukan untuk pengujian internal, bukan distribusi produksi.

## Pengujian dan Kualitas Kode

PowerGym Mobile menyediakan automated test untuk beberapa bagian aplikasi.

Jalankan seluruh pemeriksaan dari direktori Mobile:

```bash
cd ~/projects/powergym_mobile

flutter pub get
flutter analyze
flutter test
```

### Daftar Pengujian

| File Test | Cakupan |
|---|---|
| `test/auto_sizing_title_test.dart` | Penyesuaian ukuran widget pada layout sempit |
| `test/dashboard_model_test.dart` | Penguraian model dashboard dan ketersediaan biaya pembelian |
| `test/report_value_formatter_test.dart` | Pemformatan nilai laporan dan tanggal |

### Pemeriksaan Tambahan

Selain automated test, beberapa bagian memerlukan pengujian melalui lingkungan yang sesuai:

- Komunikasi dengan PowerGym API aktif.
- Autentikasi terhadap backend yang telah dijalankan atau di-deploy.
- Alur CRUD pada perangkat Android.
- Pemindaian perangkat keras NFC.
- Registrasi kartu RFID dan check-in member.
- Pengiriman notifikasi FCM.
- Pencetakan termal melalui Bluetooth.
- Penandatanganan APK release untuk distribusi produksi.

Build yang berhasil tidak otomatis membuktikan seluruh fitur berjalan dengan benar.

Pengujian API, perangkat keras, layanan eksternal, dan konfigurasi distribusi perlu dilakukan sesuai kebutuhan penggunaannya.

## Dukungan Platform

Repositori PowerGym Mobile saat ini berfokus pada Android.

| Platform | Status |
|---|---|
| Android | Target build tersedia |
| Linux | Direktori runner belum tersedia |
| Windows | Direktori runner belum tersedia |
| macOS | Direktori runner belum tersedia |
| iOS | Belum disiapkan sebagai target build |

Dukungan platform pada Flutter SDK tidak otomatis menyediakan runner pada repositori.

Pengembangan target platform lainnya memerlukan penyiapan direktori runner, konfigurasi native, dan penyesuaian dependency sesuai platform yang dituju.

## Pemecahan Masalah

Bagian ini berisi beberapa masalah yang mungkin ditemui selama penyiapan dan penggunaan PowerGym Mobile.

### `API_BASE_URL` Tidak Digunakan

Pastikan menggunakan:

```text
API_BASE_URL
```

Bukan:

```text
API_URL
```

Berikan Dart define tersebut ketika menjalankan atau membangun aplikasi:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

### API Mengembalikan 404

Pastikan URL API menggunakan prefix versi:

```text
http://10.0.2.2:8000/api/v1
```

Periksa juga daftar rute backend:

```bash
php artisan route:list --path=api/v1
```

### Endpoint Health Tidak Dapat Diakses

Pastikan server Laravel berjalan.

Dari terminal Linux host:

```bash
curl http://127.0.0.1:8000/api/v1/health
```

Untuk Android Emulator, gunakan `10.0.2.2` pada konfigurasi aplikasi.

Untuk perangkat Android fisik, gunakan IP LAN komputer yang menjalankan backend.

### Perangkat Fisik Tidak Dapat Menjangkau API

Jangan menggunakan `localhost` untuk menghubungkan perangkat fisik ke komputer developer.

Gunakan IP LAN komputer dan pastikan:

- Server Laravel berjalan.
- Binding server menggunakan alamat yang dapat diakses melalui jaringan.
- Kedua perangkat memiliki konektivitas jaringan.
- Firewall mengizinkan koneksi pada port backend.
- URL API menggunakan alamat komputer yang benar.

### HTTP Cleartext Ditolak

Android dapat membatasi koneksi HTTP berdasarkan kebijakan keamanan jaringan.

Konfigurasi Android pada proyek saat ini belum secara eksplisit mengaktifkan cleartext traffic.

Utamakan HTTPS untuk lingkungan produksi.

Jika HTTP diperlukan pada pengembangan lokal, gunakan konfigurasi keamanan jaringan yang dibatasi untuk lingkungan pengembangan. Jangan menerapkan konfigurasi cleartext global pada aplikasi produksi.

### NFC Tidak Tersedia

Pastikan perangkat:

- Memiliki perangkat keras NFC.
- Mendukung fitur NFC.
- Mengaktifkan NFC melalui pengaturan Android.

NFC bersifat opsional untuk instalasi aplikasi, tetapi diperlukan untuk alur RFID dan check-in berbasis NFC.

Keberadaan package `flutter_nfc_kit` tidak menjamin kompatibilitas terhadap seluruh jenis kartu.

### Printer Bluetooth Tidak Terhubung

Periksa beberapa hal berikut:

- Bluetooth perangkat aktif.
- Printer sudah dipasangkan.
- Izin Bluetooth telah diberikan.
- Printer kompatibel dengan protokol yang digunakan aplikasi.
- Printer berada dalam jangkauan koneksi.

### Android SDK Tidak Terdeteksi

Pastikan variabel berikut menunjuk ke direktori SDK yang sama:

```bash
echo "$ANDROID_HOME"
echo "$ANDROID_SDK_ROOT"
```

Periksa juga konfigurasi `PATH` dan pastikan direktori berikut tersedia:

```text
$ANDROID_HOME/cmdline-tools/latest/bin
$ANDROID_HOME/platform-tools
```

Kemudian jalankan:

```bash
flutter doctor -v
```

### Terdapat Beberapa Instalasi ADB

Periksa lokasi ADB:

```bash
type -a adb
adb version
```

Pastikan Android SDK yang digunakan berada lebih awal pada `PATH`.

Jangan menghapus instalasi sistem tanpa memahami dependensi yang menggunakannya.

### Lisensi Android Belum Diterima

Jalankan:

```bash
sdkmanager --licenses
flutter doctor --android-licenses
```

Setelah selesai, periksa kembali:

```bash
flutter doctor -v
```

### Konfigurasi Firebase Tidak Tersedia

Pastikan file berikut tersedia dan sesuai dengan proyek Firebase:

```text
firebase.json
lib/firebase_options.dart
android/app/google-services.json
```

Jika menggunakan proyek Firebase lain, buat ulang konfigurasi melalui prosedur resmi FlutterFire.

Pastikan Android application ID sesuai:

```text
com.powergym.mobile
```

### Dependency Composer atau PHP Gagal

Pastikan PHP memenuhi persyaratan `^8.3` dan Composer sudah tersedia.

Dari direktori backend, jalankan:

```bash
cd ~/projects/powergym-api

composer install
composer check-platform-reqs
```

Periksa ekstensi PHP yang diperlukan apabila proses instalasi masih mengalami error.

Jangan menghapus `composer.lock` sebagai langkah troubleshooting pertama.

### Koneksi Database Backend Gagal

Periksa hal berikut:

- Layanan MySQL/MariaDB sedang berjalan.
- Database pengembangan sudah dibuat.
- `DB_HOST` dan `DB_PORT` sesuai.
- Nama database pada `.env` benar.
- Username dan password database sesuai.

Jangan menjalankan perintah destruktif terhadap database yang belum diketahui.

### Login Pengembangan Gagal Setelah Seeding

Pastikan migration sudah dijalankan terhadap database pengembangan yang benar.

Kemudian jalankan `DatabaseSeeder` sesuai prosedur penyiapan backend.

Periksa urutan seeder, khususnya:

1. `RoleSeeder`.
2. `UserSeeder`.

Perhatikan juga bahwa variabel `SEED_OWNER_PASSWORD`, `SEED_ADMIN_PASSWORD`, dan `SEED_KASIR_PASSWORD` belum digunakan oleh implementasi `UserSeeder` saat ini.

## Keterbatasan yang Diketahui

Beberapa bagian PowerGym Mobile masih memiliki keterbatasan konfigurasi atau membutuhkan pengujian tambahan:

- HTTP LAN pada Android APK release belum diuji melalui runtime.
- Konfigurasi cleartext Android belum tersedia secara eksplisit.
- Konfigurasi HTTPS untuk deployment produksi belum disiapkan sebagai konfigurasi backend yang terverifikasi.
- Penandatanganan APK release masih menggunakan konfigurasi debug.
- Keystore produksi dan Google Play App Signing belum dikonfigurasi.
- Persyaratan minimum RAM dan penyimpanan belum ditentukan melalui pengujian benchmark.
- Kompatibilitas kartu dan chip RFID tertentu belum ditetapkan.
- Pengiriman FCM secara menyeluruh memerlukan pengujian tambahan.
- Perilaku API aktif, NFC pada perangkat, dan pencetakan Bluetooth bergantung pada konfigurasi lingkungan serta perangkat yang digunakan.
- Runner Linux, Windows, dan macOS belum tersedia.
- Tidak terdapat URL layanan AI atau integrasi AI dalam source code Mobile.

Repositori Mobile menggunakan remote GitHub berikut:

https://github.com/alhilalakbar/powergym_mobile.git

Ketersediaan repositori dan akses clone mengikuti pengaturan akses pada GitHub.

## Dokumentasi Resmi

Dokumentasi berikut dapat digunakan sebagai referensi pengembangan:

| Dokumentasi | Tautan |
|---|---|
| Instalasi Flutter | https://docs.flutter.dev/install |
| Deployment Android dengan Flutter | https://docs.flutter.dev/deployment/android |
| Pengujian Flutter | https://docs.flutter.dev/testing |
| Android SDK Manager | https://developer.android.com/tools/sdkmanager |
| Android Manifest | https://developer.android.com/guide/topics/manifest/manifest-intro |
| Android Network Security Configuration | https://developer.android.com/privacy-and-security/security-config |
| Firebase untuk Flutter | https://firebase.google.com/docs/flutter/setup |
| PowerGym API | https://github.com/alhilalakbar/powergym-api |
| Xiaomi Redmi 13C Specifications | https://www.mi.com/global/product/redmi-13c/specs/ |

## Kebijakan Proyek

PowerGym Mobile merupakan aplikasi internal untuk mendukung operasional pusat kebugaran.

Proyek ini tidak dipublikasikan ke pub.dev, sesuai konfigurasi:

```yaml
publish_to: none
```

Dalam pengembangan dan penggunaan aplikasi, perhatikan beberapa ketentuan berikut:

1. Gunakan PowerGym API sebagai satu-satunya jalur komunikasi antara aplikasi Mobile dan database.
2. Jangan mengakses database secara langsung dari aplikasi Flutter.
3. Terapkan autentikasi dan otorisasi pada backend.
4. Jangan menyimpan kredensial, token, atau informasi rahasia dalam source code maupun repositori Git.
5. Gunakan konfigurasi HTTPS untuk lingkungan produksi.
6. Gunakan konfigurasi penandatanganan produksi sebelum mendistribusikan aplikasi kepada pengguna akhir.
7. Pertahankan konsistensi dependency melalui `pubspec.lock`.

Pengembangan PowerGym Mobile dan PowerGym API dilakukan sebagai dua komponen yang saling terintegrasi, dengan tanggung jawab masing-masing pada sisi aplikasi dan backend.

---

# Dokumentasi Tambahan Backend dan Operasional PowerGym

Bagian ini melengkapi panduan backend yang sudah dijelaskan sebelumnya. Tujuannya adalah menjelaskan cara menjalankan Laravel melalui web server Apache sehingga developer tidak harus selalu menjalankan `php artisan serve`.

## 1. Memahami Cara Laravel Melayani Request

Laravel adalah framework PHP. Source code Laravel tidak boleh disajikan langsung dari root repository sebagai direktori web publik.

Struktur backend secara sederhana:

```text
powergym-api/
├── app/                 # Controller, model, service, middleware, job
├── bootstrap/           # Bootstrap aplikasi
├── config/              # Konfigurasi Laravel
├── database/            # Migration, factory, seeder
├── public/              # Satu-satunya direktori web yang boleh diekspos
│   └── index.php        # Front controller Laravel
├── resources/           # Resource aplikasi
├── routes/              # Definisi route
├── storage/             # Log, cache, dan file internal
├── vendor/              # Dependency Composer
├── .env                 # Konfigurasi lokal dan rahasia
├── artisan              # CLI Laravel
└── composer.json
```

Ketika browser atau aplikasi Flutter mengirim request ke API, web server menerima request tersebut. Apache kemudian meneruskan request ke `public/index.php`. Laravel memproses route, middleware, controller, service, model, dan database, lalu mengembalikan response.

**Mengapa DocumentRoot harus diarahkan ke `public/`?**

Karena `public/` memang dirancang sebagai pintu masuk aplikasi. Jika root repository diekspos, file internal seperti `.env`, `composer.json`, source code, dan konfigurasi berpotensi dapat diakses dari web. Hal tersebut merupakan risiko keamanan.

## 2. Menjalankan Laravel Tanpa `php artisan serve` di Linux

Panduan ini ditujukan untuk Ubuntu, Debian, dan Linux Mint berbasis APT. Contoh menggunakan Apache dan PHP 8.3. Sesuaikan nama paket jika repositori distribusi menyediakan versi PHP berbeda.

### 2.1 Instal Apache dan modul PHP

```bash
sudo apt update
sudo apt install -y apache2 libapache2-mod-php8.3
```

Pastikan PHP CLI dan modul Apache menggunakan versi yang kompatibel:

```bash
php -v
apache2 -v
```

Pasang extension PHP yang dibutuhkan backend:

```bash
sudo apt install -y \
  php8.3-cli \
  php8.3-mysql \
  php8.3-curl \
  php8.3-xml \
  php8.3-mbstring \
  php8.3-zip \
  php8.3-gd \
  php8.3-intl
```

Periksa extension:

```bash
php -m
```

Pastikan extension yang dibutuhkan Composer tersedia. Setelah dependency terpasang, pemeriksaan tambahan dapat dilakukan dari root backend:

```bash
composer check-platform-reqs
```

### 2.2 Aktifkan Apache dan mod_rewrite

```bash
sudo systemctl enable --now apache2
sudo systemctl status apache2
```

Aktifkan modul rewrite:

```bash
sudo a2enmod rewrite
sudo systemctl restart apache2
```

`mod_rewrite` diperlukan agar request seperti `/api/v1/health` dapat diarahkan ke front controller Laravel ketika request tersebut bukan file atau direktori fisik.

### 2.3 Siapkan lokasi project

Contoh lokasi project:

```text
/var/www/powergym-api
```

Jika repository saat ini berada di home directory, salin atau clone project ke lokasi tersebut. Contoh:

```bash
sudo git clone https://github.com/alhilalakbar/powergym-api.git /var/www/powergym-api
```

Jangan menjalankan `git clone` jika direktori target sudah berisi repository. Jika project sudah tersedia, gunakan lokasi yang ada dan sesuaikan seluruh contoh path berikutnya.

Masuk ke project:

```bash
cd /var/www/powergym-api
```

Instal dependency:

```bash
composer install
```

Buat file environment jika belum tersedia:

```bash
sudo cp .env.example .env
```

Edit konfigurasi:

```bash
sudo nano .env
```

Pastikan nilai penting berikut sesuai dengan komputer:

```dotenv
APP_NAME="PowerGym API"
APP_ENV=local
APP_DEBUG=true
APP_URL=http://powergym.test

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=power_gym
DB_USERNAME=powergym_app
DB_PASSWORD=GANTI_DENGAN_PASSWORD_DATABASE

```

`APP_DEBUG=true` hanya untuk lingkungan pengembangan lokal. Jangan gunakan konfigurasi ini pada server production.

Buat application key jika belum ada:

```bash
php artisan key:generate
```

### 2.4 Atur permission direktori Laravel

Apache pada Ubuntu/Debian umumnya berjalan sebagai user dan group `www-data`.

Laravel perlu menulis file ke `storage/` dan `bootstrap/cache/`. Berikan izin tulis pada direktori yang memang membutuhkannya:

```bash
sudo chown -R "$USER":www-data /var/www/powergym-api
sudo chown -R www-data:www-data \
  /var/www/powergym-api/storage \
  /var/www/powergym-api/bootstrap/cache

sudo chmod -R 775 \
  /var/www/powergym-api/storage \
  /var/www/powergym-api/bootstrap/cache
```

Jangan memberikan permission `777`. Permission tersebut terlalu longgar dan dapat membuka akses tulis kepada pengguna sistem yang tidak semestinya.

Pastikan folder dokumen privat PowerGym juga tersedia dan dapat ditulis oleh proses Apache. Contoh:

```bash
sudo mkdir -p /var/lib/powergym/documents
sudo chown -R www-data:www-data /var/lib/powergym/documents
sudo chmod -R 750 /var/lib/powergym/documents
```

Kemudian isi konfigurasi lokasi dokumen pada `.env` menggunakan path absolut:

```dotenv
POWERGYM_DOCUMENT_ROOT=/var/lib/powergym/documents
PURCHASE_DOCUMENT_ROOT=/var/lib/powergym/documents
MEMBERSHIP_PAYMENT_PROOF_ROOT=/var/lib/powergym/documents
SALES_PAYMENT_PROOF_ROOT=/var/lib/powergym/documents
VISIT_PAYMENT_PROOF_ROOT=/var/lib/powergym/documents
```

Pastikan direktori yang digunakan memang sesuai dengan kebijakan penyimpanan dokumen pada lingkungan masing-masing.

### 2.5 Buat konfigurasi Apache Virtual Host

Buat file konfigurasi:

```bash
sudo nano /etc/apache2/sites-available/powergym.conf
```

Isi:

```apache
<VirtualHost *:80>
    ServerName powergym.test

    DocumentRoot /var/www/powergym-api/public

    <Directory /var/www/powergym-api/public>
        AllowOverride All
        Require all granted
        Options FollowSymLinks
    </Directory>

    ErrorLog ${APACHE_LOG_DIR}/powergym-error.log
    CustomLog ${APACHE_LOG_DIR}/powergym-access.log combined
</VirtualHost>
```

Penjelasan:

- `VirtualHost *:80` membuat virtual host HTTP pada port 80.
- `ServerName powergym.test` menentukan nama host lokal yang digunakan.
- `DocumentRoot` menunjuk ke folder `public` Laravel, bukan root repository.
- `AllowOverride All` mengizinkan aturan `.htaccess` Laravel dibaca oleh Apache.
- `Require all granted` mengizinkan akses ke direktori publik tersebut.
- `ErrorLog` dan `CustomLog` menentukan lokasi log khusus virtual host.

Aktifkan konfigurasi:

```bash
sudo a2ensite powergym.conf
sudo a2dissite 000-default.conf
sudo apache2ctl configtest
sudo systemctl reload apache2
```

Hasil `apache2ctl configtest` yang benar adalah:

```text
Syntax OK
```

Jika muncul error, jangan reload sebelum memperbaiki konfigurasi.

### 2.6 Tambahkan domain lokal ke hosts

Agar nama `powergym.test` dikenali komputer sendiri, tambahkan mapping ke file hosts.

Linux:

```bash
sudo nano /etc/hosts
```

Tambahkan:

```text
127.0.0.1 powergym.test
```

Simpan file. Domain `.test` digunakan untuk pengembangan lokal dan tidak otomatis menjadi domain publik.

### 2.7 Uji API melalui Apache

Pastikan Apache berjalan:

```bash
sudo systemctl status apache2
```

Buka endpoint health check:

```bash
curl -i http://powergym.test/api/v1/health
```

Atau buka alamat berikut melalui browser:

```text
http://powergym.test/api/v1/health
```

Jika response health check berhasil, request sudah melewati Apache dan masuk ke Laravel tanpa `php artisan serve`.

**Mulai sekarang, selama Apache aktif, kamu tidak perlu menjalankan `php artisan serve` untuk akses lokal melalui virtual host ini.**

Perintah yang digunakan untuk mengelola Apache:

```bash
sudo systemctl start apache2
sudo systemctl stop apache2
sudo systemctl restart apache2
sudo systemctl reload apache2
sudo systemctl status apache2
```

- `start`: menyalakan Apache.
- `stop`: menghentikan Apache.
- `restart`: memulai ulang Apache.
- `reload`: memuat ulang konfigurasi tanpa menghentikan service sepenuhnya.
- `status`: melihat status service.

## 3. Menjalankan Laravel dengan XAMPP di Windows

Bagian ini menjelaskan pendekatan menggunakan Apache dari XAMPP. Nama folder XAMPP dapat berbeda jika kamu memasangnya di lokasi selain `C:\xampp`.

### 3.1 Persiapan

1. Instal XAMPP yang menyediakan Apache dan PHP dengan versi yang memenuhi persyaratan backend.
2. Instal Composer untuk Windows.
3. Instal Git for Windows.
4. Siapkan MariaDB/MySQL yang akan digunakan oleh backend.
5. Pastikan PHP CLI yang dipakai Composer sama atau kompatibel dengan PHP yang digunakan Apache XAMPP.

Periksa PHP CLI:

```powershell
php -v
where.exe php
composer --version
```

Jika `where.exe php` menampilkan beberapa lokasi PHP, pastikan versi yang pertama sesuai dengan kebutuhan project. PHP CLI dan PHP Apache dapat berbeda; periksa keduanya sebelum troubleshooting.

### 3.2 Tempatkan project di htdocs

Contoh:

```text
C:\xampp\htdocs\powergym-api
```

Clone repository:

```powershell
Set-Location C:\xampp\htdocs
git clone https://github.com/alhilalakbar/powergym-api.git powergym-api
Set-Location .\powergym-api
composer install
Copy-Item .env.example .env
```

Konfigurasikan `.env` dengan database lokal dan folder dokumen. Contoh path dokumen:

```dotenv
POWERGYM_DOCUMENT_ROOT=D:/PowerGym/Documents
PURCHASE_DOCUMENT_ROOT=D:/PowerGym/Documents
MEMBERSHIP_PAYMENT_PROOF_ROOT=D:/PowerGym/Documents
SALES_PAYMENT_PROOF_ROOT=D:/PowerGym/Documents
VISIT_PAYMENT_PROOF_ROOT=D:/PowerGym/Documents
```

Buat folder dokumen melalui PowerShell:

```powershell
New-Item -ItemType Directory -Force "D:\PowerGym\Documents"
```

Pastikan akun Windows yang menjalankan Apache memiliki izin Modify terhadap folder tersebut.

### 3.3 Aktifkan mod_rewrite di XAMPP

1. Buka XAMPP Control Panel.
2. Pada baris Apache, pilih **Config**.
3. Buka `httpd.conf`.
4. Pastikan baris berikut aktif (tidak diawali `#`):

```apache
LoadModule rewrite_module modules/mod_rewrite.so
```

5. Simpan konfigurasi.

### 3.4 Konfigurasikan Virtual Host XAMPP

Buka file:

```text
C:\xampp\apache\conf\extra\httpd-vhosts.conf
```

Tambahkan konfigurasi:

```apache
<VirtualHost *:80>
    ServerName powergym.test

    DocumentRoot "C:/xampp/htdocs/powergym-api/public"

    <Directory "C:/xampp/htdocs/powergym-api/public">
        AllowOverride All
        Require all granted
        Options FollowSymLinks
    </Directory>

    ErrorLog "logs/powergym-error.log"
    CustomLog "logs/powergym-access.log" combined
</VirtualHost>
```

Pastikan file utama Apache memuat konfigurasi virtual host. Pada `httpd.conf`, pastikan baris ini aktif:

```apache
Include conf/extra/httpd-vhosts.conf
```

### 3.5 Atur hosts Windows

Buka Notepad sebagai Administrator. Buka file:

```text
C:\Windows\System32\drivers\etc\hosts
```

Tambahkan:

```text
127.0.0.1 powergym.test
```

Simpan file.

### 3.6 Restart dan uji Apache

Pada XAMPP Control Panel:

1. Stop Apache jika sedang berjalan.
2. Start Apache kembali.
3. Pastikan tidak ada error pada log Apache.

Periksa konfigurasi virtual host dari Command Prompt:

```bat
C:\xampp\apache\bin\httpd.exe -t
C:\xampp\apache\bin\httpd.exe -S
```

Kemudian uji:

```powershell
Invoke-WebRequest http://powergym.test/api/v1/health
```

Jika berhasil, API dapat diakses melalui Apache. Tidak perlu menjalankan `php artisan serve` untuk akses melalui `powergym.test`.

> Catatan: konfigurasi PHP CLI tidak otomatis mengubah PHP yang dimuat Apache. Jika extension tersedia di CLI tetapi tidak tersedia di Apache, periksa `php.ini` yang digunakan XAMPP melalui halaman informasi PHP lokal sementara. Jangan biarkan halaman `phpinfo()` terbuka di server yang dapat diakses orang lain.

## 4. Alternatif Menggunakan Laragon

Laragon juga menyediakan Apache dan PHP untuk lingkungan Windows.

Secara umum:

1. Instal Laragon.
2. Pastikan versi PHP aktif minimal 8.3 dan extension backend tersedia.
3. Letakkan repository di direktori project Laragon, misalnya `C:\laragon\www\powergym-api`.
4. Jalankan `composer install`.
5. Salin `.env.example` menjadi `.env`.
6. Atur koneksi database dan direktori dokumen.
7. Buat database `power_gym`.
8. Jalankan migration dan seeder setelah memeriksa target database.
9. Konfigurasikan virtual host Laragon agar document root mengarah ke `powergym-api/public`.
10. Restart atau reload web server Laragon.
11. Uji `GET /api/v1/health`.

Jangan mengarahkan virtual host ke root `powergym-api`; selalu gunakan folder `public`.

Nama domain otomatis Laragon bergantung pada pengaturan versi dan konfigurasi Laragon. Periksa alamat virtual host yang benar pada komputer yang digunakan.

## 5. Kapan Menggunakan `php artisan serve`?

`php artisan serve` tetap berguna untuk pengembangan cepat, terutama ketika:

- Baru mempelajari Laravel.
- Ingin menjalankan backend tanpa mengatur Apache.
- Menguji route atau controller secara lokal.
- Ingin memakai port khusus tanpa virtual host.

Contoh:

```bash
php artisan serve --host=127.0.0.1 --port=8000
```

Untuk menerima koneksi dari perangkat lain dalam jaringan lokal:

```bash
php artisan serve --host=0.0.0.0 --port=8000
```

Perintah tersebut menjalankan server development PHP/Laravel. Server ini bukan pengganti web server production.

Jika Apache virtual host sudah dikonfigurasi dan aktif, akses backend melalui domain lokal yang sudah dibuat. Jangan menjalankan dua server pada port yang sama.

| Cara | URL contoh | Kegunaan |
|---|---|---|
| Laravel development server | `http://127.0.0.1:8000` | Pengembangan cepat |
| Apache Virtual Host | `http://powergym.test` | Pengembangan lokal tanpa menjalankan Artisan serve |
| Apache/Nginx production + HTTPS | `https://api.domain-anda` | Deployment production |

## 6. Konfigurasi URL API untuk Flutter

Alamat API yang dipakai Flutter harus mengikuti cara backend dijalankan dan lokasi perangkat.

### Flutter pada komputer yang sama dengan backend

Jika Flutter Desktop berjalan pada komputer yang sama:

- Laravel development server: `http://127.0.0.1:8000/api/v1`
- Apache Virtual Host: `http://powergym.test/api/v1`

### Android Emulator

Android Emulator menggunakan alamat khusus untuk mengakses loopback komputer host.

Jika backend memakai Laravel development server:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

Jika backend memakai Apache port 80:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2/api/v1
```

Nama domain `powergym.test` yang hanya ditambahkan ke hosts komputer tidak otomatis dikenal oleh Android Emulator. Gunakan alamat host yang dapat dijangkau emulator.

### Android Fisik

Untuk perangkat Android fisik, gunakan IP LAN komputer yang menjalankan Apache atau Laravel.

Contoh jika Apache memakai port 80:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://192.168.1.10/api/v1
```

Ganti `192.168.1.10` dengan IP LAN komputer backend.

Pastikan firewall mengizinkan koneksi dari jaringan lokal. Jangan membuka port development atau database ke internet publik.

### Flutter Desktop pada komputer berbeda

Gunakan IP LAN komputer backend:

```text
http://192.168.1.10/api/v1
```

Jika menggunakan nama domain lokal, pastikan domain tersebut dapat di-resolve oleh komputer klien dan diarahkan ke IP server yang benar.

## 7. Queue dan Firebase Cloud Messaging pada Backend

Backend PowerGym memiliki job untuk pengiriman notifikasi pembelian. Penggunaan queue berarti proses pengiriman dapat dijalankan oleh worker terpisah dari request HTTP.

Periksa konfigurasi queue pada `.env`:

```dotenv
QUEUE_CONNECTION=database
```

Jika menggunakan database queue, tabel queue harus tersedia melalui migration yang sesuai.

Jalankan worker pada terminal terpisah:

```bash
php artisan queue:work
```

Worker harus tetap aktif selama proses notifikasi berbasis queue ingin diproses. Menjalankan Apache saja tidak otomatis menjalankan queue worker.

Untuk development, worker dapat dijalankan di terminal terpisah. Untuk production, gunakan process manager seperti Supervisor atau systemd agar worker otomatis dijalankan ulang ketika proses berhenti.

Periksa log Laravel jika job gagal:

```bash
tail -f storage/logs/laravel.log
```

Konfigurasi Firebase Admin pada backend dan konfigurasi Firebase pada Flutter harus berasal dari proyek Firebase yang sesuai. Jangan menaruh service-account private key ke repository publik atau README.

## 8. Pemeriksaan Backend Setelah Instalasi

Jalankan pemeriksaan berikut dari root `powergym-api`:

```bash
php -v
composer --version
composer check-platform-reqs
php artisan about
php artisan route:list --path=api/v1
php artisan migrate:status
```

Jika menggunakan Apache, periksa service:

Linux:

```bash
sudo systemctl status apache2
sudo apache2ctl configtest
sudo apache2ctl -S
```

Windows XAMPP:

```bat
C:\xampp\apache\bin\httpd.exe -t
C:\xampp\apache\bin\httpd.exe -S
```

Periksa endpoint health:

```bash
curl -i http://powergym.test/api/v1/health
```

Jika endpoint tidak dapat diakses, periksa urutan berikut:

1. Apakah Apache aktif?
2. Apakah virtual host sudah aktif?
3. Apakah `ServerName` sesuai dengan file hosts?
4. Apakah `DocumentRoot` mengarah ke folder `public`?
5. Apakah `mod_rewrite` aktif?
6. Apakah `AllowOverride All` sudah diterapkan?
7. Apakah file `.env` berada di root backend?
8. Apakah database aktif dan kredensial benar?
9. Apakah folder `storage` dan `bootstrap/cache` dapat ditulis?
10. Apa pesan error di log Apache dan `storage/logs/laravel.log`?

## 9. Lokasi Log dan Cara Membaca Error

### Log Laravel

Lokasi default:

```text
storage/logs/laravel.log
```

Linux:

```bash
tail -n 100 storage/logs/laravel.log
tail -f storage/logs/laravel.log
```

### Log Apache Linux

```text
/var/log/apache2/error.log
/var/log/apache2/access.log
```

Lihat error terbaru:

```bash
sudo tail -n 100 /var/log/apache2/error.log
```

### Log Apache XAMPP

Lokasi umum:

```text
C:\xampp\apache\logs\error.log
C:\xampp\apache\logs\access.log
```

Periksa log ketika Apache gagal start atau ketika request mengembalikan HTTP 500.

## 10. Troubleshooting Apache dan Virtual Host

| Gejala | Kemungkinan penyebab | Pemeriksaan dan solusi |
|---|---|---|
| Apache gagal start | Port 80 dipakai aplikasi lain | Periksa service yang memakai port 80, lalu hentikan service yang konflik atau atur port Apache dengan benar. |
| `403 Forbidden` | Permission direktori atau aturan `<Directory>` salah | Pastikan Apache dapat membaca direktori `public`, `Require all granted` tersedia, dan permission direktori induk memungkinkan traversal. |
| `404 Not Found` pada route API | `mod_rewrite` tidak aktif atau `.htaccess` tidak dibaca | Aktifkan `rewrite`, gunakan `AllowOverride All`, lalu restart/reload Apache. |
| Halaman welcome Apache tampil | Virtual host belum aktif atau host tidak cocok | Periksa `apache2ctl -S` dan file hosts. |
| `500 Internal Server Error` | Error PHP/Laravel, extension hilang, atau permission | Periksa log Apache dan `storage/logs/laravel.log`. |
| `No application encryption key` | `APP_KEY` belum dibuat | Jalankan `php artisan key:generate` dari root backend. |
| Apache tidak mengenali extension PHP | Apache memakai `php.ini` berbeda dari CLI | Periksa konfigurasi PHP yang dimuat Apache, bukan hanya `php -m` dari terminal. |
| `SQLSTATE[HY000] [2002]` | Database tidak aktif atau host/port salah | Periksa service MariaDB dan nilai `DB_HOST` serta `DB_PORT`. |
| `Access denied for user` | Username/password atau grant database salah | Periksa `.env`, user MariaDB, host grant, dan hak akses database. |
| API dapat diakses di host tetapi tidak di HP | Firewall atau binding jaringan | Gunakan IP LAN, pastikan Apache menerima koneksi jaringan, dan periksa firewall. |
| Perubahan `.env` tidak berpengaruh | Config cache masih aktif | Jalankan `php artisan config:clear`, kemudian uji ulang. |
| Upload dokumen gagal | Folder tujuan tidak ada atau tidak dapat ditulis | Periksa lima variabel direktori dokumen dan permission user proses PHP. |

### Membersihkan Cache Konfigurasi Laravel

Untuk development lokal, jika konfigurasi `.env` berubah tetapi belum terbaca:

```bash
php artisan config:clear
php artisan cache:clear
```

Jalankan dari root backend. Jangan menghapus file secara manual dari direktori sistem tanpa memahami dampaknya.

## 11. Backup Sebelum Migration atau Perubahan Database

Sebelum menjalankan migration pada database yang berisi data penting, buat backup.

Contoh MariaDB:

```bash
mariadb-dump -u powergym_app -p power_gym > power_gym_backup.sql
```

Untuk memulihkan backup ke database yang memang dituju:

```bash
mariadb -u powergym_app -p power_gym < power_gym_backup.sql
```

Perintah pemulihan dapat menimpa atau mengubah isi database tujuan sesuai isi dump. Pastikan database tujuan benar dan backup dapat dibaca sebelum melakukan pemulihan.

**Jangan menjalankan `php artisan migrate:fresh` pada database berisi data yang ingin dipertahankan.** Perintah tersebut menghapus seluruh tabel lalu menjalankan ulang migration.

## 12. Menjalankan Aplikasi dalam Kegiatan Harian

Contoh alur kerja jika backend menggunakan Apache:

1. Nyalakan komputer.
2. Pastikan MariaDB aktif.
3. Pastikan Apache aktif.
4. Periksa endpoint `http://powergym.test/api/v1/health`.
5. Jalankan aplikasi Flutter Desktop atau Mobile.
6. Pastikan `API_BASE_URL` mengarah ke alamat backend yang benar.
7. Login menggunakan akun yang memang tersedia pada database pengembangan.
8. Gunakan fitur aplikasi sesuai role dan data yang tersedia.

Pada konfigurasi ini, tidak ada terminal khusus yang harus terus menjalankan `php artisan serve`. Apache dan MariaDB berjalan sebagai service sistem.

Jika aplikasi menggunakan job queue untuk notifikasi, queue worker tetap perlu dijalankan sebagai proses terpisah.

## 13. Catatan Keamanan untuk Pengembangan dan Production

- Jangan mengekspos root repository Laravel sebagai document root.
- Jangan membagikan `.env`, `APP_KEY`, password database, token Sanctum, atau kredensial Firebase.
- Gunakan `APP_DEBUG=false` pada production.
- Gunakan HTTPS pada koneksi production.
- Jangan membuka port MariaDB ke jaringan publik.
- Batasi akses ke folder dokumen privat.
- Hindari permission `777`.
- Jangan menggunakan development server `php artisan serve` sebagai web server production.
- Jangan menjalankan seeder development pada production tanpa audit.
- Buat dan uji backup sebelum perubahan skema database.
- Untuk production, gunakan Apache/Nginx yang dikelola dengan PHP-FPM atau konfigurasi server yang direkomendasikan Laravel, serta process manager untuk queue worker.

Referensi resmi:
- Laravel deployment: https://laravel.com/docs/13.x/deployment
- Laravel configuration: https://laravel.com/docs/13.x/configuration
- Apache Virtual Hosts: https://httpd.apache.org/docs/2.4/vhosts/
- Apache mod_rewrite: https://httpd.apache.org/docs/2.4/mod/mod_rewrite.html
- Apache .htaccess: https://httpd.apache.org/docs/2.4/howto/htaccess.html
- Composer: https://getcomposer.org/doc/
- MariaDB: https://mariadb.com/kb/en/documentation/

---

# Catatan Pemeliharaan README

Dokumentasi ini merupakan satu file gabungan. Bagian PowerGym Mobile yang sudah ada dipertahankan, kemudian dilengkapi dengan panduan backend dan web server.

Sebelum menjadikan instruksi ini sebagai prosedur instalasi resmi tim, cocokkan kembali:
- Versi PHP yang tersedia pada komputer setiap developer.
- Lokasi repository masing-masing.
- Nama database dan kredensial lokal.
- Path dokumen privat.
- Konfigurasi Apache/XAMPP/Laragon yang benar-benar digunakan.
- Alamat API yang dipakai Desktop dan Android.
- Konfigurasi Firebase yang sesuai dengan environment.

Nilai seperti `powergym.test`, `/var/www/powergym-api`, `D:\PowerGym\Documents`, dan `192.168.1.10` adalah contoh yang perlu disesuaikan. Nilai tersebut bukan alamat atau path universal.