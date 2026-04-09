// ViewModels.swift
// ViewModel itu "jembatan" antara data (Model) dan tampilan (View)
// tugasnya: ambil data dari Service, proses, siapin buat ditampilin di View
// ini ngikutin pola arsitektur MVVM (Model-View-ViewModel)
// MVVM itu best practice di SwiftUI, bikin kode lebih rapi dan testable

import Foundation
import SwiftUI

// ============================================================
// MARK: - Crypto ViewModel
// nge-handle semua data dan logika buat halaman Monitor
// termasuk: fetch data, pagination, auto-refresh
// ============================================================

// class (bukan struct) karena ViewModel perlu di-share ke View
// class = reference type, artinya View dan ViewModel nunjuk ke objek yang SAMA
// kalau struct, setiap kali di-pass dia di-copy (jadi beda objek)
// ObservableObject = protokol yang bikin SwiftUI bisa "ngawasin" perubahan
class CryptoViewModel: ObservableObject {

    // @Published = setiap kali properti ini berubah, UI otomatis di-refresh
    // ini inti dari reactive programming: data berubah -> UI update sendiri

    // coins = daftar koin yang ditampilin di halaman aktif
    @Published var coins: [CryptoCoin] = []

    // isLoading = buat nunjukin spinner pas lagi loading
    // true = lagi loading, false = udah selesai
    @Published var isLoading = false

    // errorMessage = pesan error kalau gagal fetch data
    // String? = optional, nil artinya ga ada error
    @Published var errorMessage: String? = nil

    // currentPage = halaman berapa yang lagi aktif (mulai dari 1)
    @Published var currentPage = 1

    // totalCoins = total koin yang ada di API (buat hitung jumlah halaman)
    @Published var totalCoins = 0

    // private = cuma bisa diakses dari dalam class ini aja
    // service = instance CryptoService buat manggil API
    private let service = CryptoService()

    // coinsPerPage = berapa koin per halaman (10 koin)
    // let = konstan, ga akan berubah
    let coinsPerPage = 10

    // computed property: hitung total halaman
    // contoh: 14000 koin / 10 per halaman = 1400 halaman
    var totalPages: Int {
        // max(1, ...) = minimal 1 halaman (ga boleh 0)
        // rumus ceiling division: (total + perPage - 1) / perPage
        // ini buat pembulatan ke atas, contoh: (25 + 10 - 1) / 10 = 3 (bukan 2)
        max(1, (totalCoins + coinsPerPage - 1) / coinsPerPage)
    }

    // timer buat auto-refresh data setiap 30 detik
    // Timer? = optional, nil kalau belum dimulai
    private var refreshTimer: Timer?

    // ============================================================
    // Fungsi-fungsi utama
    // ============================================================

    // fungsi async buat fetch data crypto dari API
    // @MainActor = pastiin kode ini jalan di main thread (thread utama)
    // kenapa? karena kita update @Published properties yang mempengaruhi UI
    // kalau update UI dari background thread, app bisa crash
    @MainActor
    func loadCoins() async {

        // set loading jadi true (nampilin spinner di UI)
        isLoading = true
        // hapus error sebelumnya
        errorMessage = nil

        // do-catch = cara Swift nge-handle error
        // kode di dalam do {} dicoba jalankan
        // kalau ada error, langsung loncat ke catch {}
        do {

            // hitung posisi start berdasarkan halaman
            // halaman 1 = start 0, halaman 2 = start 10, halaman 3 = start 20
            let start = (currentPage - 1) * coinsPerPage

            // panggil service buat fetch data dari API
            // await = "tunggu sampai selesai"
            // try = "ini bisa gagal, tolong tangkap errornya"
            let response = try await service.fetchCoins(start: start, limit: coinsPerPage)

            // update data koin dengan hasil dari API
            // karena coins itu @Published, UI otomatis ke-update
            self.coins = response.data

            // simpan total koin buat pagination
            self.totalCoins = response.info.coins_num

        } catch {
            // kalau gagal, simpan pesan error-nya
            // error.localizedDescription = deskripsi error yang bisa dibaca manusia
            self.errorMessage = error.localizedDescription
        }

        // loading selesai (sembunyikan spinner)
        isLoading = false

    } // tutup loadCoins

    // pindah ke halaman berikutnya
    @MainActor
    func nextPage() async {
        // pastinin belum di halaman terakhir
        if currentPage < totalPages {
            // naikin nomor halaman
            currentPage += 1
            // fetch data halaman baru
            await loadCoins()
        }
    } // tutup nextPage

    // pindah ke halaman sebelumnya
    @MainActor
    func previousPage() async {
        // pastinin belum di halaman pertama
        if currentPage > 1 {
            // turunin nomor halaman
            currentPage -= 1
            // fetch data halaman baru
            await loadCoins()
        }
    } // tutup previousPage

    // mulai auto-refresh setiap 30 detik
    // biar data harga selalu up-to-date tanpa user harus refresh manual
    func startAutoRefresh() {
        // Timer.scheduledTimer = bikin timer yang berulang
        // withTimeInterval: 30 = setiap 30 detik
        // repeats: true = ulangi terus (bukan cuma sekali)
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            // [weak self] = mencegah memory leak (retain cycle)
            // artinya: "kalau object ini sudah dihapus, jangan paksa tetap hidup"
            // tanpa weak self, timer bakal pegang referensi kuat ke ViewModel
            // dan ViewModel ga akan pernah di-deallocate dari memori

            // Task = bikin konteks async dari dalam closure non-async
            // @MainActor in = pastikan jalannya di main thread
            Task { @MainActor in
                await self?.loadCoins()
                // self? = optional chaining, kalau self udah nil ya ga usah jalanin
            }
        }
    } // tutup startAutoRefresh

    // berhentiin auto-refresh (hemat baterai dan data)
    func stopAutoRefresh() {
        // .invalidate() = matikan timer, berhenti jalanin callback
        refreshTimer?.invalidate()
        // set nil buat bersihkan referensi dari memori
        refreshTimer = nil
    } // tutup stopAutoRefresh

} // tutup CryptoViewModel


// ============================================================
// MARK: - News ViewModel
// nge-handle data berita crypto buat halaman News
// ============================================================

class NewsViewModel: ObservableObject {

    // daftar berita yang ditampilin
    @Published var articles: [NewsArticle] = []
    // status loading
    @Published var isLoading = false
    // pesan error (nil = ga ada error)
    @Published var errorMessage: String? = nil

    // service buat manggil News API
    private let service = NewsService()

    // fetch daftar berita dari API
    @MainActor
    func loadNews() async {

        isLoading = true
        errorMessage = nil

        do {
            // ambil berita halaman 1
            let news = try await service.fetchNews(page: 1)
            // update daftar berita -> UI langsung refresh
            self.articles = news
        } catch {
            self.errorMessage = error.localizedDescription
        }

        isLoading = false

    } // tutup loadNews

} // tutup NewsViewModel
