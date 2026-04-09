// MonitorView.swift
// halaman pertama (tab Monitor): nampilin daftar harga crypto
// ada fitur pagination (10 koin per halaman) dan auto-refresh tiap 30 detik
// data dari CoinLore API, logo dari Logo.dev API

import SwiftUI

// struct MonitorView = tampilan utama tab Monitor
struct MonitorView: View {

    // @StateObject = bikin dan "punya" ViewModel
    // bedanya sama @ObservedObject: @StateObject yang bikin instance-nya
    // @ObservedObject cuma nerima dari luar
    // private = cuma bisa diakses dari struct ini
    @StateObject private var viewModel = CryptoViewModel()

    var body: some View {

        // NavigationView = bungkus view dengan navigation bar (ada judul di atas)
        NavigationView {

            // VStack = susun elemen dari atas ke bawah (vertikal)
            // spacing: 0 = ga ada jarak antar elemen
            VStack(spacing: 0) {

                // ============================================
                // Kondisi 1: lagi loading dan belum ada data
                // ============================================
                if viewModel.isLoading && viewModel.coins.isEmpty {
                    // Spacer mendorong konten ke tengah
                    Spacer()
                    // ProgressView = spinner loading bawaan iOS
                    ProgressView("Memuat data crypto...")
                    Spacer()

                // ============================================
                // Kondisi 2: error dan belum ada data
                // ============================================
                } else if let error = viewModel.errorMessage, viewModel.coins.isEmpty {
                    // if let error = ... : "kalau errorMessage ga nil, simpan di variabel error"
                    Spacer()
                    VStack(spacing: 12) {
                        // ikon warning
                        Image(systemName: "wifi.exclamationmark")
                            .font(.system(size: 40))
                            .foregroundColor(.orange)
                        Text("Gagal memuat data")
                            .font(.headline)
                        // tampilin pesan error beneran dari API
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        // tombol buat coba lagi
                        Button("Coba Lagi") {
                            // Task = bikin konteks async di dalam closure non-async
                            Task { await viewModel.loadCoins() }
                        }
                        // .borderedProminent = tombol dengan background warna solid
                        .buttonStyle(.borderedProminent)
                        // .tint = warna tombol
                        .tint(.orange)
                    }
                    Spacer()

                // ============================================
                // Kondisi 3: data sudah ada, tampilin list
                // ============================================
                } else {

                    // List = daftar scrollable (bisa di-scroll atas bawah)
                    // mirip UITableView di UIKit tapi jauh lebih simpel
                    List {
                        // ForEach = loop setiap koin di array viewModel.coins
                        // coin in = variabel sementara buat tiap elemen
                        ForEach(viewModel.coins) { coin in
                            // CoinRowView = view custom buat satu baris koin (didefinisiin di bawah)
                            CoinRowView(coin: coin)
                        }
                    }
                    // .plain = style list tanpa background grouped
                    .listStyle(.plain)
                    // .refreshable = tarik ke bawah buat refresh (pull-to-refresh)
                    // fitur ini otomatis nampilin spinner di atas list
                    .refreshable {
                        await viewModel.loadCoins()
                    }

                    // garis pemisah antara list dan pagination
                    Divider()

                    // ============================================
                    // Pagination Controls (tombol prev/next halaman)
                    // ============================================
                    // HStack = susun elemen dari kiri ke kanan (horizontal)
                    HStack {

                        // tombol halaman sebelumnya (panah kiri)
                        Button(action: {
                            Task { await viewModel.previousPage() }
                        }) {
                            Image(systemName: "chevron.left")
                                .font(.headline)
                                // warna oranye kalau bisa diklik, abu-abu kalau ga bisa
                                .foregroundColor(viewModel.currentPage > 1 ? .orange : .gray)
                        }
                        // .disabled = nonaktifkan tombol kalau udah di halaman 1
                        .disabled(viewModel.currentPage <= 1)

                        // Spacer() = dorong elemen kiri dan kanan menjauh
                        Spacer()

                        // info halaman di tengah
                        if viewModel.isLoading {
                            // ProgressView kecil saat loading
                            ProgressView()
                                // .scaleEffect = perkecil ukuran spinner
                                .scaleEffect(0.8)
                        }
                        // tampilin "Hal 1/1400"
                        Text("Hal \(viewModel.currentPage)/\(viewModel.totalPages)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        Spacer()

                        // tombol halaman berikutnya (panah kanan)
                        Button(action: {
                            Task { await viewModel.nextPage() }
                        }) {
                            Image(systemName: "chevron.right")
                                .font(.headline)
                                .foregroundColor(viewModel.currentPage < viewModel.totalPages ? .orange : .gray)
                        }
                        .disabled(viewModel.currentPage >= viewModel.totalPages)

                    } // tutup HStack pagination
                    // padding = jarak dari tepi layar
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)

                } // tutup if-else

            } // tutup VStack utama
            // .navigationTitle = judul yang muncul besar di atas (large title)
            .navigationTitle("Crypto Monitor")
            // .task = jalankan kode async saat view pertama kali muncul
            // mirip .onAppear tapi langsung support async/await
            .task {
                // fetch data pertama kali
                await viewModel.loadCoins()
                // mulai auto-refresh setiap 30 detik
                viewModel.startAutoRefresh()
            }
            // .onDisappear = dipanggil saat view menghilang (user pindah tab misalnya)
            .onDisappear {
                // stop timer biar ga boros baterai
                viewModel.stopAutoRefresh()
            }

        } // tutup NavigationView
    } // tutup body
} // tutup MonitorView


