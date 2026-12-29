# PRD OhMyWatch (OMW)

**Platform awal** Android · **Perangkat sasaran** OLIKE META S1 LITE · **Acuan implementasi** 29 Desember 2026.

## Mode perangkat langsung di OMW

Alur utama sekarang memakai SDK FitCloudPro di dalam APK Android OMW. Dari **Get Started**, OMW memindai dengan scanner SDK, menampilkan nama jam, dan membuka dashboard untuk perangkat yang dipilih. OMW menyimpan pengenal BLE secara internal. Saat dibuka kembali, OMW mencoba menyambung ke perangkat tersimpan dan membaca ringkasan terbaru. Jam juga dapat memiliki alamat Bluetooth terpisah untuk panggilan. Binding pertama menggunakan identitas lokal OMW dan profil aktivitas. Binding ke identitas baru dapat menghapus riwayat lama. Setelah binding berhasil, OMW menyimpan alamat dan identitas untuk login berikutnya.

| Kontrol pada OMW | Operasi di jam |
|---|---|
| Wallpaper di Faces | Pengguna memilih gambar bawaan atau galeri HP, mengonfirmasi slot, dan melihat progres transfer. OMW meminta geometri dial dari perangkat dan memakai template vendor. META S1 Lite melaporkan layar 240 × 296. |
| Baterai | Meminta persentase baterai melalui protokol vendor. |
| Aktivitas hari ini | Membaca total langkah, jarak dalam meter, dan energi dalam kilokalori dari ringkasan harian. |
| Alarm | Membaca daftar, menambah alarm harian, dan mengubah status aktif alarm pilihan. Aplikasi mengambil daftar terkini sebelum menulis perubahan. |
| Pengingat minum dan aktivitas | Membaca konfigurasi perangkat dan mengubah status aktif sambil mempertahankan jadwal. |
| Jangan Ganggu seharian | Tersedia di Settings → Pengingat dan koneksi → Baca pengingat bila firmware melaporkan dukungan DND. OMW membaca konfigurasi dan mengubah opsi seharian dengan mempertahankan jadwal. |
| Cari jam | Mengirim perintah mulai dan berhenti dari OMW. |
| Detak jantung dan SpO2 | Meminta pengukuran langsung dan menampilkan sampel valid bila sensor memberikan hasil. |

Uji fisik dengan FitCloudPro dihentikan berhasil melakukan binding dari OMW, membaca baterai, total aktivitas, daftar alarm, konfigurasi pengingat, serta sampel detak jantung dan SpO2 dari jam. Pengingat minum berhasil diaktifkan kemudian dikembalikan ke posisi semula.

Dashboard perangkat memakai komponen kartu, pratinjau jam, cincin baterai, dan navigasi mengambang dari UI demo. Tab Beranda menampilkan nilai aktual dari SDK. Tab Aktivitas, Alarm, dan Pengaturan menjalankan operasi pada sesi yang sama. Pada uji Android 15, aplikasi yang dibuka kembali tersambung otomatis ke META S1 Lite. Setelah koneksi diputus, scanner mendeteksi kembali jam secara langsung. Memilih nama jam dari daftar membuka dashboard dengan baterai dan aktivitas terbaru.

Kode native ada di [WatchControls.kt](../android/app/src/main/kotlin/com/example/nadi/WatchControls.kt) dan layar kontrol ada di [direct_watch_screen.dart](../lib/features/device/direct_watch_screen.dart). **Riwayat Health Connect** adalah jalur opsional. Bagian status dan rencana awal di bawah mendokumentasikan revisi sebelumnya.

## Hasil uji lanjutan dan jalur sinkronisasi

Pada uji lanjutan, OMW berhasil menyelesaikan koneksi dan penemuan layanan pada META S1 Lite setelah FitCloudPro ditutup sementara. Pada sesi tersebut baterai dan firmware standar belum terbaca. Hasil ini memperbarui catatan uji awal di bagian 3.

Menu **Sinkronisasi jam** di halaman awal menggunakan Health Connect pada Android 14 ke atas. FitCloudPro menangani sinkronisasi dengan jam dan ekspor ke Health Connect. OMW membaca langkah, durasi tidur, dan rata-rata detak jantung sejak tengah malam waktu lokal untuk data dengan asal paket FitCloudPro. Pengguna memilih izin yang diberikan. Waktu pemeriksaan menunjukkan kapan OMW membaca Health Connect. Catatan kosong dan izin yang belum diberikan ditampilkan secara terpisah.

