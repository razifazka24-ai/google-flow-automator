# Google Flow Batch Automator (2K)

Aplikasi desktop ringan berbasis Python dan Playwright untuk mengotomatiskan proses pembuatan gambar massal (*batch generate*) dari file teks (`.txt`), sekaligus mengunduh hasil gambar resolusi **2K** secara otomatis di **Google Flow**.

---

## Fitur Utama

* **Instalasi Otomatis 1-Klik**: Cukup jalankan 1 file `.bat`. Sistem otomatis mengecek dan menginstal kebutuhan (Python, Playwright, dan Chromium) serta menyiapkan seluruh folder kerja.
* **Semua Terpusat di Folder `draft`**: Kode aplikasi, hasil unduhan, riwayat progres, hingga data login (*cookies*) disimpan rapi dalam satu folder `draft` sehingga tidak mengotori folder lain di komputer Anda.
* **Batch Prompt dari `.txt`**: Membaca daftar prompt secara berurutan (**1 baris = 1 prompt**).
* **Auto-Download Resolusi 2K**: Otomatis membuka pratinjau hasil render, memilih opsi unduhan **2K**, dan menyimpannya dengan penomoran urut (`001.png`, `002.png`, dst.).
* **Sesi Login Persisten**: Cukup login ke akun Google satu kali di awal; sesi tersimpan aman di dalam folder lokal `draft/flow_browser_profile`.
* **Auto Resume (`checkpoint.json`)**: Jika aplikasi dijeda, ditutup, atau berhenti di tengah jalan, antrean dapat dilanjutkan otomatis dari baris terakhir.
* **Pencatat Prompt Gagal (`failed_prompts.txt`)**: Setiap prompt yang gagal terkirim, melewati batas waktu (*render timeout*), atau gagal diunduh akan dicatat otomatis ke file `failed_prompts.txt` agar mudah dijalankan ulang tanpa perlu mengecek manual satu per satu.
* **Tampilan Ringkas & Kontrol Penuh**: Dilengkapi pengaturan jeda acak antar-prompt serta tombol **Jeda / Lanjut** dan **Stop**.

---

## Cara Download & Instalasi