// ============================================================
// MARK: - CoinRowView (Satu Baris Koin)
// view kecil yang nampilin info satu koin: logo, nama, harga, perubahan
// dipisah dari MonitorView biar kode lebih rapi (separation of concerns)
// ============================================================

struct CoinRowView: View {

    // let = konstan, view ini cuma nampilin data tanpa mengubahnya
    let coin: CryptoCoin

    var body: some View {

        // HStack = susun elemen horizontal (kiri ke kanan)
        // spacing: 12 = jarak antar elemen 12 point
        HStack(spacing: 12) {

            // ============================
            // Logo crypto dari Logo.dev API
            // ============================

            // AsyncImage = komponen SwiftUI buat load gambar dari URL secara async
            // otomatis handle loading, success, dan failure
            // url: ambil dari fungsi static logoURL di CryptoService
            AsyncImage(url: CryptoService.logoURL(for: coin.logoDomain)) { phase in
                // phase = status loading gambar saat ini
                // pake switch buat handle setiap kemungkinan
                switch phase {

                // gambar berhasil di-load
                case .success(let image):
                    image
                        // .resizable() = biar gambar bisa di-resize (wajib sebelum frame)
                        .resizable()
                        // .aspectRatio(.fit) = resize sambil jaga proporsi (ga stretch)
                        .aspectRatio(contentMode: .fit)

                // gagal load gambar (URL salah, server down, dll)
                case .failure:
                    // tampilin kotak oranye dengan huruf pertama simbol sebagai fallback
                    RoundedRectangle(cornerRadius: 8)
                        // .fill = isi dengan warna (opacity 0.2 = 20% transparan)
                        .fill(Color.orange.opacity(0.2))
                        // .overlay = tumpuk view lain di atasnya
                        .overlay(
                            // prefix(1) = ambil 1 karakter pertama, contoh: "BTC" jadi "B"
                            Text(String(coin.symbol.prefix(1)))
                                .font(.headline)
                                .foregroundColor(.orange)
                        )

                // masih loading (belum selesai download)
                case .empty:
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.1))
                        .overlay(
                            ProgressView()
                                .scaleEffect(0.6)
                        )

                // @unknown default = untuk handle case baru yang mungkin ditambah Apple di masa depan
                // ini best practice biar ga crash kalau Apple nambah case baru
                @unknown default:
                    EmptyView()
                }
            } // tutup AsyncImage
            // ukuran logo: 40x40 point
            .frame(width: 40, height: 40)
            // clipShape = potong gambar jadi bentuk tertentu
            // RoundedRectangle = persegi dengan sudut membulat
            .clipShape(RoundedRectangle(cornerRadius: 8))