Saat inventarisasi aplikasi di HP, halaman perangkat FitCloudPro menawarkan alarm, pengingat aktivitas, pengingat minum, dorong olahraga, dan laporan cuaca. Pada pengujian lanjutan, halaman perangkat mengonfirmasi **OLIKE META S1 LITE (Tersambung)**. Setelah izin ekspor FitCloudPro dan izin baca OMW aktif, permintaan Health Connect dari OMW berhasil. Ketiga kategori hari itu masih kosong setelah percobaan refresh. Transfer sampel nyata masih perlu diuji. Dukungan per fitur di META S1 Lite perlu dikonfirmasi setelah binding di FitCloudPro. Untuk menjalankan sinkronisasi vendor, gunakan identitas pengguna yang sebelumnya mengikat jam. Contoh SDK menyebut binding dengan identitas berbeda dapat menghapus data pengguna lama.

## 1. Tujuan produk

OhMyWatch adalah aplikasi pendamping untuk pemilik META S1 Lite yang ingin melihat apakah ponselnya benar-benar terhubung ke jam, membaca informasi yang tersedia, dan mengakses fitur jam dari satu titik masuk. Pertanyaan pertama yang harus bisa dijawab aplikasi adalah “Jam gue terhubung sekarang?” Jawabannya menentukan data dan tindakan yang layak ditampilkan di dashboard.

Gunakan **OhMyWatch** untuk nama aplikasi, **OMW** untuk monogram, dan **OLIKE META S1 LITE** untuk nama model. **Demo Watch** adalah perangkat contoh. Nama internal lama seperti `com.example.nadi` dan kunci preferensi `orbit_*` masih memiliki fungsi teknis. Perubahan identitas paket atau migrasi data perlu diperlakukan sebagai pekerjaan tersendiri.

[UI.MD](./UI.MD) dan [gambar referensi](./image.png) menjelaskan desain awal. Gunakan keduanya untuk bentuk kartu, tipografi, navigasi, dan interaksi demo. Untuk keputusan tentang Bluetooth, model yang didukung, dan arti status *Connected*, gunakan PRD ini. Animasi pairing dan angka contoh dalam brief UI berlaku untuk prototipe.

## 2. Pengguna dan perjalanan utama

| Kebutuhan pemilik jam | Alur yang dituju | Hasil yang bisa diamati |
|---|---|---|
| Menghubungkan jam pertama kali | Buka OMW → Get Started → Scan for watches → pilih META S1 Lite | OMW menampilkan hasil koneksi atau tindakan pemulihan yang spesifik. |
| Mengecek jam setelah tersambung | Buka ringkasan perangkat → lihat baterai dan firmware | Setiap nilai berasal dari pembacaan jam. Bila salah satu gagal, nilai lain tetap tampil. |
| Memakai fitur khusus perangkat | Dari layar perangkat, pilih Watch faces & health in FitCloudPro | Android membuka FitCloudPro. Jika aplikasi belum terpasang, OMW memberi petunjuk. |
| Menjelajahi UI tanpa jam | Dari halaman awal, pilih Explore demo | Pengguna bisa mencoba dashboard, editor, dan simulasi tanpa izin Bluetooth. |

## 3. Posisi saat ini

Pada pengujian dengan ponsel Android 15, META S1 Lite tercatat sebagai perangkat yang pernah dipasangkan ke Android. OMW menampilkan jam tersebut. Percobaan koneksi GATT berakhir *timeout* setelah 15 detik. Pada sesi itu belum ada penemuan layanan GATT, pembacaan baterai, atau pembacaan firmware yang berhasil. Penyebab timeout masih terbuka. Munculnya nama jam di daftar belum membuktikan bahwa jam sedang memancarkan iklan BLE atau siap menerima koneksi.

Build APK debug berhasil, analisis statis bersih, dan dua widget test lulus pada revisi acuan. Widget test mencakup dashboard demo pada 360 × 640 dan navigasi dari splash ke pairing. Keduanya berjalan tanpa radio Bluetooth fisik.

| Area UI | Perilaku pada revisi acuan | Sasaran produk |
|---|---|---|
| Penemuan dan koneksi | Memindai selama 8 detik, menggabungkan hasil dengan perangkat sistem dan riwayat pairing, lalu memfilter nama yang mengandung `metas1lite` setelah normalisasi. | Bedakan jam yang baru terlihat dari jam yang hanya tersimpan. Pengguna bisa memilih dan mencoba lagi. |
| Status perangkat | Koneksi dan pembacaan berlangsung di layar pairing. Keluar dari layar menutup sesi. Dashboard mengambil data contoh. | Satu sesi aktif dapat dipakai bersama oleh layar koneksi dan dashboard nyata. |
| Baterai dan firmware | Kode membaca karakteristik standar jika tersedia dan dapat dibaca. Dukungan pada unit target masih menunggu uji. | Sajikan nilai, waktu baca terakhir, dan status ketersediaan per kolom. |
| Watch face dan kesehatan | Galeri, editor, grafik, dan ringkasan berjalan dengan model demo. Ada pintasan Android ke FitCloudPro. | Pertahankan pintasan untuk kebutuhan nyata. Transfer dial dan impor riwayat langsung perlu bukti dukungan perangkat. |
| Notifikasi, aplikasi, pengaturan, Find Watch, pembaruan | Toggle, instalasi aplikasi, dering, lost mode, restart, dan progres firmware disimulasikan. | Tampilkan aksi nyata hanya setelah metode yang didukung dan efeknya di jam teruji. |

