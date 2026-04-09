// ContentView.swift
// file ini jadi "penampung utama" yang isinya TabView
// TabView itu navigation bar di bawah layar (kayak Instagram, Tokopedia)
// di sini kita punya 2 tab: Monitor dan News

import SwiftUI

// struct ContentView = view utama yang dipanggil dari CryptoTrackerApp
struct ContentView: View {

    // @State = penyimpanan lokal di view ini
    // selectedTab = nyimpen tab mana yang lagi aktif
    // 0 = Monitor, 1 = News
    // kalau nilainya berubah, SwiftUI otomatis refresh tampilannya
    @State private var selectedTab = 0

    var body: some View {

        // TabView = bikin navigation tab di bawah layar
        // selection: $selectedTab = tab mana yang aktif (terhubung dua arah pake $)
        // tanda $ itu namanya "binding", artinya kalau user tap tab,
        // nilai selectedTab otomatis berubah, dan sebaliknya
        TabView(selection: $selectedTab) {

            // Tab pertama: halaman Monitor (daftar harga crypto)
            MonitorView()
                // .tabItem = ikon dan teks yang muncul di tab bar bawah
                // Label = gabungan teks + ikon SF Symbol dalam satu baris
                .tabItem {
                    Label("Monitor", systemImage: "chart.line.uptrend.xyaxis")
                }
                // .tag(0) = identitas tab ini, dipasangkan dengan selectedTab
                .tag(0)

            // Tab kedua: halaman News (berita crypto)
            NewsView()
                .tabItem {
                    Label("News", systemImage: "newspaper")
                }
                .tag(1)

        } // tutup TabView
        // .tint = warna aksen untuk ikon tab yang aktif
        .tint(.orange)

    } // tutup body
} // tutup ContentView
