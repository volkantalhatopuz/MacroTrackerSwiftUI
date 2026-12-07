import SwiftUI

struct SettingsView: View {
    // Otomatik kalıcı kayıt (@AppStorage)
    @AppStorage("appTheme") private var appTheme: String = "system" // system, light, dark
    @AppStorage("userName") private var userName: String = ""
    @AppStorage("userGender") private var userGender: String = "Erkek"
    @AppStorage("userWeight") private var userWeight: String = ""
    @AppStorage("dailyCalorieGoal") private var dailyCalorieGoal: String = "2500"
    
    @Environment(\.dismiss) var dismiss
    let genders = ["Erkek", "Kadın", "Belirtmek İstemiyorum"]
    
    var body: some View {
        NavigationStack {
            Form {
                // 1. Tema Ayarları
                Section("Görünüm & Tema") {
                    Picker("Uygulama Teması", selection: $appTheme) {
                        Text("Sistem").tag("system")
                        Text("Aydınlık Mod").tag("light")
                        Text("Karanlık Mod").tag("dark")
                    }
                    .pickerStyle(.segmented)
                }
                
                // 2. Hesap / Profil Bilgileri
                Section("Kullanıcı Bilgileri") {
                    HStack {
                        Text("Ad Soyad")
                        Spacer()
                        TextField("Adınız", text: $userName)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    Picker("Cinsiyet", selection: $userGender) {
                        ForEach(genders, id: \.self) { gender in
                            Text(gender)
                        }
                    }
                    
                    HStack {
                        Text("Kilo (kg)")
                        Spacer()
                        TextField("Örn: 84", text: $userWeight)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("Günlük Kalori Hedefi")
                        Spacer()
                        TextField("2500", text: $dailyCalorieGoal)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
          
            }
            .navigationTitle("Ayarlar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Tamam") { dismiss() }
                }
            }
        }
    }
}