### Langkah 1: Unduh Installer
1. Buka halaman **[Releases](https://github.com/razifazka24-ai/google-flow-automator/releases/latest)** atau klik langsung tautan berikut:
   **[Download Install_Flow_Automator.bat](https://github.com/razifazka24-ai/google-flow-automator/releases/latest/download/Install_Flow_Automator.bat)**
   *(Catatan: Jika link di atas belum aktif, silakan masuk ke menu **Releases** di sisi kanan halaman repository ini dan unduh file `.bat` yang tersedia).*

### Langkah 2: Jalankan Proses Instalasi
1. Klik ganda (*double-click*) file **`Install_Flow_Automator.bat`** yang sudah diunduh.
   > **Jika muncul peringatan Windows SmartScreen (*"Windows protected your PC"*):**  
   > Klik **More info** lalu klik **Run anyway**. Peringatan ini wajar muncul pada file `.bat` mandiri yang tidak memiliki sertifikat digital berbayar. Seluruh kode sumber aplikasi dapat Anda periksa secara terbuka di repository ini.
2. Pada jendela pemilihan folder yang muncul, pilih lokasi induk tempat Anda ingin menaruh aplikasi (misalnya `Desktop` atau `Documents`).
3. Tunggu hingga proses otomatis selesai:
   * Sistem akan mengecek Python 3.10+, Microsoft Edge/Chrome, library Playwright, dan engine Chromium (dan mengunduhnya otomatis jika belum ada di PC Anda).
   * Sistem otomatis membuat folder **`draft`** beserta seluruh isinya dan membuat *shortcut* **Google Flow Automator** di Desktop.
4. Setelah muncul tulisan **`INSTALASI SELESAI!`**, tekan `Enter` (atau ketik `Y`) untuk langsung membuka aplikasi.

---

## Struktur Folder `draft`

Setelah instalasi selesai, seluruh komponen akan tersimpan rapi di dalam satu folder bernama **`draft`**:

```text
draft/
├── flow_automator.py            # Kode utama aplikasi
├── Jalankan_Flow_Automator.bat  # Tombol pintas untuk membuka aplikasi sehari-hari
├── contoh_prompt.txt            # Contoh format daftar prompt siap pakai
├── flow_browser_profile/        # Tempat penyimpanan cookies & sesi login akun Google
└── output_2k/                   # Folder default penyimpanan hasil gambar
    ├── 001.png                  # Hasil gambar resolusi 2K (berurutan)
    ├── 002.png
    ├── checkpoint.json          # Penanda baris terakhir yang sudah diproses
    └── failed_prompts.txt       # Daftar prompt yang gagal (muncul jika ada yang gagal)
```

---

## Panduan Penggunaan

### Tahap 1: Login & Atur Model (Wajib Dilakukan Pertama Kali)
1. Buka aplikasi melalui shortcut **Google Flow Automator** di Desktop (atau klik `Jalankan_Flow_Automator.bat` di dalam folder `draft`).
2. Pastikan pilihan **Browser** sesuai dengan yang terinstal di komputer Anda (`msedge`, `chrome`, atau `chromium`).
3. Klik tombol **`1. Login & Atur Model`**.
4. Pada jendela browser yang terbuka:
   * Login ke akun Google Anda.
   * Buka proyek Google Flow yang ingin digunakan.
   * Atur konfigurasi generasi gambar secara manual sesuai keinginan (misalnya pilihan model, rasio aspek, dan jumlah hasil per generate = **`x1`**).
5. Kembali ke jendela kecil aplikasi, lalu klik tombol **`Stop`** untuk menyimpan sesi login (*cookies*).

### Tahap 2: Menjalankan Antrean Batch Prompt
1. Siapkan file `.txt` berisi daftar prompt dengan aturan **1 baris = 1 prompt** (lihat contoh di `draft/contoh_prompt.txt`).
2. Pada aplikasi:
   * **Prompt (.txt)**: Klik **`Pilih`** dan cari file `.txt` daftar prompt Anda.
   * **Folder 2K**: Secara default sudah mengarah ke `draft/output_2k` (bisa diubah jika perlu).
   * **URL Flow**: Biarkan default atau tempelkan link proyek Google Flow spesifik Anda.
3. Sesuaikan pengaturan antrean:
   * **No #**: Nomor awal penamaan file hasil. Nilai `1` akan menghasilkan `001.png`, `002.png`, dst.
   * **Timeout (dtk)**: Batas waktu maksimal menunggu 1 gambar selesai dirender (default `90` detik).
   * **Jeda (dtk)**: Rentang jeda acak antar-prompt agar aktivitas terlihat natural (default `10` - `16` detik).
   * **Auto 2K**: Centang agar gambar otomatis diunduh dalam resolusi 2K setelah selesai dirender.
   * **Auto Resume**: Centang agar antrean otomatis melanjutkan dari `checkpoint.json` jika sebelumnya sempat dihentikan.
4. Klik **`2. Mulai Antrean`** dan biarkan aplikasi bekerja hingga selesai.

---

## Cara Mengulang Prompt yang Gagal (`failed_prompts.txt`)

Jika selama proses batch ada gambar yang gagal terkirim, *render timeout*, atau gagal terunduh 2K, aplikasi akan otomatis mencatat prompt tersebut ke dalam file **`failed_prompts.txt`** di folder output (1 baris = 1 prompt, bebas duplikat).

Untuk membuat ulang gambar yang gagal tersebut:
1. Buka folder `draft/output_2k` dan cek apakah file `failed_prompts.txt` ada.
2. **Pindahkan atau ganti nama** file `failed_prompts.txt` tersebut (misalnya menjadi `ulang_gagal.txt`) agar tidak bercampur jika nanti ada kegagalan baru.
3. Pada aplikasi:
   * Pilih file `ulang_gagal.txt` pada kolom **Prompt (.txt)**.
   * Naikkan nilai **No #** ke nomor urut setelah file terakhir di folder output (misalnya jika file terakhir adalah `050.png`, isi **No #** dengan `51`) supaya gambar lama tidak tertimpa.
4. Klik **`2. Mulai Antrean`**.

---

## Tanya Jawab & Pemecahan Masalah (FAQ)

* **Apakah saya harus login ulang setiap kali membuka aplikasi?**  
  Tidak. Selama folder `draft/flow_browser_profile` tidak dihapus, sesi login akun Google Anda akan tetap tersimpan.

* **Browser gagal terbuka atau langsung tertutup saat memulai antrean?**  
  Pastikan tidak ada jendela browser profil automasi yang masih nyangkut di latar belakang, atau coba ganti pilihan **Browser** di pengaturan (misalnya dari `msedge` ke `chrome` atau `chromium`).

* **Tombol download 2K gagal / timeout saat mengunduh?**  
  Pastikan koneksi internet stabil dan antarmuka Google Flow menggunakan bahasa Inggris (`?hl=en` di akhir URL). Prompt yang gagal diunduh akan otomatis masuk ke `failed_prompts.txt` untuk dicoba ulang.

* **Antivirus atau browser memblokir unduhan file `.bat`?**  
  Beberapa antivirus memblokir file `.bat` karena di dalamnya terdapat skrip pengunduh komponen otomatis (`Python` dan `Playwright`). Anda dapat memeriksa seluruh isi skrip dengan membukanya menggunakan Notepad sebelum menjalankannya.

---

## Persyaratan Sistem
* **Sistem Operasi**: Windows 10 atau Windows 11 (64-bit)
* **Koneksi Internet**: Diperlukan saat instalasi komponen awal dan selama proses generasi gambar di Google Flow.
