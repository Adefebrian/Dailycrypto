// Models.swift
// file ini isinya semua "cetak biru" data yang kita pakai di app
// ibarat kita bikin formulir: field apa aja yang harus diisi
// semua model harus Codable biar bisa di-convert dari JSON yang diterima API

// import Foundation = library dasar Swift untuk tipe data, networking, dll
// beda sama SwiftUI yang khusus untuk tampilan UI
import Foundation


// ============================================================
// MARK: - Model Data Crypto (dari CoinLore API)
// API endpoint: https://api.coinlore.net/api/tickers/
// MARK itu cuma label biar gampang navigasi di Xcode (klik breadcrumb atas)
// ============================================================

// response JSON dari CoinLore bentuknya gini:
// { "data": [ {...}, {...} ], "info": { "coins_num": 14000, "time": 123456 } }
// jadi kita butuh struct "pembungkus" dulu

// struct CoinLoreResponse = pembungkus utama response API
// Codable = bisa di-convert otomatis dari/ke JSON
struct CoinLoreResponse: Codable {
    // data = array berisi daftar koin (isinya CryptoCoin)
    // let = konstan, nilainya ga bisa diubah setelah di-set
    let data: [CryptoCoin]
    // info = metadata kayak total koin dan timestamp
    let info: CoinLoreInfo
}

// struct CoinLoreInfo = info tambahan dari response
struct CoinLoreInfo: Codable {
    // coins_num = berapa total koin yang ada di API
    let coins_num: Int
    // time = waktu data ini di-generate (UNIX timestamp)
    let time: Int
}

// struct CryptoCoin = data untuk SATU koin crypto
// Identifiable = wajib punya properti id, supaya bisa dipakai di ForEach/List
// Hashable = bisa dibandingkan, diperlukan SwiftUI internal
struct CryptoCoin: Codable, Identifiable, Hashable {

    // id dari API berupa String ("90" untuk BTC, "80" untuk ETH)
    // di JSON keynya juga "id", jadi otomatis ke-mapping
    let id: String

    // symbol = kode singkat crypto, contoh: "BTC", "ETH", "SOL"
    let symbol: String

    // name = nama lengkap, contoh: "Bitcoin", "Ethereum"
    let name: String

    // nameid = versi URL-friendly dari nama, contoh: "bitcoin"
    // berguna buat bikin URL logo fallback
    let nameid: String

    // rank = peringkat berdasarkan market cap (1 = paling besar)
    let rank: Int

    // price_usd = harga dalam dolar AS
    // ini String karena API ngirim "71888.60" (pakai kutip)
    // nanti kita convert ke Double pakai computed property
    let price_usd: String

    // percent_change_24h = perubahan harga 24 jam terakhir
    // positif = naik, negatif = turun
    let percent_change_24h: String

    // percent_change_1h = perubahan harga 1 jam terakhir
    let percent_change_1h: String

    // percent_change_7d = perubahan harga 7 hari terakhir
    let percent_change_7d: String

    // market_cap_usd = total nilai pasar (harga x jumlah koin beredar)
    let market_cap_usd: String

    // volume24 = volume trading 24 jam (berapa banyak yang diperdagangkan)
    // Double? = optional, bisa nil kalau API ga ngirim datanya
    let volume24: Double?

    // ============================================================
    // Computed Properties
    // bedanya sama stored property: computed ga nyimpen nilai,
    // tapi ngitung ulang setiap kali dipanggil
    // berguna buat convert String ke Double
    // ============================================================

    // convert price_usd String ke Double biar bisa dihitung
    var priceDouble: Double {
        // Double("71888.60") = 71888.6
        // ?? 0 = kalau convert gagal (nil), pakai 0 sebagai default
        Double(price_usd) ?? 0
    }

    // convert perubahan 24 jam ke Double
    var change24h: Double {
        Double(percent_change_24h) ?? 0
    }

    // convert perubahan 1 jam ke Double
    var change1h: Double {
        Double(percent_change_1h) ?? 0
    }

    // convert perubahan 7 hari ke Double
    var change7d: Double {
        Double(percent_change_7d) ?? 0
    }

    // convert market cap ke Double
    var marketCapDouble: Double {
        Double(market_cap_usd) ?? 0
    }

    // domain website crypto buat Logo.dev API
    // Logo.dev butuh domain website (bukan simbol) buat ambil logo
    // jadi kita mapping manual BTC -> bitcoin.org, ETH -> ethereum.org, dll
    var logoDomain: String {
        // switch = kayak if-else tapi lebih rapi kalau banyak kasus
        // kita cek symbol yang sudah di-uppercase (huruf besar semua)
        switch symbol.uppercased() {
        case "BTC": return "bitcoin.org"
        case "ETH": return "ethereum.org"
        case "USDT": return "tether.to"
        case "BNB": return "bnbchain.org"
        case "SOL": return "solana.com"
        case "XRP": return "ripple.com"
        case "USDC": return "circle.com"
        case "ADA": return "cardano.org"
        case "DOGE": return "dogecoin.com"
        case "TRX": return "tron.network"
        case "AVAX": return "avax.network"
        case "DOT": return "polkadot.network"
        case "LINK": return "chain.link"
        case "MATIC": return "polygon.technology"
        case "SHIB": return "shibatoken.com"
        case "LTC": return "litecoin.org"
        case "UNI": return "uniswap.org"
        case "ATOM": return "cosmos.network"
        // default = kalau ga ada yang cocok di atas, pakai nameid + .com
        // contoh: nameid "stellar" jadi "stellar.com"
        default: return "\(nameid).com"
        }
    }
} // tutup CryptoCoin


// ============================================================
// MARK: - Model Data Berita (dari CoinGecko News API)
// API endpoint: https://api.coingecko.com/api/v3/news?page=1
// ============================================================

// response JSON dari CoinGecko News bentuknya:
// { "data": [ { "id": 123, "title": "...", ... }, ... ] }

// struct NewsResponse = pembungkus response berita
struct NewsResponse: Codable {
    let data: [NewsArticle]
}

// struct NewsArticle = data untuk SATU berita
struct NewsArticle: Codable, Identifiable {

    // id = nomor unik berita
    let id: Int

    // title = judul berita
    let title: String

    // description = isi/ringkasan berita
    let description: String

    // author = penulis berita
    // String? = optional karena kadang API ga ngirim info penulis
    let author: String?

    // url = link ke berita asli di website sumber
    let url: String

    // news_site = nama sumber berita, misal "CoinDesk", "Bitcoin Magazine"
    // optional karena kadang ga ada
    let news_site: String?

    // thumb_2x = URL gambar thumbnail berita
    // optional karena ga semua berita punya gambar
    let thumb_2x: String?

    // created_at = waktu berita dipublish (format UNIX timestamp)
    // UNIX timestamp = jumlah detik sejak 1 Januari 1970
    // contoh: 1775761018 = sekitar April 2026
    let created_at: Int?

    // computed property: convert UNIX timestamp jadi Date biar bisa ditampilin
    var createdDate: Date? {
        // guard = pastikan created_at ga nil, kalau nil langsung return nil
        guard let timestamp = created_at else { return nil }
        // Date(timeIntervalSince1970:) = bikin Date dari UNIX timestamp
        // TimeInterval = tipe alias untuk Double
        return Date(timeIntervalSince1970: TimeInterval(timestamp))
    }
} // tutup NewsArticle