            // ============================
            // Nama dan Simbol di tengah
            // ============================
            VStack(alignment: .leading, spacing: 2) {
                // nama koin, contoh: "Bitcoin"
                Text(coin.name)
                    .font(.headline)
                    // lineLimit(1) = maksimal 1 baris, sisanya di-truncate "..."
                    .lineLimit(1)

                // baris kedua: rank + simbol
                HStack(spacing: 4) {
                    // badge rank, contoh: "#1"
                    Text("#\(coin.rank)")
                        .font(.caption2)
                        .foregroundColor(.orange)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 1)
                        // background = warna di belakang teks
                        .background(Color.orange.opacity(0.15))
                        .cornerRadius(4)

                    // simbol koin, contoh: "BTC"
                    Text(coin.symbol)
                        .font(.caption)
                        // .secondary = warna abu-abu yang otomatis sesuai dark/light mode
                        .foregroundColor(.secondary)
                }
            }

            // Spacer = dorong elemen berikutnya ke sisi kanan layar
            Spacer()


            // ============================
            // Harga dan Perubahan di kanan
            // ============================
            VStack(alignment: .trailing, spacing: 2) {

                // harga dalam USD, contoh: "$71,888.60"
                // formatPrice = fungsi helper buatan kita (lihat di bawah)
                Text(formatPrice(coin.priceDouble))
                    .font(.subheadline)
                    // .semibold = tebal tapi ga setebal .bold
                    .fontWeight(.semibold)

                // indikator naik/turun dalam 24 jam
                HStack(spacing: 2) {
                    // ikon panah: hijau naik, merah turun
                    // ternary operator: kondisi ? nilaiTrue : nilaiFalse
                    Image(systemName: coin.change24h >= 0 ? "arrowtriangle.up.fill" : "arrowtriangle.down.fill")
                        .font(.system(size: 8))

                    // persentase perubahan, contoh: "1.09%"
                    // String(format: "%.2f%%", ...) = format angka dengan 2 desimal + tanda %
                    // abs() = nilai absolut (hilangin tanda minus)
                    // contoh: abs(-1.09) = 1.09
                    Text(String(format: "%.2f%%", abs(coin.change24h)))
                        .font(.caption)
                }
                // warna: hijau kalau naik (>= 0), merah kalau turun (< 0)
                .foregroundColor(coin.change24h >= 0 ? .green : .red)

            } // tutup VStack harga

        } // tutup HStack utama
        // padding vertikal biar row ga terlalu rapet
        .padding(.vertical, 4)

    } // tutup body

    // ============================================================
    // fungsi helper buat format harga jadi string yang cantik
    // ============================================================
    private func formatPrice(_ price: Double) -> String {
        // harga kecil (di bawah $1), tampilin 6 desimal
        // contoh: $0.000012
        if price < 1 {
            return String(format: "$%.6f", price)

        // harga sedang ($1 - $999), tampilin 2 desimal
        // contoh: $123.45
        } else if price < 1000 {
            return String(format: "$%.2f", price)

        // harga besar (>= $1000), pakai NumberFormatter pake koma
        // contoh: $71,888.60
        } else {
            // NumberFormatter = alat canggih buat format angka
            let formatter = NumberFormatter()
            // .currency = format mata uang (otomatis tambahin $, koma, dll)
            formatter.numberStyle = .currency
            // currencyCode = mata uang yang dipake
            formatter.currencyCode = "USD"
            // maksimal 2 angka di belakang koma
            formatter.maximumFractionDigits = 2
            // NSNumber(value:) = convert Double ke NSNumber (dibutuhin formatter)
            // ?? = kalau formatter gagal, pake format sederhana
            return formatter.string(from: NSNumber(value: price)) ?? "$\(price)"
        }
    } // tutup formatPrice

} // tutup CoinRowView
