# Makro Takipçisi (`MacroTrackerSwiftUI`)

SwiftUI ile geliştirilmiş iOS kalori ve makro besin takip uygulaması.

## Önceki Sürüm (v1)

- Günlük kalori, protein, karbonhidrat ve yağ özeti
- Besin ekleme ve silme
- `UserDefaults` (`saved_foods_v1`) ile yerel veri saklama
- Özel uygulama ikonu

## Mevcut Sürüm (v2)

- **Yapay Zeka ile Otomatik Makro Hesabı:** Gemini API ile serbest metinden besinlerin kalori ve makro (protein, karbonhidrat, yağ) değerlerini otomatik hesaplama ve ekleme
- **Manuel Besin Yönetimi:** Besinleri özel değerlerle manuel ekleme ve listeden silme
- **Günlük Sayfalar ve Geçmiş Takibi:** `DatePicker` ile kayıtları günlere ayırma, geçmiş günleri inceleme ve günlük özetler
- **Günlük Kalori Hedefi İlerlemesi:** Belirlenen günlük kalori hedefine göre doluluk yüzdesi ve ilerleme çubuğu
- **Ayarlar ve Tema (`SettingsView`):** `@AppStorage` ile Aydınlık, Karanlık ve Sistem teması seçimi; kilo ve günlük kalori hedefi ayarları
- **Açılış Ekranı (`SplashView`):** Animasyonlu karşılama ekranı
- **Yerel Veri Saklama:** `Codable` ve `UserDefaults` (`saved_foods_v1`) ile kalıcı kayıt

## Proje Yapısı

- `MacroTrackerApp.swift` — Uygulama yaşam döngüsü ve global renk şeması (`preferredColorScheme`) yönetimi
- `SplashView.swift` — Açılış ekranı
- `ContentView.swift` — Ana ekran, tarih filtreleme, kalori hedefi yüzdesi, manuel ve AI besin ekleme, veri yönetimi
- `SettingsView.swift` — Tema tercihi ve kullanıcı hedef ayarları

## Kurulum

`ContentView.swift` içindeki `geminiAPIKey` alanına kendi Gemini API anahtarını ekleyip Xcode'da **Cmd + R** ile çalıştırabilirsin.

