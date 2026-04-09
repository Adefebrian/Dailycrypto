Day 2 Belajar Swift dan Xcode 

App name : DailyCrypto 


## Yang Saya Pelajari

### API

- [x] **`URLSession`** - Class bawaan Apple untuk melakukan HTTP request (download/upload data dari internet)
- [x] **`URLSession.shared.data(from:)`** - Fungsi async untuk download data mentah (raw bytes) dari sebuah URL
- [x] **`URL(string:)`** - Membuat objek URL dari String, hasilnya optional karena bisa gagal kalau string-nya bukan URL valid
- [x] **`URLError`** - Tipe error standar untuk masalah networking (`.badURL`, `.notConnectedToInternet`, dll)
- [x] **REST API** - Cara komunikasi client-server lewat HTTP, kita kirim request ke endpoint dan terima response JSON
- [x] **JSON Decoding dari API** - Mengubah response JSON dari server menjadi struct Swift menggunakan `JSONDecoder`
- [x] **API Endpoint** - URL spesifik yang menyediakan data tertentu, contoh: `/api/tickers/?start=0&limit=10`
- [x] **Query Parameters** - Parameter yang ditambahkan di URL setelah tanda `?`, contoh: `?start=0&limit=10`
- [x] **API Key** - "Password" untuk mengakses API tertentu, ada yang public key (boleh di-client) dan secret key (harus di-server)
- [x] **API Rate Limiting** - Batasan jumlah request yang boleh dikirim dalam waktu tertentu (cegah spam)

### Async/Await

- [x] **`async`** - Keyword yang menandai fungsi berjalan secara asinkron (di background, tidak memblokir UI)
- [x] **`await`** - Keyword untuk menunggu hasil fungsi async selesai sebelum lanjut ke baris berikutnya
- [x] **`throws` + `async`** - Kombinasi: fungsi yang berjalan async DAN bisa melempar error
- [x] **`do-catch`** - Blok untuk menangkap error dari fungsi yang `throws`, kode dicoba di `do`, error ditangkap di `catch`
- [x] **`try await`** - Gabungan try dan await: "coba jalankan fungsi async ini, tangkap kalau error"
- [x] **`Task { }`** - Membuat konteks async dari dalam kode non-async (misalnya dari Button action)
- [x] **`Task { @MainActor in }`** - Task yang dijamin jalan di main thread (aman untuk update UI)
- [x] **`.task` modifier** - Menjalankan kode async saat view pertama kali muncul (pengganti `.onAppear` untuk async)

### Computed Property

- [x] **Computed Property** - Properti yang nilainya dihitung ulang setiap kali diakses (bukan disimpan)
- [x] **Konversi tipe via computed** - Mengubah `String` ke `Double` di computed property, contoh: `var priceDouble: Double { Double(price_usd) ?? 0 }`
- [x] **`??` (Nil Coalescing)** - Memberikan nilai default kalau hasil konversi nil, contoh: `Double("abc") ?? 0` hasilnya `0`

### Timer dan Auto-Refresh

- [x] **`Timer.scheduledTimer`** - Membuat timer yang berulang untuk menjalankan kode secara berkala
- [x] **`withTimeInterval`** - Mengatur interval waktu timer dalam detik
- [x] **`repeats: true`** - Timer berjalan terus berulang (bukan cuma sekali)
- [x] **`.invalidate()`** - Menghentikan dan membatalkan timer yang sedang berjalan
- [x] **`[weak self]`** - Mencegah memory leak (retain cycle) di closure yang mereferensi `self`
- [x] **Retain Cycle** - Masalah memori dimana dua objek saling pegang referensi sehingga tidak bisa di-deallocate

### Pagination

- [x] **Pagination** - Teknik memuat data sedikit-sedikit per halaman (bukan sekaligus semua)
- [x] **`start` dan `limit` parameter** - Mengontrol data mana yang diambil: `start=10&limit=10` = ambil 10 data mulai dari posisi 10
- [x] **Ceiling Division** - Rumus pembulatan ke atas untuk hitung total halaman: `(total + perPage - 1) / perPage`
- [x] **`max(1, ...)`** - Memastikan jumlah halaman minimal 1 (tidak boleh 0)

### AsyncImage 

- [x] **`AsyncImage(url:)`** - Komponen SwiftUI untuk memuat dan menampilkan gambar dari URL secara asinkron
- [x] **`phase` / Status Loading** - AsyncImage punya 3 status: `.empty` (loading), `.success` (berhasil), `.failure` (gagal)
- [x] **`switch phase`** - Menggunakan switch untuk menangani setiap status loading gambar secara berbeda
- [x] **`@unknown default`** - Case default untuk menangani kemungkinan case baru di masa depan (best practice)
- [x] **Fallback/Placeholder** - View pengganti saat gambar gagal dimuat (contoh: huruf pertama simbol crypto)

### SwiftUI Baru 

