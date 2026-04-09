// CryptoTrackerApp.swift
// ini file pertama yang dijalankan saat app dibuka
// semua app SwiftUI harus punya satu file dengan @main

// import SwiftUI = mengimpor library SwiftUI dari Apple
// tanpa ini kita ga bisa pakai View, App, Text, dll
import SwiftUI

// @main = penanda bahwa struct ini adalah titik mulai aplikasi
// cuma boleh ada SATU @main di seluruh project
@main
// struct = tipe data buatan kita sendiri, mirip blueprint
// CryptoTrackerApp = nama struct-nya (harus sama dengan nama project + App)
// : App = artinya struct ini mengikuti aturan protokol App
// protokol App mewajibkan kita bikin properti body yang return Scene
struct CryptoTrackerApp: App {

    // var body = properti wajib dari protokol App
    // some Scene = return tipe Scene (SwiftUI yang tentukan tipe pastinya)
    var body: some Scene {

        // WindowGroup = jendela utama aplikasi
        // di iOS cuma bisa satu jendela, di macOS bisa banyak
        WindowGroup {

            // ContentView() = view utama yang pertama kali ditampilkan
            // ini didefinisikan di file ContentView.swift
            ContentView()
                // .preferredColorScheme(.dark) = paksa selalu dark mode
                // kalau mau ikut setting HP, hapus baris ini
                .preferredColorScheme(.dark)

        } // tutup WindowGroup
    } // tutup body
} // tutup CryptoTrackerApp
