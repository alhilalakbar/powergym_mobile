# PowerGym Mobile

PowerGym Mobile adalah aplikasi Flutter untuk mendukung operasional internal pusat kebugaran. Aplikasi ini berkomunikasi dengan PowerGym Laravel REST API dan tidak mengakses database secara langsung.

Aplikasi ini ditujukan bagi pengguna internal dengan peran Owner, Admin, dan Kasir. Aplikasi ini bukan aplikasi login mandiri bagi anggota gym. Target build yang tersedia saat ini pada repositori ini adalah Android.

- **PowerGym API:** <https://github.com/alhilalakbar/powergym-api>
- **PowerGym Mobile:** https://github.com/alhilalakbar/powergym_mobile

## Daftar Isi

- [Fitur](#fitur)
- [Teknologi yang digunakan](#teknologi-yang-digunakan)
- [Arsitektur](#arsitektur)
- [Struktur proyek](#struktur-proyek)
- [Penyiapan repositori](#penyiapan-repositori)
- [Lingkungan pengembangan](#lingkungan-pengembangan)
- [Penyiapan backend](#penyiapan-backend)
- [Penyiapan aplikasi Mobile](#penyiapan-aplikasi-mobile)
- [Konfigurasi API](#konfigurasi-api)
- [Firebase, NFC, RFID, dan Bluetooth](#firebase-nfc-rfid-dan-bluetooth)
- [Persyaratan perangkat Android](#persyaratan-perangkat-android)
- [Menghubungkan perangkat Android](#menghubungkan-perangkat-android)
- [Menjalankan aplikasi](#menjalankan-aplikasi)
- [Hasil build Android](#hasil-build-android)
- [Pengujian dan kualitas kode](#pengujian-dan-kualitas-kode)
- [Dukungan platform](#dukungan-platform)
- [Pemecahan masalah](#pemecahan-masalah)
- [Keterbatasan yang diketahui](#keterbatasan-yang-diketahui)
- [Dokumentasi resmi](#dokumentasi-resmi)
- [Kebijakan proyek](#kebijakan-proyek)
## Fitur

Modul-modul berikut tersedia dalam kode sumber Mobile. Keberadaan modul tidak otomatis berarti bahwa seluruh alur kerja telah diuji secara menyeluruh pada setiap lingkungan backend.

- **Autentikasi dan operasional:** login, pemulihan sesi, logout, perubahan profil/kata sandi, dashboard, manajemen member, membership, kunjungan, status member, dan check-in member.
- **RFID dan transaksi:** manajemen kartu RFID, pembayaran membership, penjualan, dan riwayat transaksi.
- **Master data:** paket, produk, kategori, pemasok, dan pengguna.
- **Pembelian dan persediaan:** permintaan pembelian, pembelian stok, penerimaan pembelian, stok awal, laporan, dan alur kerja recycle bin yang tersedia di aplikasi.
- **Fitur perangkat dan pendukung:** registrasi Firebase Cloud Messaging, pembacaan UID NFC, pencetakan termal melalui Bluetooth, pembuatan/pratinjau/berbagi struk PDF, dan pengaturan aplikasi.

## Teknologi yang digunakan

| Komponen | Penggunaan | Nilai atau paket yang diperiksa |
| --- | --- | --- |
| Flutter | Kerangka kerja aplikasi | Stable 3.47.8 |
| Dart | Bahasa dan runtime Flutter | 3.13.7 |
| Riverpod | Manajemen state dan pengelolaan dependensi | `flutter_riverpod` |
| Dio | Komunikasi HTTP | `dio` |
| GoRouter | Navigasi dan pengalihan rute | `go_router` |
| Penyimpanan aman | Penyimpanan token akses | `flutter_secure_storage` |
| NFC | Pembacaan tag NFC dan UID | `flutter_nfc_kit` 3.7.0 |
| Firebase | Inisialisasi dan notifikasi push | `firebase_core`, `firebase_messaging` |
| Printer | Pencetakan termal melalui Bluetooth | `flutter_esc_pos_bluetooth_universal` |
| Dokumen | Pembuatan, pratinjau, dan berbagi PDF | `pdf`, `pdfx`, `share_plus` |
| Backend | REST API dan logika bisnis | Laravel, Sanctum, MySQL/MariaDB |

`pubspec.yaml` mendeklarasikan dependensi dan `pubspec.lock` mencatat versi hasil resolusinya. Pertahankan lockfile tersebut agar versi dependensi tidak berubah tanpa keputusan manajemen dependensi yang jelas.

## Arsitektur

Proyek menggunakan struktur feature-first:

```text
Halaman / widget
     -> Riverpod provider atau notifier
     -> feature repositori
     -> ApiClient
     -> Dio
     -> Laravel REST API
```

- `core/` berisi infrastruktur lintas fitur, seperti penyimpanan autentikasi, networking, penanganan exception, routing, navigasi, tema, formatter, NFC, notifikasi, dan layanan printer.
- `features/` berisi modul bisnis. Setiap feature umumnya memiliki `data/models`, `data/repositories`, file payload/query opsional, serta `presentation/pages`, `presentation/widgets`, dan `presentation/viewmodels`.
- `shared/` berisi model yang dapat digunakan ulang dan layanan dokumen transaksi.
- `widgets/` berisi komponen UI Mobile yang dapat digunakan ulang serta komponen untuk status asinkron.

`ApiConfig` membaca Dart define saat kompilasi, yaitu `API_BASE_URL`. Repositori mengirim path relatif ke `ApiClient`, lalu `ApiClient` menggunakan Dio. Setelah login, token Bearer Laravel Sanctum disimpan menggunakan `flutter_secure_storage`; interceptor menambahkan token tersebut ke setiap request yang memerlukan autentikasi. Respons tanpa otorisasi akan menghapus sesi lokal.

Pembatasan rute Flutter dan penyembunyian menu hanya merupakan lapisan pengalaman pengguna (UX). Backend tetap menjadi batas keamanan utama dan harus menegakkan otorisasi untuk peran Owner, Admin, dan Kasir.

## Struktur proyek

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
├── assets/images/power_gym_logo.png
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

Entry point aplikasi adalah `lib/main.dart`. File tersebut menginisialisasi Firebase, membuat Riverpod scope, menginisialisasi notifikasi setelah autentikasi, dan menjalankan `MaterialApp.router`. Isi generated seperti `build/` dan `.dart_tool/` sengaja tidak dicantumkan.

## Penyiapan repositori

PowerGym Mobile dan PowerGym API adalah dua komponen terpisah. Keduanya dapat disimpan di direktori yang tidak saling berdekatan.

### Mendapatkan kode sumber PowerGym Mobile

Repositori Git PowerGym Mobile menggunakan URL berikut. Jalankan perintah ini untuk mendapatkan kode sumber:

Buka terminal (Linux) atau PowerShell (Windows). Buat folder kerja terlebih dahulu agar source code tersimpan rapi.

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

Setelah clone selesai, terminal harus berada di folder `powergym_mobile`, yaitu folder yang berisi `pubspec.yaml`.

Jika kode sumber Mobile didistribusikan sebagai bagian dari monorepo, gunakan path monorepo yang sesuai:

```bash
cd ~/power-gym/frontend/mobile/powergym_mobile
```

Pastikan direktori yang digunakan benar:

```bash
pwd
ls
test -f pubspec.yaml
```

Perintah terakhir harus berhasil dan file `pubspec.yaml` harus tersedia.

### Mendapatkan PowerGym API

Gunakan repositori backend resmi berikut secara terpisah dari direktori Mobile:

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

PowerGym Mobile memerlukan API untuk autentikasi, otorisasi, operasi CRUD, transaksi, laporan, dan data operasional. Backend bertanggung jawab atas akses database dan aturan bisnis yang bersifat kritis.

## Lingkungan pengembangan

### Perangkat yang diperlukan

Pasang perangkat pengembangan berikut sebelum menyiapkan aplikasi:

- Git.
- Flutter SDK dan Dart SDK yang disediakan oleh instalasi Flutter tersebut.
- JDK yang kompatibel dengan kombinasi Flutter/Gradle/Android pada proyek.
- Android SDK Command-line Tools, Android SDK Platform, Build-Tools, dan Platform-Tools.
- Android NDK apabila diperlukan oleh native plugin yang ter-resolve.
- PHP dan Composer untuk API.
- Database yang kompatibel dengan MySQL. Instruksi proyek mengidentifikasi MariaDB sebagai database operasional.

Android Studio tidak wajib. Android SDK dapat dikelola menggunakan Command-line Tools dan `sdkmanager`.

### Referensi lingkungan yang diperiksa

Nilai berikut diamati saat audit. Nilai tersebut tidak seluruhnya merupakan persyaratan minimum:

| Perangkat | Nilai yang diamati |
| --- | --- |
| Sistem operasi | Linux Mint 22.3 |
| Flutter | Stable 3.47.8 |
| Dart | 3.13.7 |
| Android SDK | `/home/hillal/Android/Sdk` |
| Platform / Build-Tools | `android-36` / `36.0.0` |
| NDK | `28.2.13676358` |
| Java | OpenJDK 21.0.13.1 |
| Gradle Wrapper | 9.3.1 |
| Android Gradle Plugin | 9.1.0 |
| Plugin Kotlin | 2.4.0 |

### Memasang Flutter dan memeriksa kesiapan komputer

Flutter SDK adalah perangkat pengembangan utama untuk proyek ini. Dart SDK sudah disertakan di dalam Flutter SDK, sehingga kamu tidak perlu memasang Dart secara terpisah jika Flutter sudah terpasang dengan benar.

1. Buka panduan instalasi resmi Flutter: <https://docs.flutter.dev/install>.
2. Pilih sistem operasi komputer yang digunakan (Linux, Windows, atau macOS), lalu ikuti langkah pengunduhan Flutter SDK.
3. Ekstrak Flutter SDK ke folder yang lokasinya mudah ditemukan dan tidak memerlukan hak akses administrator setiap kali digunakan.
4. Tambahkan folder `bin` milik Flutter ke `PATH`. Contoh Linux jika Flutter diekstrak ke `~/flutter`:

```bash
export PATH="$HOME/flutter/bin:$PATH"
```

Simpan konfigurasi tersebut pada file konfigurasi shell (misalnya `~/.bashrc` untuk Bash) agar tersedia pada terminal berikutnya. Pada Windows, tambahkan folder `bin` Flutter melalui pengaturan Environment Variables Windows.

5. Tutup dan buka kembali terminal, lalu periksa apakah Flutter dikenali.

Android Studio tidak wajib untuk mengedit atau menjalankan perintah Flutter, tetapi Android SDK tetap diperlukan untuk membuat aplikasi Android. Kamu dapat mengelola Android SDK melalui Android Studio atau Android SDK Command-line Tools.

Verifikasi instalasi:

```bash
git --version
flutter --version
dart --version
java -version
flutter doctor -v
```

Arti pemeriksaan:

- `git --version`: memastikan Git tersedia.
- `flutter --version`: menampilkan versi Flutter yang aktif.
- `dart --version`: memastikan Dart yang disertakan Flutter dapat dijalankan.
- `java -version`: menampilkan versi Java yang tersedia.
- `flutter doctor -v`: memeriksa Flutter, Android toolchain, perangkat, dan komponen pendukung. Baca setiap bagian yang bertanda error atau warning; jangan menganggap lingkungan siap hanya karena perintah Flutter dapat dijalankan.

Jika `flutter` atau `dart` menampilkan pesan seperti command not found / not recognized, biasanya folder `bin` Flutter belum masuk ke `PATH` atau terminal belum dibuka ulang.

### Instalasi Android SDK tanpa Android Studio

Android Studio tidak diperlukan untuk build Android. Gunakan Android SDK Command-line Tools.

1. Unduh Android SDK Command-line Tools dari [dokumentasi resmi Android](https://developer.android.com/tools).
2. Buat direktori SDK:

```bash
mkdir -p "$HOME/Android/Sdk/cmdline-tools"
```

3. Ekstrak archive yang diunduh.
4. Tempatkan isi archive ke direktori berikut sehingga `sdkmanager` berada pada lokasi yang ditunjukkan:

```text
$HOME/Android/Sdk/cmdline-tools/latest/bin/sdkmanager
```

5. Atur variabel lingkungan dan `PATH`. Sesuaikan `$HOME/flutter` jika Flutter berada di lokasi lain:

```bash
export ANDROID_HOME="$HOME/Android/Sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$HOME/flutter/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"
```

Simpan export tersebut pada konfigurasi shell yang sesuai jika ingin berlaku pada terminal berikutnya. `ANDROID_HOME` dan `ANDROID_SDK_ROOT` harus menunjuk ke SDK yang sama.

6. Instal komponen yang digunakan oleh lingkungan yang diperiksa:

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

8. Verifikasi toolchain:

```bash
flutter doctor -v
flutter devices
```

Jika terdapat lebih dari satu instalasi ADB, periksa sebelum mengubah atau menghapus apa pun:

```bash
type -a adb
adb version
flutter devices
```

Letakkan `$ANDROID_HOME/platform-tools` lebih awal pada `PATH` agar ADB dari SDK yang dipilih menjadi prioritas. Jangan menghapus system SDK secara sembarangan.

## Penyiapan backend

Bagian ini berdasarkan konfigurasi PowerGym API yang diperiksa. Perintah database hanya boleh dijalankan oleh pengembang terhadap database pengembangan yang benar. Tidak ada migration atau seeder yang dijalankan saat penyusunan README ini.

### Persyaratan PHP dan Composer

`composer.json` backend mendeklarasikan:

- PHP `^8.3`.
- Laravel Framework `^13.17`.
- Laravel Sanctum `^4.3`.
- PHPUnit `^12.5.12` sebagai dependensi pengembangan.
- Konfigurasi database MySQL melalui Laravel.

Dependensi yang tercatat dalam `composer.lock` memerlukan ekstensi PHP berikut:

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

Daftar tersebut berasal dari graf dependensi Composer. Nama paket OS dapat berbeda menurut distribusi dan versi PHP. Gunakan pemeriksaan berikut sebagai sumber kebenaran lingkungan lokal:

```bash
php -v
php -m
composer --version
composer check-platform-reqs
```

Jangan menganggap `curl` atau `bcmath` sebagai persyaratan wajib dependensi Composer. Keduanya tidak terverifikasi sebagai persyaratan dalam graf dependensi yang diperiksa.

### Instalasi dan konfigurasi API

Gunakan jalur direktori backend yang eksplisit:

```bash
cd ~/projects/powergym-api
composer install
cp .env.example .env
php artisan key:generate
```

Buat database pengembangan kosong menggunakan alat administrasi database, kemudian sesuaikan `.env`:

```dotenv
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=power_gym
DB_USERNAME=your_local_database_user
DB_PASSWORD=your_local_database_password
```

`.env.example` juga berisi konfigurasi Sanctum stateful domain, sesi, queue, cache, dan path dokumen. Tinjau nilai tersebut untuk lingkungan lokal. Jangan menuliskan kredensial, token, atau kunci privat ke README atau Git.

### Migrasi database

Pastikan database aktif yang akan digunakan sudah benar sebelum menjalankan perintah skema. Untuk database pengembangan kosong, jalankan migration sesuai prosedur backend:

```bash
cd ~/projects/powergym-api
php artisan migrate
```

Perintah tersebut hanya boleh dijalankan terhadap database pengembangan yang memang dituju. Jangan menjalankan `migrate:fresh`, `migrate:refresh`, `db:wipe`, atau perintah destruktif lain terhadap database yang tidak dikenal atau database operasional. README ini tidak menjalankan dan tidak memberikan authorization untuk perintah destruktif tersebut.

### Role dan seeder aplikasi

`DatabaseSeeder` memanggil seeder dalam urutan berikut:

1. `RoleSeeder` — membuat peran `Owner`, `Admin`, dan `Kasir` dengan ID masing-masing 1, 2, dan 3.
2. `UserSeeder` — membuat akun pengembangan dan bergantung pada peran yang sudah tersedia.
3. `CategorySeeder`.
4. `SupplierSeeder`.
5. `ProductSeeder`.
6. `MemberSeeder`.
7. `MembershipPackageSeeder`.

`MembershipFixtureSeeder` dan `PurchasingFixtureSeeder` tersedia di kode sumber backend, tetapi tidak dipanggil oleh `DatabaseSeeder`. Jangan menganggap fixture membership atau purchasing otomatis dibuat oleh proses seeding standar aplikasi.

Setelah migration berhasil dan database dipastikan merupakan database pengembangan yang benar, jalankan seeder standar aplikasi:

```bash
cd ~/projects/powergym-api
php artisan db:seed --class='Database\Seeders\DatabaseSeeder'
```

### Akun pengembangan awal

`UserSeeder` membuat akun pengembangan untuk peran Owner, Admin, dan Kasir, termasuk username `owner`, `admin1`, dan `kasir1`, serta beberapa akun pengembangan tambahan yang didefinisikan di kode sumber backend.

Kredensial yang dibuat oleh `UserSeeder` hanya untuk pengembangan lokal. Jangan menyalin atau menggunakan kredensial pengembangan tersebut pada produksi, lingkungan bersama, atau deployment publik. Untuk alasan keamanan, README ini tidak mempublikasikan kata sandi yang ditulis langsung di dalam seeder. Developer harus memeriksa kode sumber backend atau prosedur kredensial internal yang disetujui untuk mendapatkan akses lokal.

Penting: `.env.example` memiliki variabel `SEED_OWNER_PASSWORD`, `SEED_ADMIN_PASSWORD`, dan `SEED_KASIR_PASSWORD`, tetapi `UserSeeder` saat ini tidak membaca variabel tersebut. Mengubah variabel tersebut tidak mengubah kata sandi yang ditanamkan oleh implementasi `UserSeeder` saat ini. Jangan mendokumentasikan variabel tersebut seolah-olah dapat mengonfigurasi kata sandi tanpa perubahan kode sumber backend.

Setelah seeder selesai dijalankan, gunakan salah satu akun pengembangan yang dibuat untuk menguji login. Jika login gagal, periksa database yang digunakan, hasil seeding, username, kata sandi internal untuk pengembangan, dan rute API sebelum mengubah kode sumber.

### Menjalankan Laravel API

Untuk pengembangan lokal, jalankan server Laravel dengan binding yang dapat menerima koneksi dari emulator atau perangkat fisik melalui jaringan:

```bash
cd ~/projects/powergym-api
php artisan serve --host=0.0.0.0 --port=8000
```

`0.0.0.0` digunakan agar server Laravel dapat menerima koneksi melalui antarmuka jaringan komputer host. Perintah ini hanya untuk pengembangan lokal, bukan deployment produksi. Lingkungan produksi memerlukan server web atau reverse proxy, HTTPS, dan konfigurasi deployment yang sesuai.

Alamat dasar API yang digunakan oleh aplikasi Mobile secara bawaan adalah:

```text
http://localhost:8000/api/v1
```

Jika host atau port backend berbeda, gunakan nilai aktual tersebut pada `API_BASE_URL`.

### Memeriksa rute dan konektivitas API

Lihat rute API yang tersedia dari direktori backend:

```bash
cd ~/projects/powergym-api
php artisan route:list --path=api/v1
```

Backend mendefinisikan endpoint publik berikut yang relevan untuk pemeriksaan awal:

```text
GET /api/v1/health
POST /api/v1/auth/login
```

`GET /api/v1/health` adalah endpoint health yang tersedia dalam kode sumber backend dan tidak memerlukan autentikasi. Endpoint ini dapat digunakan untuk memeriksa keterjangkauan API, tetapi aksesibilitas endpoint tidak sama dengan respons saat dijalankan yang berhasil diverifikasi.

Untuk menguji dari komputer host Linux, jalankan perintah berikut pada terminal host setelah server Laravel aktif:

```bash
curl http://127.0.0.1:8000/api/v1/health
```

Untuk Android Emulator, `10.0.2.2` adalah pemetaan host khusus milik Android Emulator menuju komputer host. URL ini digunakan oleh aplikasi Flutter yang berjalan di dalam emulator; jangan menjalankan perintah `curl http://10.0.2.2:8000/api/v1/health` dari terminal Linux host sebagai pengganti pengujian emulator.

Jalankan aplikasi Mobile pada emulator dengan konfigurasi berikut:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

Untuk perangkat Android fisik, gunakan alamat IP LAN komputer host:

```text
http://YOUR_COMPUTER_LAN_IP:8000/api/v1/health
```

Aplikasi Flutter pada perangkat fisik harus dijalankan dengan:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://YOUR_COMPUTER_LAN_IP:8000/api/v1
```

Ganti placeholder dengan alamat IP komputer yang dapat dijangkau perangkat. Komputer dan perangkat harus memiliki konektivitas jaringan, server Laravel harus berjalan dengan binding yang sesuai, dan firewall harus mengizinkan port backend.

README ini memverifikasi keberadaan rute dari kode sumber backend, tetapi tidak mengklaim respons saat dijalankan berhasil kecuali developer benar-benar menjalankan server dan pengujian pada lingkungan target.

## Penyiapan aplikasi Mobile

Mulai dari terminal yang berada di folder repository Mobile. Jika mengikuti contoh clone di atas pada Linux, jalankan:

```bash
cd ~/projects/powergym_mobile
```

Jika menggunakan monorepo lokal, masuk ke folder Mobile di dalam monorepo:

```bash
cd ~/power-gym/frontend/mobile/powergym_mobile
```

Di Windows PowerShell, jika repository di-clone ke folder `projects`:

```powershell
Set-Location "$HOME\projects\powergym_mobile"
```

Pastikan kamu berada di direktori yang benar:

```bash
pwd
ls
test -f pubspec.yaml
```

Pada Windows PowerShell, gunakan `Get-Location`, `Get-ChildItem`, dan `Test-Path pubspec.yaml` sebagai padanannya. Jika pemeriksaan `pubspec.yaml` menghasilkan `true` (PowerShell) atau perintah `test -f` berhasil (Linux), kamu sudah berada di direktori proyek Flutter yang benar.

### Memasang dependency untuk pertama kali

Jalankan:

```bash
flutter pub get
```

Perintah ini membaca daftar package yang sudah ditulis di `pubspec.yaml`, menghitung versi yang saling kompatibel, lalu mengunduh package yang diperlukan. Perintah ini **tidak menambahkan package baru** ke daftar dependency proyek.

Jalankan `flutter pub get` ketika:

- Baru selesai melakukan `git clone`.
- Baru membuka proyek di komputer lain.
- `pubspec.yaml` atau `pubspec.lock` berubah setelah mengambil pembaruan dari Git.
- Flutter meminta dependency diselesaikan kembali.

Tunggu sampai proses selesai. Jika berhasil, terminal akan menampilkan ringkasan dependency yang berhasil diselesaikan. Jangan lanjut ke `flutter run` jika proses ini berakhir dengan error.

### Memahami perintah pengelolaan package Flutter

Flutter menggunakan alat bernama Pub untuk mengelola package Dart dan Flutter. Ada beberapa perintah yang namanya mirip, tetapi kegunaannya berbeda.

| Perintah | Kegunaan | Kapan digunakan |
| --- | --- | --- |
| `flutter pub get` | Mengambil package yang sudah tercantum di `pubspec.yaml` dan menyelesaikan versinya | Setelah clone atau setelah konfigurasi dependency berubah |
| `flutter pub add nama_package` | Menambahkan package baru ke `pubspec.yaml`, lalu menyelesaikan dependency | Ketika memang ingin memakai package baru |
| `flutter pub upgrade` | Memperbarui dependency ke versi lebih baru yang masih diizinkan oleh batas versi di `pubspec.yaml` | Ketika pengembang sengaja ingin memperbarui dependency |
| `flutter pub outdated` | Menampilkan dependency yang memiliki versi lebih baru dan membandingkan batas versi | Sebelum merencanakan pembaruan dependency |

**Contoh `flutter pub add`:** jika suatu saat fitur baru memang membutuhkan package `http`, jalankan perintah berikut dari folder proyek:

```bash
flutter pub add http
```

Perintah tersebut akan menambahkan `http` ke `pubspec.yaml` dan memperbarui `pubspec.lock`. Contoh ini hanya untuk menjelaskan cara kerja perintah; PowerGym Mobile tidak perlu menambahkan `http` hanya karena contoh ini, karena proyek sudah memiliki dependency komunikasi HTTP sendiri.

**Jangan gunakan `flutter pub add` untuk memasang semua package satu per satu setelah clone.** Package yang dibutuhkan proyek sudah dicatat di `pubspec.yaml`; cukup jalankan `flutter pub get`.

### Perintah pemeliharaan proyek

```bash
flutter pub outdated
flutter analyze
flutter test
```

- `flutter pub outdated` hanya memeriksa status versi package; perintah ini tidak dengan sendirinya memperbarui package.
- `flutter analyze` memeriksa masalah statis pada kode Dart.
- `flutter test` menjalankan automated test yang tersedia.

`flutter clean` menghapus hasil build dan cache tertentu agar build berikutnya dibuat ulang. Gunakan hanya ketika ada masalah build/cache yang memang perlu dibersihkan, bukan sebagai langkah wajib setiap kali membuka proyek:

```bash
flutter clean
flutter pub get
```

Perintah di atas tidak menghapus source code, tetapi build berikutnya dapat memerlukan waktu lebih lama karena artefak perlu dibuat ulang. Jangan menghapus `pubspec.lock` sebagai langkah troubleshooting rutin.

Pertahankan `pubspec.lock` di Git agar seluruh pengembang menggunakan versi dependency hasil resolusi yang konsisten.

### Konfigurasi Firebase

Repositori berisi:

- `firebase.json`.
- `lib/firebase_options.dart`.
- `android/app/google-services.json`.
- Konfigurasi Google Services Gradle plugin.

File tersebut mengarah ke proyek Firebase PowerGym yang telah dikonfigurasi. Jika menggunakan proyek Firebase lain, buat ulang konfigurasi Flutter dan Android menggunakan prosedur resmi FlutterFire, lalu daftarkan ID aplikasi Android `com.powergym.mobile` yang benar. Jangan menyalin kunci privat, token, atau informasi rahasia ke dalam README. Pengiriman FCM belum diverifikasi secara menyeluruh.

## Konfigurasi API

Dart define yang dibaca aplikasi adalah:

```text
API_BASE_URL
```

`API_URL` tidak dibaca oleh aplikasi. Nilai bawaan yang ditetapkan dalam kode sumber adalah:

```text
http://localhost:8000/api/v1
```

Semua URL API harus menyertakan akhiran `/api/v1`.

### Android Emulator

```bash
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

`10.0.2.2` secara umum memetakan Android Emulator ke loopback komputer host. URL ini adalah konfigurasi aplikasi yang berjalan di emulator, bukan URL yang diuji menggunakan terminal Linux host.

### Perangkat Android fisik

```bash
flutter run \
  --dart-define=API_BASE_URL=http://YOUR_COMPUTER_LAN_IP:8000/api/v1
```

`localhost` pada perangkat fisik menunjuk ke perangkat itu sendiri, bukan komputer developer. Ganti placeholder dengan alamat IP LAN komputer host yang menjalankan API.

### Keterbatasan HTTP cleartext

Kode sumber Android saat ini tidak secara eksplisit mengatur `android:usesCleartextTraffic="true"` atau `networkSecurityConfig`. Akses HTTP LAN pada APK rilis belum diverifikasi melalui pengujian saat dijalankan. Jangan menganggap perintah berikut sudah cukup untuk perangkat rilis:

```bash
flutter build apk --release \
  --dart-define=API_BASE_URL=http://YOUR_COMPUTER_LAN_IP:8000/api/v1
```

Gunakan HTTPS untuk produksi. Jika lingkungan pengembangan memerlukan HTTP, kebijakan cleartext Android mungkin memerlukan konfigurasi manifest atau keamanan jaringan yang dibatasi khusus untuk pengembangan. Perubahan implementasi tersebut tidak dilakukan dalam tugas dokumentasi ini. Jangan mengaktifkan cleartext secara global untuk produksi.

## Firebase, NFC, RFID, dan Bluetooth

### NFC dan RFID

`flutter_nfc_kit` 3.7.0 digunakan oleh `lib/core/nfc/nfc_reader.dart` untuk memeriksa ketersediaan NFC, melakukan polling tag, membaca `tag.id`, menormalisasi UID menggunakan `normalizeRfidUid`, dan mengirim UID ke alur kerja RFID/check-in.

Kode sumber tidak membaca payload NDEF dan tidak mendefinisikan filter teknologi yang membuktikan dukungan terhadap chip atau standar kartu tertentu. Jangan menyatakan semua kartu RFID kompatibel. RFID adalah keluarga sistem identifikasi radio yang lebih luas; pembaca NFC pada aplikasi ini memanfaatkan perangkat keras NFC jarak dekat untuk alur kerja RFID yang relevan.

Manifest berisi:

```xml
<uses-permission android:name="android.permission.NFC" />
<uses-feature android:name="android.hardware.nfc" android:required="false" />
```

NFC tidak wajib untuk menginstal aplikasi. NFC diperlukan untuk alur kerja seperti registrasi kartu dan check-in member menggunakan RFID. Perangkat harus memiliki perangkat keras NFC dan NFC harus diaktifkan. Kompatibilitas kartu/chip yang spesifik memerlukan pengujian perangkat keras.

### Printer termal Bluetooth

Bluetooth bersifat opsional untuk aplikasi secara keseluruhan dan hanya diperlukan ketika operator menggunakan alur kerja printer termal. Manifest mendeklarasikan:

```xml
<uses-permission android:name="android.permission.BLUETOOTH_SCAN" android:usesPermissionFlags="neverForLocation" />
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT" />
```

Proses pairing, izin aplikasi, ketersediaan printer, dan kompatibilitas protokol printer harus diuji dengan printer yang akan digunakan.

### Firebase Cloud Messaging

Setelah autentikasi, aplikasi menginisialisasi Firebase Messaging, meminta izin notifikasi, mendaftarkan token perangkat ke API, dan menangani navigasi ketika notifikasi dibuka. Pengiriman notifikasi push secara menyeluruh memerlukan proyek Firebase yang aktif, konfigurasi backend, dan pengujian pada perangkat target. README ini tidak menyatakan bahwa pengujian tersebut telah berhasil.

## Persyaratan perangkat Android

### Persyaratan minimum

| Komponen | Minimum |
| --- | --- |
| Sistem operasi Android | API 24 atau lebih baru (Android 7.0+) |
| CPU | Android ABI yang didukung; ARM64 merupakan target praktis untuk smartphone modern |
| Jaringan | Koneksi ke PowerGym API untuk fitur operasional |
| NFC | Tidak diperlukan kecuali menggunakan alur kerja RFID |
| Bluetooth | Tidak diperlukan kecuali menggunakan printer termal Bluetooth |

### Rekomendasi perangkat

| Komponen | Rekomendasi |
| --- | --- |
| Sistem operasi Android | Versi Android modern yang didukung produsen perangkat |
| CPU | Perangkat ARM64 |
| Jaringan | Wi-Fi atau data seluler yang stabil |
| RAM | Memadai untuk aplikasi operasional Flutter modern; angka minimum belum diuji |
| Penyimpanan | Ruang untuk instalasi, cache, dokumen yang dibuat, dan pembaruan; angka minimum belum diuji |

Konfigurasi Android efektif menggunakan `minSdkVersion` 24 dan target SDK 36. Jangan mengarang angka minimum RAM atau penyimpanan.

### Persyaratan NFC

Untuk operator RFID/check-in, perangkat harus memiliki perangkat keras NFC, NFC harus aktif, dan kartu harus kompatibel dengan pembaca NFC pada ponsel serta format UID backend. NFC tidak wajib bagi pengguna yang tidak menggunakan alur kerja tersebut.

### Redmi 13C

Spesifikasi resmi Xiaomi menyatakan bahwa ketersediaan NFC dapat berbeda menurut pasar. Jangan menganggap semua Redmi 13C memiliki NFC. Cari **NFC** pada Pengaturan Android, pastikan menu tersebut tersedia, aktifkan NFC, lalu uji alur kerja RFID.

Spesifikasi resmi: <https://www.mi.com/global/product/redmi-13c/specs/>

## Menghubungkan perangkat Android

Untuk perangkat fisik:

1. Aktifkan Developer Options.
2. Aktifkan USB debugging.
3. Hubungkan perangkat melalui USB.
4. Terima permintaan otorisasi pada perangkat.

Verifikasi perangkat:

```bash
adb devices
flutter devices
```

Gunakan `10.0.2.2` untuk pemetaan host pada Android Emulator standar, dan gunakan alamat IP LAN komputer yang dapat dijangkau untuk perangkat fisik.

## Menjalankan aplikasi

Jalankan backend terlebih dahulu. Pastikan API dapat diakses menggunakan alamat yang akan dipakai aplikasi.

### Memeriksa dan memilih perangkat

Jalankan dari direktori Mobile:

```bash
flutter devices
adb devices
```

`flutter devices` menampilkan target yang dikenali Flutter. `adb devices` menampilkan perangkat Android yang dikenali Android Debug Bridge. Jika menggunakan emulator, jalankan emulator terlebih dahulu. Jika menggunakan ponsel, aktifkan USB debugging dan setujui dialog otorisasi pada ponsel.

Untuk melihat opsi target yang dapat dipakai, jalankan `flutter devices`. Jika hanya ada satu perangkat yang terhubung, Flutter biasanya dapat memilihnya secara otomatis. Jika ada beberapa perangkat, gunakan `-d <device_id>` sesuai ID yang ditampilkan oleh `flutter devices`.

### Menjalankan pada Android Emulator


```bash
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

### Menjalankan pada perangkat Android fisik

```bash
flutter run \
  --dart-define=API_BASE_URL=http://YOUR_COMPUTER_LAN_IP:8000/api/v1
```

Ganti `YOUR_COMPUTER_LAN_IP` dengan alamat IP LAN komputer yang menjalankan backend. Jangan mengetik placeholder tersebut apa adanya. Login dan fitur operasional tidak dapat digunakan sampai backend dapat dijangkau.

### Menghentikan aplikasi

Ketika `flutter run` sedang berjalan di terminal, tekan `q` untuk menghentikan sesi Flutter (atau gunakan `Ctrl+C`). Untuk menjalankan ulang setelah mengubah source code, gunakan hot reload dengan menekan `r` selama sesi `flutter run` masih aktif.

## Hasil build Android

### APK rilis untuk pengujian internal

```bash
flutter build apk --release \
  --dart-define=API_BASE_URL=http://YOUR_COMPUTER_LAN_IP:8000/api/v1
```

Output Flutter yang diharapkan:

```text
build/app/outputs/flutter-apk/app-release.apk
```

URL tersebut merupakan contoh untuk jaringan LAN pengembangan. Konektivitas HTTP melalui LAN pada APK rilis belum diverifikasi melalui pengujian langsung. Konfigurasi Gradle saat ini menandatangani release menggunakan konfigurasi penandatanganan debug, sehingga artefak ini hanya untuk pengujian internal dan belum siap untuk produksi.

Pasang APK pada perangkat yang terhubung:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

### Android App Bundle

```bash
flutter build appbundle --release \
  --dart-define=API_BASE_URL=https://api.example.com/api/v1
```

Output Flutter yang diharapkan:

```text
build/app/outputs/bundle/release/app-release.aab
```

`api.example.com` adalah placeholder, bukan host produksi yang telah diverifikasi. AAB belum siap untuk distribusi produksi selama penandatanganan debug masih digunakan.

### Status penandatanganan rilis

Konfigurasi saat ini berisi:

```kotlin
signingConfig = signingConfigs.getByName("debug")
```

Repositori belum memiliki `key.properties` untuk produksi, keystore produksi, atau konfigurasi penandatanganan rilis yang terpisah. Distribusi produksi di masa mendatang memerlukan keystore produksi, alias kunci, kata sandi keystore/kunci, konfigurasi penandatanganan rilis Gradle, pengelolaan informasi rahasia secara aman, prosedur pencadangan, dan Google Play App Signing jika menggunakan Google Play.

Jangan membuat keystore atau menambahkan kredensial penandatanganan dalam tugas dokumentasi ini. Jangan pernah melakukan commit keystore, kata sandi, token, atau informasi rahasia penandatanganan ke Git.

## Pengujian dan kualitas kode

Jalankan dari direktori Mobile (contoh jika repository berada di `~/projects/powergym_mobile`):

```bash
cd ~/projects/powergym_mobile
flutter pub get
flutter analyze
flutter test
```

Pengujian yang tersedia di repositori:

| Test | Cakupan |
| --- | --- |
| `test/auto_sizing_title_test.dart` | Penyesuaian ukuran widget pada layout sempit |
| `test/dashboard_model_test.dart` | Penguraian model dashboard dan ketersediaan biaya pembelian |
| `test/report_value_formatter_test.dart` | Pemformatan nilai laporan dan tanggal |

Proyek belum menyediakan pengujian menyeluruh untuk komunikasi dengan API aktif, autentikasi terhadap backend yang telah di-deploy, seluruh alur CRUD pada perangkat, pemindaian perangkat keras NFC, RFID check-in, pengiriman FCM, pencetakan Bluetooth, atau penandatanganan produksi. Jangan melaporkan suatu pemeriksaan sebagai berhasil jika pemeriksaan tersebut belum dijalankan. Build yang berhasil tidak membuktikan API dapat dijangkau atau penandatanganan produksi valid.

## Dukungan platform

| Platform | Status repositori |
| --- | --- |
| Android | Target build tersedia |
| Linux | direktori runner belum tersedia |
| Windows | direktori runner belum tersedia |
| macOS | direktori runner belum tersedia |
| iOS | Belum disiapkan atau diverifikasi sebagai target build. |

Dukungan platform pada Flutter SDK tidak otomatis membuat runner pada repositori ini. Tidak ada desktop runner yang ditambahkan dalam tugas dokumentasi ini.

## Pemecahan masalah

### `API_BASE_URL` tidak digunakan

Gunakan `API_BASE_URL`, bukan `API_URL`, dan berikan define tersebut pada perintah `flutter run` atau `flutter build` yang menjalankan atau membangun aplikasi.

### API mengembalikan 404

Pastikan URL menyertakan awalan versi berikut:

```text
http://10.0.2.2:8000/api/v1
```

### Endpoint health pada host tidak dapat diakses

Pastikan server Laravel aktif, lalu dari terminal Linux host gunakan:

```bash
curl http://127.0.0.1:8000/api/v1/health
```

Untuk emulator, jangan menguji `10.0.2.2` dari terminal host. Gunakan URL tersebut sebagai `API_BASE_URL` aplikasi yang berjalan di emulator. Untuk perangkat fisik, gunakan alamat IP LAN komputer.

### Perangkat fisik tidak dapat menjangkau API

Jangan gunakan `localhost`. Gunakan alamat IP LAN komputer yang dapat dijangkau, pastikan server Laravel dijalankan dengan binding yang sesuai, pastikan kedua perangkat memiliki konektivitas, dan izinkan port API pada firewall.

### HTTP cleartext ditolak

Kode sumber tidak memiliki konfigurasi cleartext/keamanan jaringan secara eksplisit, dan perilaku APK rilis belum diverifikasi melalui pengujian langsung. Utamakan HTTPS. Konfigurasi Android khusus pengembangan mungkin diperlukan; jangan menyalin konfigurasi cleartext yang belum terdokumentasi ke produksi.

### NFC tidak tersedia

Pastikan perangkat memiliki perangkat keras NFC dan NFC diaktifkan. NFC opsional untuk instalasi, tetapi wajib untuk RFID/check-in. Keberadaan plugin saja tidak membuktikan kompatibilitas kartu.

### Printer Bluetooth tidak terhubung

Pastikan Bluetooth aktif, printer sudah dipasangkan, izin saat dijalankan diberikan, dan printer kompatibel. Bluetooth opsional untuk alur kerja selain pencetakan.

### Android SDK tidak terdeteksi

Pastikan `ANDROID_HOME` dan `ANDROID_SDK_ROOT` menunjuk ke SDK yang sama. Masukkan `platform-tools` dan Android SDK Command-line Tools ke dalam `PATH`, lalu jalankan:

```bash
flutter doctor -v
```

### Terdapat beberapa instalasi ADB

```bash
type -a adb
adb version
```

Letakkan `$ANDROID_HOME/platform-tools` lebih awal pada `PATH`. Jangan menghapus instalasi sistem tanpa memahami dependensinya.

### Lisensi Android belum diterima

```bash
sdkmanager --licenses
flutter doctor --android-licenses
```

Kemudian jalankan kembali `flutter doctor -v`.

### Konfigurasi Firebase tidak tersedia

Pastikan `firebase.json`, `lib/firebase_options.dart`, dan file Google Services Android berasal dari proyek Firebase serta Android application ID yang sesuai. Generate ulang konfigurasi menggunakan prosedur resmi FlutterFire jika menggunakan project lain.

### Dependensi Composer/PHP gagal

Pastikan PHP memenuhi `^8.3`, Composer tersedia, lalu dari backend jalankan:

```bash
cd ~/projects/powergym-api
composer install
composer check-platform-reqs
```

Jangan menghapus lockfile sebagai langkah pemecahan masalah pertama.

### Koneksi database backend gagal

Pastikan layanan MySQL/MariaDB berjalan, database yang dituju sudah dibuat, dan nilai `.env` sesuai dengan layanan tersebut. Jangan menjalankan perintah destruktif terhadap database yang belum dikenali.

### Login pengembangan gagal setelah seeding

Pastikan migration sudah dijalankan terhadap database pengembangan yang benar, kemudian jalankan `DatabaseSeeder` sesuai petunjuk backend. Periksa bahwa `RoleSeeder` berjalan sebelum `UserSeeder`. Ingat bahwa variabel `SEED_OWNER_PASSWORD`, `SEED_ADMIN_PASSWORD`, dan `SEED_KASIR_PASSWORD` tidak dibaca oleh `UserSeeder` saat ini.

## Keterbatasan yang diketahui

- HTTP LAN pada Android APK rilis belum diverifikasi melalui runtime.
- Konfigurasi cleartext belum tersedia dalam kode sumber Android saat ini.
- Konfigurasi HTTPS untuk produksi belum diverifikasi dari repositori ini.
- Penandatanganan rilis masih menggunakan keystore debug; penandatanganan produksi dan Play App Signing belum dikonfigurasi.
- Angka minimum RAM dan penyimpanan belum ditentukan melalui pengujian benchmark.
- Kompatibilitas kartu/chip RFID spesifik belum ditetapkan.
- Pengiriman FCM secara menyeluruh, perilaku API aktif, NFC pada perangkat, dan alur kerja printer memerlukan pengujian terpisah.
- Runner Linux, Windows, dan macOS belum tersedia.
- Tidak ditemukan URL layanan AI atau integrasi AI dalam kode sumber Mobile.
- URL remote repositori Mobile telah ditetapkan ke https://github.com/alhilalakbar/powergym_mobile.git. Keberhasilan akses clone tetap bergantung pada ketersediaan repositori dan izin akses akun GitHub.

## Dokumentasi resmi

- Instalasi Flutter: <https://docs.flutter.dev/install>
- Deployment Android dengan Flutter: <https://docs.flutter.dev/deployment/android>
- Pengujian Flutter: <https://docs.flutter.dev/testing>
- Android SDK Manager: <https://developer.android.com/tools/sdkmanager>
- Manifest Android: <https://developer.android.com/guide/topics/manifest/manifest-intro>
- Konfigurasi Keamanan Jaringan Android: <https://developer.android.com/privacy-and-security/security-config>
- Firebase untuk Flutter: <https://firebase.google.com/docs/flutter/setup>
- Repositori PowerGym API: <https://github.com/alhilalakbar/powergym-api>
- Spesifikasi Xiaomi Redmi 13C: <https://www.mi.com/global/product/redmi-13c/specs/>

## Kebijakan proyek

Proyek ini merupakan aplikasi internal dan tidak dipublikasikan ke pub.dev (`publish_to: none` pada `pubspec.yaml`). Ikuti kebijakan proyek terkait API, kredensial, keamanan database, dan distribusi rilis. Jangan pernah melakukan commit terhadap informasi rahasia atau menggunakan aplikasi Flutter sebagai klien database secara langsung.