- [x] **`TabView`** - Membuat navigasi tab di bawah layar (seperti Instagram, Tokopedia)
- [x] **`.tag()`** - Memberi identitas unik pada setiap tab
- [x] **`Label`** - Gabungan teks + ikon dalam satu komponen (lebih ringkas dari Image + Text)
- [x] **`.tint()`** - Mengubah warna aksen untuk elemen interaktif (tab aktif, tombol)
- [x] **`NavigationLink`** - Membuat navigasi push (klik untuk masuk ke halaman baru di dalam app)
- [x] **`Link`** - Membuka URL di browser Safari (navigasi ke luar app)
- [x] **`ScrollView`** - Container scrollable yang lebih fleksibel dari List (tanpa separator baris)
- [x] **`LazyVStack`** - VStack "malas" yang cuma membuat view yang terlihat di layar (hemat memori)
- [x] **`Group`** - Wrapper untuk if-else di dalam body (karena body cuma boleh return satu view)
- [x] **`ProgressView`** - Spinner/loading indicator bawaan iOS
- [x] **`Divider`** - Garis pemisah horizontal tipis
- [x] **`EmptyView`** - View kosong yang tidak menampilkan apa-apa
- [x] **`.refreshable`** - Menambahkan fitur pull-to-refresh (tarik ke bawah untuk refresh data)
- [x] **`.scaleEffect()`** - Memperbesar/memperkecil ukuran view dengan faktor skala
- [x] **`.clipped()`** - Memotong bagian view yang keluar dari frame
- [x] **`.cornerRadius()`** - Membuat sudut view menjadi membulat
- [x] **`.clipShape()`** - Memotong view menjadi bentuk tertentu (Circle, RoundedRectangle, dll)
- [x] **`.overlay()`** - Menumpuk view lain di atas view yang sudah ada
- [x] **`.background()`** - Menambahkan view di belakang view utama
- [x] **`.lineSpacing()`** - Mengatur jarak antar baris teks (untuk readability)
- [x] **`.onDisappear`** - Kode yang dijalankan saat view menghilang dari layar
- [x] **`.fontWeight(.semibold)`** - Mengatur ketebalan font secara spesifik

### Image dan Asset

- [x] **`.resizable()`** - Modifier wajib sebelum mengubah ukuran gambar (tanpa ini gambar tidak bisa di-resize)
- [x] **`.aspectRatio(contentMode: .fit)`** - Resize gambar sambil menjaga proporsi, seluruh gambar terlihat
- [x] **`.aspectRatio(contentMode: .fill)`** - Resize gambar memenuhi frame, bagian yang keluar terpotong
- [x] **`String.prefix(1)`** - Mengambil karakter pertama dari String, contoh: `"BTC".prefix(1)` = `"B"`

### enum Sebagai Namespace

- [x] **`enum` tanpa case** - Menggunakan enum sebagai "wadah" untuk konstanta yang tidak bisa di-instantiate
- [x] **`static let`** - Properti yang bisa diakses langsung tanpa membuat instance, contoh: `APIKeys.logoDevPublicKey`

### switch Statement

- [x] **`switch`** - Struktur kontrol yang lebih rapi dari if-else untuk banyak kondisi
- [x] **`case` dan `default`** - Setiap kemungkinan nilai ditangani oleh case, sisanya oleh default
- [x] **Pattern Matching** - Swift mencocokkan nilai dengan setiap case secara berurutan dari atas

### Format Angka

- [x] **`NumberFormatter`** - Class canggih untuk format angka (mata uang, persentase, desimal)
- [x] **`.numberStyle = .currency`** - Format angka sebagai mata uang (otomatis tambah $, koma, dll)
- [x] **`String(format: "%.2f", ...)`** - Format angka dengan jumlah desimal tertentu (2 desimal)
- [x] **`String(format: "%.2f%%", ...)`** - Format persentase (%% untuk menampilkan karakter %)
- [x] **`abs()`** - Fungsi untuk mengambil nilai absolut (menghilangkan tanda minus)
- [x] **`NSNumber(value:)`** - Mengubah tipe angka Swift ke NSNumber (dibutuhkan oleh NumberFormatter)

### System Colors

- [x] **`Color(.secondarySystemBackground)`** - Warna background sekunder yang otomatis menyesuaikan dark/light mode
- [x] **`Color.primary`** - Warna teks utama (putih di dark mode, hitam di light mode)
- [x] **`Color.secondary`** - Warna teks sekunder (abu-abu yang sesuai mode)
- [x] **`Color.orange.opacity(0.15)`** - Warna dengan transparansi tertentu (15% opaque)

### Arsitektur Lanjutan

- [x] **MVVM Lengkap** - Pemisahan jelas: Model (struct data), View (tampilan), ViewModel (logika bisnis + state)
- [x] **Service Layer** - Memisahkan kode networking ke class tersendiri (CryptoService, NewsService)
- [x] **Multi-file Architecture** - Memecah kode ke 7 file berbeda berdasarkan tanggung jawab masing-masing
- [x] **Error Handling di UI** - Menampilkan pesan error yang user-friendly saat API gagal + tombol retry
- [x] **Loading States** - Mengelola 3 state berbeda: loading, success, dan error
- [x] **Fallback Pattern** - Menyediakan tampilan pengganti saat data gagal dimuat (placeholder, default value)
