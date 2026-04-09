// NewsView.swift
// halaman kedua (tab News): nampilin daftar berita crypto
// setiap berita ditampilin dalam bentuk "kartu" (card)
// kalau diklik, buka halaman detail lengkapnya (NewsDetailView)

import SwiftUI

// struct NewsView = tampilan utama tab News
struct NewsView: View {

    // @StateObject = bikin dan miliki instance NewsViewModel
    @StateObject private var viewModel = NewsViewModel()

    var body: some View {

        // NavigationView = bungkus dengan navigation (biar bisa push ke detail)
        NavigationView {

            // Group = wrapper buat if-else di dalam body
            // kenapa perlu Group? karena body cuma boleh return SATU view
            // Group ngebungkus if-else jadi "satu view"
            Group {

                // ============================================
                // Kondisi 1: loading dan belum ada data
                // ============================================
                if viewModel.isLoading && viewModel.articles.isEmpty {
                    VStack(spacing: 12) {
                        ProgressView()
                        Text("Memuat berita...")
                            .foregroundColor(.gray)
                    }

                // ============================================
                // Kondisi 2: error dan belum ada data
                // ============================================
                } else if let error = viewModel.errorMessage, viewModel.articles.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "wifi.exclamationmark")
                            .font(.system(size: 40))
                            .foregroundColor(.orange)
                        Text("Gagal memuat berita")
                            .font(.headline)
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Button("Coba Lagi") {
                            Task { await viewModel.loadNews() }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.orange)
                    }
                    .padding()

                // ============================================
                // Kondisi 3: data sudah ada
                // ============================================
                } else {

                    // ScrollView = area yang bisa di-scroll (beda sama List, lebih fleksibel)
                    // ScrollView ga punya built-in row separator kayak List
                    ScrollView {

                        // LazyVStack = VStack yang "malas" (lazy)
                        // artinya: cuma bikin view yang keliatan di layar aja
                        // kalau ada 100 berita, ga langsung bikin 100 view sekaligus
                        // ini hemat memori banget buat data banyak
                        // spacing: 16 = jarak antar kartu 16 point
                        LazyVStack(spacing: 16) {

                            // loop setiap berita
                            ForEach(viewModel.articles) { article in

                                // NavigationLink = baris yang bisa diklik buat navigasi
                                // destination = view yang muncul pas diklik
                                // di sini kita navigasi ke NewsDetailView sambil passing data article
                                NavigationLink(destination: NewsDetailView(article: article)) {
                                    // NewsCardView = view custom buat satu kartu berita
                                    NewsCardView(article: article)
                                }
                                // .plain = hilangin efek biru default pada NavigationLink
                                // tanpa ini, semua teks bakal jadi biru
                                .buttonStyle(.plain)

                            } // tutup ForEach

                        } // tutup LazyVStack
                        // padding kiri-kanan dari tepi layar
                        .padding(.horizontal)
                        // padding atas biar ga nempel ke navigation bar
                        .padding(.top, 8)

                    } // tutup ScrollView
                    // pull-to-refresh juga bisa di ScrollView
                    .refreshable {
                        await viewModel.loadNews()
                    }

                } // tutup if-else

            } // tutup Group
            // judul di navigation bar
            .navigationTitle("Crypto News")
            // .task = fetch berita saat view pertama kali muncul
            .task {
                await viewModel.loadNews()
            }

        } // tutup NavigationView
    } // tutup body
} // tutup NewsView


// ============================================================
// MARK: - NewsCardView (Kartu Berita)
// view custom buat nampilin satu berita dalam bentuk card
// isinya: thumbnail (gambar), judul, ringkasan, sumber, tanggal
// ============================================================

struct NewsCardView: View {

    // data berita yang mau ditampilin
    let article: NewsArticle

    var body: some View {

        // VStack = susun elemen vertikal
        // alignment: .leading = rata kiri
        VStack(alignment: .leading, spacing: 8) {

            // ============================
            // Thumbnail (gambar berita)
            // hanya ditampilin kalau ada URL-nya
            // ============================

            // if let thumbURL = ... : cek apakah thumb_2x ga nil
            // && let url = URL(...) : DAN cek apakah URL-nya valid
            // dua kondisi sekaligus! kalau salah satu gagal, skip blok ini
            if let thumbURL = article.thumb_2x, let url = URL(string: thumbURL) {

                // AsyncImage = load gambar dari internet secara async
                AsyncImage(url: url) { phase in
                    switch phase {

                    // gambar berhasil di-load
                    case .success(let image):
                        image
                            .resizable()
                            // .fill = isi seluruh frame (bisa terpotong)
                            // bedanya .fit = masuk seluruh gambar (bisa ada ruang kosong)
                            .aspectRatio(contentMode: .fill)
                            // tinggi gambar 180 point
                            .frame(height: 180)
                            // .clipped = potong bagian gambar yang keluar dari frame
                            .clipped()
                            // sudut membulat 12 point
                            .cornerRadius(12)

                    // gagal load gambar
                    case .failure:
                        // placeholder abu-abu dengan ikon foto
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 180)
                            .overlay(
                                Image(systemName: "photo")
                                    .font(.largeTitle)
                                    .foregroundColor(.gray)
                            )

                    // masih loading
                    case .empty:
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.gray.opacity(0.1))
                            .frame(height: 180)
                            .overlay(ProgressView())

                    @unknown default:
                        // EmptyView = view kosong, ga nampilin apa-apa
                        EmptyView()
                    }
                } // tutup AsyncImage

            } // tutup if thumbnail

            // ============================
            // Judul berita
            // ============================
            Text(article.title)
                .font(.headline)
                // .primary = warna utama (putih di dark mode, hitam di light mode)
                .foregroundColor(.primary)
                // maksimal 2 baris, sisanya "..."
                .lineLimit(2)

            // ============================
            // Ringkasan berita (short isi)
            // ============================
            Text(article.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                // maksimal 3 baris biar ga terlalu panjang di list
                .lineLimit(3)

            // ============================
            // Footer: sumber berita + tanggal
            // ============================
            HStack {
                // nama sumber berita (kalau ada)
                if let site = article.news_site {
                    Text(site)
                        .font(.caption)
                        .foregroundColor(.orange)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        // badge oranye transparan
                        .background(Color.orange.opacity(0.15))
                        .cornerRadius(6)
                }

                // dorong tanggal ke kanan
                Spacer()

                // tanggal berita dalam format relative ("2 hours ago", "3 days ago")
                if let date = article.createdDate {
                    // style: .relative = format waktu relatif
                    // contoh: "2 jam lalu", "3 hari lalu"
                    Text(date, style: .relative)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            } // tutup HStack footer

        } // tutup VStack utama
        // padding di dalam kartu
        .padding()
        // warna background kartu
        // .secondarySystemBackground = abu-abu gelap di dark mode, abu-abu terang di light
        .background(Color(.secondarySystemBackground))
        // sudut kartu membulat
        .cornerRadius(16)

    } // tutup body
} // tutup NewsCardView
