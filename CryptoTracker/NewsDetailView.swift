// NewsDetailView.swift
// halaman detail berita: muncul saat user klik salah satu berita di NewsView
// di sini user bisa baca berita lengkap + buka link ke sumber asli
// halaman ini "di-push" oleh NavigationLink dari NewsView

import SwiftUI

struct NewsDetailView: View {

    // data berita yang mau ditampilin
    // diterima dari NewsView lewat NavigationLink(destination: NewsDetailView(article: ...))
    let article: NewsArticle

    var body: some View {

        // ScrollView biar bisa di-scroll kalau kontennya panjang
        ScrollView {

            // VStack = susun semua elemen dari atas ke bawah
            VStack(alignment: .leading, spacing: 16) {

                // ============================
                // Gambar utama berita (header image)
                // ============================
                // cek apakah berita punya thumbnail
                if let thumbURL = article.thumb_2x, let url = URL(string: thumbURL) {

                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                // maxHeight = tinggi maksimal gambar
                                .frame(maxHeight: 250)
                                .clipped()

                        case .failure:
                            // placeholder kalau gambar gagal load
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(height: 200)
                                .overlay(
                                    Image(systemName: "photo")
                                        .font(.largeTitle)
                                        .foregroundColor(.gray)
                                )

                        case .empty:
                            // placeholder saat loading
                            Rectangle()
                                .fill(Color.gray.opacity(0.1))
                                .frame(height: 200)
                                .overlay(ProgressView())

                        @unknown default:
                            EmptyView()
                        }
                    } // tutup AsyncImage

                } // tutup if thumbnail


                // ============================
                // Bagian konten (di dalam padding)
                // ============================
                VStack(alignment: .leading, spacing: 12) {

                    // judul berita ukuran besar
                    Text(article.title)
                        // .title2 = ukuran font besar (tapi ga sebesar .title)
                        .font(.title2)
                        // .bold = tebal
                        .fontWeight(.bold)
                        .foregroundColor(.primary)

                    // baris info: sumber berita + penulis
                    HStack(spacing: 8) {
                        // badge nama sumber berita (oranye)
                        if let site = article.news_site {
                            Text(site)
                                .font(.caption)
                                // .white = teks putih di atas background oranye
                                .foregroundColor(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                // background solid oranye (beda sama yang di card yang transparan)
                                .background(Color.orange)
                                .cornerRadius(8)
                        }

                        // nama penulis (kalau ada)
                        // if let = cek apakah author ga nil
                        if let author = article.author {
                            Text(author)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                // maksimal 1 baris (nama penulis kadang panjang)
                                .lineLimit(1)
                        }
                    } // tutup HStack info

                    // tanggal dan waktu berita
                    if let date = article.createdDate {
                        HStack(spacing: 4) {
                            // ikon jam
                            Image(systemName: "clock")
                                .font(.caption2)
                            // style: .date = cuma tampilin tanggal (tanpa waktu)
                            Text(date, style: .date)
                                .font(.caption)
                            Text("pukul")
                                .font(.caption)
                            // style: .time = cuma tampilin waktu (tanpa tanggal)
                            Text(date, style: .time)
                                .font(.caption)
                        }
                        .foregroundColor(.secondary)
                    } // tutup if date

                    // garis pemisah horizontal
                    Divider()
                        .padding(.vertical, 4)

                    // ============================
                    // Isi berita lengkap
                    // ============================
                    Text(article.description)
                        // .body = ukuran font standar buat teks panjang
                        .font(.body)
                        .foregroundColor(.primary)
                        // lineSpacing = jarak antar baris (biar enak dibaca)
                        .lineSpacing(6)

                    // spacer buat kasih jarak sebelum tombol
                    Spacer()
                        .frame(height: 16)

                    // ============================
                    // Tombol buka di browser
                    // ============================
                    // cek apakah URL berita valid
                    if let url = URL(string: article.url) {
                        // Link = komponen SwiftUI yang buka URL di browser Safari
                        // bedanya sama NavigationLink: Link buka app lain (Safari)
                        // NavigationLink navigasi di dalam app kita sendiri
                        Link(destination: url) {
                            HStack {
                                Spacer()
                                // ikon Safari
                                Image(systemName: "safari")
                                Text("Baca Selengkapnya di Sumber Asli")
                                    .fontWeight(.semibold)
                                Spacer()
                            }
                            .padding()
                            .foregroundColor(.white)
                            // background oranye solid biar keliatan kayak tombol
                            .background(Color.orange)
                            .cornerRadius(12)
                        } // tutup Link
                    } // tutup if url

                } // tutup VStack konten
                // padding kiri-kanan buat konten teks
                .padding(.horizontal)

            } // tutup VStack utama

        } // tutup ScrollView
        // .inline = judul kecil di navigation bar (bukan large title)
        // cocok buat halaman detail
        .navigationBarTitleDisplayMode(.inline)

    } // tutup body
} // tutup NewsDetailView
