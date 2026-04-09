// Services.swift
// file ini berisi kode untuk "ngobrol" sama API (ambil data dari internet)
// kita pakai async/await yang merupakan cara modern Swift untuk handle
// operasi yang butuh waktu (seperti download data)
// tanpa async/await, app kita bakal freeze/nge-hang pas nunggu data

import Foundation

// ============================================================
// MARK: - API Keys
// taruh semua API key di satu tempat biar gampang dicari dan diubah
// ============================================================

// enum dipake sebagai "wadah" untuk konstanta
// bedanya sama struct: enum ga bisa di-instantiate (ga bisa bikin instance)
// cocok buat ngelompokin nilai-nilai tetap
enum APIKeys {
    // static = bisa dipanggil langsung tanpa bikin instance
    // contoh: APIKeys.logoDevPublicKey (bukan APIKeys().logoDevPublicKey)
    // ini public key dari Logo.dev untuk nampilin logo crypto
    static let logoDevPublicKey = "pk_czfCeTGZR3e6QnIgxE_kDA"
}


// ============================================================
// MARK: - Crypto Service
// service ini ngambil data harga crypto dari CoinLore API
// CoinLore itu API gratis tanpa perlu API key, mantap
// ============================================================

// class CryptoService = kelas yang handle semua request ke CoinLore
// aku pakai class (bukan struct) karena service ini cuma perlu satu instance
class CryptoService {

    // func fetchCoins = fungsi untuk ngambil daftar crypto
    // async = fungsi ini jalan di background, ga blocking main thread (UI tetap lancar)
    // throws = fungsi ini bisa lempar error (kalau gagal konek, URL salah, dll)
    // parameter start: posisi mulai data (buat pagination)
    //   - halaman 1 = start 0, halaman 2 = start 10, halaman 3 = start 20
    // parameter limit: berapa banyak data yang mau diambil per halaman
    // return CoinLoreResponse: struct yang berisi array koin + info total
    func fetchCoins(start: Int, limit: Int) async throws -> CoinLoreResponse {

        // bikin URL string dengan string interpolation \()
        // contoh hasilnya: "https://api.coinlore.net/api/tickers/?start=0&limit=10"
        let urlString = "https://api.coinlore.net/api/tickers/?start=\(start)&limit=\(limit)"

        // guard let = "pastiin ini berhasil, kalau gagal langsung keluar"
        // URL(string:) bisa gagal kalau string-nya bukan URL yang valid
        // kalau gagal, kita lempar (throw) error URLError
        guard let url = URL(string: urlString) else {
            // throw = lempar error ke pemanggil fungsi ini
            // URLError(.badURL) = error standar yang artinya "URL-nya salah"
            throw URLError(.badURL)
        }

        // ini bagian pentingnya: download data dari internet!
        // URLSession.shared = singleton (satu instance) untuk semua network request
        // .data(from: url) = download data mentah (raw bytes) dari URL
        // await = "tunggu sampai download selesai" (tapi ga freeze UI)
        // try = "coba jalankan, bisa gagal" (harus di dalam do-catch atau throw)
        // (data, _) = kita ambil data-nya aja, response HTTP-nya diabaikan pakai _
        let (data, _) = try await URLSession.shared.data(from: url)

        // JSONDecoder() = alat untuk convert JSON jadi struct Swift
        // .decode(CoinLoreResponse.self, from: data):
        //   - CoinLoreResponse.self = "aku mau convert jadi tipe CoinLoreResponse"
        //   - from: data = data mentah yang mau di-convert
        // ini bisa gagal kalau format JSON ga sesuai sama struct kita
        let decoded = try JSONDecoder().decode(CoinLoreResponse.self, from: data)

        // return = kembalikan hasil ke pemanggil fungsi
        return decoded

    } // tutup fetchCoins

    // fungsi static untuk bikin URL logo crypto dari Logo.dev API
    // static = bisa dipanggil langsung: CryptoService.logoURL(for: "bitcoin.org")
    // tanpa perlu bikin instance dulu
    // return URL? = bisa nil kalau URL-nya ga valid
    static func logoURL(for domain: String) -> URL? {
        // Logo.dev API format: https://img.logo.dev/DOMAIN?token=KEY&size=128
        // contoh: https://img.logo.dev/bitcoin.org?token=pk_xxx&size=128
        return URL(string: "https://img.logo.dev/\(domain)?token=\(APIKeys.logoDevPublicKey)&size=128")
    }

} // tutup CryptoService


// ============================================================
// MARK: - News Service
// service ini ngambil berita crypto dari CoinGecko News API
// juga gratis dan ga perlu API key
// ============================================================

class NewsService {

    // fungsi untuk ngambil berita crypto
    // parameter page: nomor halaman (default 1 kalau ga diisi)
    // page: Int = 1 artinya kalau pemanggil ga kirim parameter, otomatis pakai 1
    // return [NewsArticle]: array berisi daftar berita
    func fetchNews(page: Int = 1) async throws -> [NewsArticle] {

        // bikin URL untuk CoinGecko News API
        let urlString = "https://api.coingecko.com/api/v3/news?page=\(page)"

        // validasi URL (sama kayak di atas)
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }

        // download data berita dari API
        let (data, _) = try await URLSession.shared.data(from: url)

        // decode JSON jadi NewsResponse (yang isinya array NewsArticle)
        let decoded = try JSONDecoder().decode(NewsResponse.self, from: data)

        // return cuma array beritanya aja (tanpa wrapper NewsResponse)
        // decoded.data = akses properti "data" di dalam NewsResponse
        return decoded.data

    } // tutup fetchNews

} // tutup NewsService