## 4. Kebutuhan produk dan urutan pengerjaan

### P0 · Koneksi langsung yang bisa dibuktikan

1. Pengguna memulai pemindaian secara eksplisit. Tampilkan kebutuhan izin Bluetooth saat dibutuhkan. Bila Bluetooth mati, izin ditolak, atau pemindaian selesai tanpa hasil, berikan penyebab yang diketahui dan langkah berikutnya.
2. Gabungkan pengamatan atas perangkat yang sama tanpa menggandakan kartu. Tunjukkan asal penemuan, misalnya *Terdeteksi sekarang* atau *Pernah dipasangkan*. Riwayat pairing Android hanya membantu menemukan kandidat.
3. Hanya satu upaya koneksi berjalan dalam satu waktu. Tampilkan *Menghubungkan* selama negosiasi. Status *Terhubung* membutuhkan sesi GATT aktif dan penemuan layanan yang selesai. Koneksi tetap sah ketika layanan baterai atau firmware bersifat opsional dan tidak tersedia.
4. Bila waktu tunggu habis atau koneksi terputus, akhiri progres, bersihkan status aktif, dan sediakan coba lagi. Putuskan koneksi bila pengguna memilih *Disconnect*. Pengguna harus bisa memulai sesi berikutnya tanpa menghapus pairing sistem.
5. Sediakan jalur ke FitCloudPro ketika fitur vendor dibutuhkan. Keberhasilan membuka aplikasinya hanya mengonfirmasi perpindahan aplikasi. OMW perlu bukti tersendiri untuk menyatakan data tersinkron atau dial terpasang.

### P1 · Dashboard dengan data perangkat

Setelah P0 lolos di unit fisik, pindahkan kepemilikan sesi dari widget pairing ke pengelola koneksi bersama. Dashboard memakai status sesi, nama perangkat, dan hasil pembacaan per fitur. Baterai menggunakan Battery Service `180F` / Battery Level `2A19` dengan nilai 0–100. Firmware menggunakan Device Information `180A` / Firmware Revision `2A26`. Periksa properti baca sebelum meminta data. Saat jam terputus, hapus nilai aktif atau tandai sebagai pembacaan terakhir berikut waktunya. Status tidak tersedia ditulis dengan teks agar tetap jelas tanpa warna.

Pertahankan tampilan Cupertino gelap, kartu ringkasan, aksen lime, dan navigasi UI yang sudah ada. Gunakan kartu baterai hanya ketika ada angka asli. Tampilkan nama mode demo pada jalur simulasi, termasuk ketika pengguna masuk ke layar detail. Uji keterbacaan nama perangkat, pesan kesalahan, dan tombol pada ukuran 360 × 640.

### P2 · Integrasi fitur khusus model

Prioritaskan watch face dan kesehatan sesuai pintasan yang sudah ada. Untuk setiap fitur, catat fungsi yang didukung oleh dokumentasi vendor atau SDK, izin yang diperlukan, model dan versi firmware yang diuji, serta hasil yang dapat diamati di jam. Contoh penerimaan untuk watch face adalah dial pilihan benar-benar muncul pada layar jam; untuk kesehatan adalah sampel dari jam memiliki jenis, satuan, dan waktu pengukuran yang dapat dicocokkan. Sebelum bukti tersebut ada, gunakan FitCloudPro atau jalur demo sesuai konteks. Instalasi aplikasi, lost mode, dan update firmware tetap di luar target rilis koneksi awal. Dukungan iOS dan model lain memerlukan target uji terpisah.

## 5. Arsitektur dan sumber data

