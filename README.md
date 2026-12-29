# OhMyWatch (OMW)

Aplikasi pendamping Android untuk OLIKE META S1 Lite. Dari **Get Started**, OMW otomatis memindai jam melalui scanner SDK dan menampilkan nama perangkat untuk dipilih. Jam yang sudah tersimpan tersambung kembali saat aplikasi dibuka. Tombol Bluetooth di dashboard membuka pemilih perangkat. OMW memakai [SDK FitCloudPro untuk Android](https://github.com/htangsmart/FitCloudPro-SDK-Android) untuk menghubungkan profil lokal dan menjalankan perintah langsung. Tutup koneksi aplikasi pendamping lain jika jam sedang dipakai.

Pada binding pertama, aplikasi menjelaskan kemungkinan riwayat di jam terhapus ketika identitas pengguna berganti. Isi profil aktivitas lalu pilih **Binding dan hubungkan**. OMW menyimpan identitas lokal untuk koneksi berikutnya.

Dashboard perangkat menggunakan desain kartu, cincin baterai, dan navigasi mengambang dari UI demo. Tab **Beranda**, **Aktivitas**, **Alarm**, dan **Pengaturan** menyediakan baterai, aktivitas hari ini, alarm harian, pengingat aktivitas dan minum, cari jam, serta pengukuran detak jantung dan SpO₂ pada perangkat yang mendukungnya. Data aktivitas hari ini mencakup langkah, jarak, dan kalori. Hasil sensor membutuhkan jam yang sedang dipakai dan sampel yang valid.

**Riwayat Health Connect** adalah jalur terpisah untuk data yang sudah diekspor oleh FitCloudPro pada Android 14+. **Explore demo** membuka dashboard simulasi, termasuk galeri dial dan alur pembaruan firmware.

Lihat [PRD](docs/prd.md) untuk konteks dan hasil pengujian. Jalankan `flutter pub get`, `flutter analyze`, `flutter test`, dan `flutter run` untuk pengembangan.
