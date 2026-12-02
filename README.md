# PowerGym Mobile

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