| Lokasi | Tanggung jawab saat ini |
|---|---|
| [Layar pairing](../lib/features/onboarding/pairing_screen.dart) | Memakai flutter_blue_plus untuk scan, connect, discover, read, dan disconnect. Mengelola sesi selama widget hidup. |
| [Kontrak layanan](../lib/data/watch_service.dart) dan [implementasi demo](../lib/data/mock_watch_service.dart) | Operasi simulasi, pengelolaan state Riverpod, dan preferensi lokal. Kontrak ini dapat menjadi titik integrasi setelah kebutuhan sesi dan kapabilitas perangkat nyata diketahui. |
| [Model](../lib/data/models.dart) | Bentuk state dashboard, konfigurasi dial, pengaturan, aplikasi, kesehatan, dan progres pembaruan. Data contoh berasal dari jalur ini. |
| [Router](../lib/core/router.dart) dan [widget bersama](../lib/widgets/) | Rute fitur, navigasi tab, kartu, indikator, dan pratinjau jam. |
| [Manifest Android](../android/app/src/main/AndroidManifest.xml) dan [MainActivity](../android/app/src/main/kotlin/com/example/nadi/MainActivity.kt) | Deklarasi izin Bluetooth dan visibilitas paket. Kanal `omw/companion` membuka `com.topstep.fitcloudpro`. |

Preferensi demo boleh bertahan antarsesi. Status koneksi nyata harus berasal dari radio saat ini. Untuk data kesehatan yang kelak dibaca langsung, tentukan izin, tujuan, dan kebutuhan penyimpanan sebelum implementasi. Laporan uji cukup mencatat model, versi aplikasi/firmware, versi Android, tahapan, waktu, dan hasil. Hilangkan alamat Bluetooth lengkap serta data kesehatan pribadi dari laporan yang masuk repositori.

## 6. Verifikasi dan kriteria rilis

| Skenario | Kriteria lulus |
|---|---|
| Jam menyala di dekat ponsel | Catat apakah perangkat muncul dari iklan BLE, daftar sistem, atau riwayat pairing. Pilihan pengguna mengarah ke jam yang diuji. |
| Koneksi fisik | Pada META S1 Lite, rekam koneksi GATT dan penemuan layanan yang berhasil. Putuskan lalu ulangi sampai dua siklus sambung–putus berturut-turut berhasil. Ini target penerimaan P0. |
| Jam mati atau di luar jangkauan | Riwayat pairing tidak menghasilkan status aktif. Setelah timeout, pengguna bisa mengulangi scan atau koneksi. |
| Bluetooth mati atau izin ditolak | Progres berhenti, pengguna mendapat petunjuk pemulihan, dan demo tetap dapat diakses. |
| Layanan standar tersedia atau absen | Cocokkan nilai yang terbaca dengan informasi jam bila tersedia. Kegagalan satu pembacaan menghasilkan status per kolom dan tetap memungkinkan putus koneksi. |
| Koneksi hilang dan navigasi | Saat jam menjauh, status aktif berakhir. Pada P1, pindah dari pairing ke dashboard mempertahankan sesi; *Disconnect* tetap menutupnya. |
| Integrasi pendamping | Uji FitCloudPro terpasang dan tidak terpasang. Pada kasus pertama aplikasi yang benar terbuka; pada kasus kedua pengguna memperoleh petunjuk. |
| Regresi tampilan | Jalankan `flutter analyze`, `flutter test`, dan `flutter build apk --debug`. Buka kedua jalur dari splash dan periksa layar kecil. |

**Keputusan rilis:** klaim “dapat terhubung langsung ke META S1 Lite” menunggu uji P0 pada jam fisik. Klaim dukungan tiap fitur mengikuti hasil ujinya sendiri. Build hijau menandai kesiapan pengujian aplikasi.

## 7. Pertanyaan untuk sesi uji berikutnya

- Apakah META S1 Lite terlihat pada hasil iklan BLE ketika layar jam aktif, atau hanya muncul dari daftar perangkat yang pernah dipasangkan?
- Bagaimana hasil koneksi OMW ketika FitCloudPro sedang terhubung, dibandingkan setelah sesi FitCloudPro dilepas? Catat keadaan awal dan hasil kedua percobaan sebelum menyimpulkan penyebab timeout.
- Setelah GATT berhasil ditemukan, layanan mana yang menyediakan informasi perangkat, dan pembacaan mana yang benar-benar diizinkan pada firmware unit ini?
- Integrasi vendor apa yang tersedia untuk transfer dial dan sinkronisasi kesehatan pada model ini? Jawabannya menentukan fitur P2 yang dapat dipindahkan dari demo ke mode perangkat.

## Verifikasi wallpaper pada META S1 Lite

APK debug di HP terhubung melalui ADB nirkabel. Pengujian memakai handler Android OMW untuk mengirim gambar bawaan yoru.png ke slot kustom. SDK mengonfirmasi transfer dan aktivasi gaya selesai. Tampilan fisik panel jam belum diperiksa secara visual.
