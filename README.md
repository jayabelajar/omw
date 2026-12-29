# OhMyWatch (OMW)

Aplikasi pendamping Android untuk OLIKE META S1 Lite. Dari **Get Started**, OMW otomatis memindai jam melalui scanner SDK dan menampilkan nama perangkat untuk dipilih. Jam yang sudah tersimpan tersambung kembali saat aplikasi dibuka. Avatar di Home membuka pemilih perangkat. OMW memakai [SDK FitCloudPro untuk Android](https://github.com/htangsmart/FitCloudPro-SDK-Android) untuk menghubungkan profil lokal dan menjalankan perintah langsung. Tutup koneksi aplikasi pendamping lain jika jam sedang dipakai.

Pada binding pertama, aplikasi menjelaskan kemungkinan riwayat di jam terhapus ketika identitas pengguna berganti. Isi profil aktivitas lalu pilih **Binding dan hubungkan**. OMW menyimpan identitas lokal untuk koneksi berikutnya.

APK memakai layar asli **Home**, **Faces**, **Apps**, dan **Settings**. Home menampilkan ringkasan jam. Di Faces, pilih gambar bawaan atau foto dari galeri HP, lalu konfirmasi slot tujuan untuk mengirim wallpaper ke jam. Pengunduhan template dial memerlukan internet. Apps dan Settings menyediakan kontrol perangkat sesuai dukungan SDK.

**Riwayat Health Connect** adalah jalur terpisah untuk data yang sudah diekspor oleh FitCloudPro pada Android 14+. **Explore demo** membuka dashboard simulasi, termasuk galeri dial dan alur pembaruan firmware.

Lihat [PRD](docs/prd.md) untuk konteks dan hasil pengujian. Jalankan `flutter pub get`, `flutter analyze`, `flutter test`, dan `flutter run` untuk pengembangan.
