import SwiftUI

struct FoodItem: Identifiable, Codable {
    var id = UUID()
    var name: String
    var calories: Int
    var protein: Double
    var carbs: Double
    var fat: Double
    var date: Date = Date()
}

struct GeminiMacroResponse: Decodable {
    let name: String
    let calories: Double
    let protein: Double
    let carbs: Double
    let fat: Double
}

struct ContentView: View {
    @State private var foods: [FoodItem] = []

    @State private var showAddSheet = false
    @State private var showSettingsSheet = false
    @State private var name = ""
    @State private var calories = ""
    @State private var protein = ""
    @State private var carbs = ""
    @State private var fat = ""
    @State private var selectedDate: Date = Date()

    // Gemini
    @State private var aiPromptText = ""
    @State private var isAnalyzingAI = false
    @State private var aiErrorMessage: String? = nil
    
    @AppStorage("appTheme") private var appTheme: String = "system"
    @AppStorage("dailyCalorieGoal") private var dailyCalorieGoal: String = "2500"

    private var activeColorScheme: ColorScheme? {
        switch appTheme {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }

    private var dayCalories: Int {
        filteredFoods.reduce(0) { $0 + $1.calories }
    }

    private var goalValue: Double {
        let parsed = Double(dailyCalorieGoal.replacingOccurrences(of: ",", with: ".")) ?? 2500
        return max(parsed, 1)
    }

    private var calorieProgressRatio: Double {
        Double(dayCalories) / goalValue
    }

    private var calorieProgressPercent: Int {
        Int((calorieProgressRatio * 100).rounded())
    }


    // >>> BURAYA KENDİ API ANAHTARINI YAZ <<<
    private let geminiAPIKey = "BURAYA_GEMINI_API_KEY_GIRINIZ"

    private let storageKey = "saved_foods_v1"

    private var filteredFoods: [FoodItem] {
        foods.filter { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }
    }
    private var totalCalories: Int { filteredFoods.reduce(0) { $0 + $1.calories } }
    private var totalProtein: Double { filteredFoods.reduce(0) { $0 + $1.protein } }
    private var totalCarbs: Double { filteredFoods.reduce(0) { $0 + $1.carbs } }
    private var totalFat: Double { filteredFoods.reduce(0) { $0 + $1.fat } }

    // MARK: - Manuel ekleme
    private func addFood() {
        let cal = Int(calories) ?? 0
        let pro = Double(protein.replacingOccurrences(of: ",", with: ".")) ?? 0
        let crb = Double(carbs.replacingOccurrences(of: ",", with: ".")) ?? 0
        let ft = Double(fat.replacingOccurrences(of: ",", with: ".")) ?? 0

        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        let finalName = trimmedName.isEmpty ? "Yeni Besin" : trimmedName

        foods.append(FoodItem(name: finalName, calories: cal, protein: pro, carbs: crb, fat: ft, date: selectedDate))
        saveFoods()

        name = ""; calories = ""; protein = ""; carbs = ""; fat = ""
        showAddSheet = false
    }

    // MARK: - Kaydet / Yükle
    private func saveFoods() {
        if let encoded = try? JSONEncoder().encode(foods) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }

    private func loadFoods() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([FoodItem].self, from: data) {
            foods = decoded
        } else {
            foods = []
        }
    }

    // MARK: - Gemini
    private func addFoodWithGemini() {
        let trimmed = aiPromptText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isAnalyzingAI else { return }

        isAnalyzingAI = true
        aiErrorMessage = nil

        guard let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent") else {
            isAnalyzingAI = false
            aiErrorMessage = "Geçersiz API adresi"
            return
        }

        let prompt = """
        Şu yemeğin tahmini toplam besin değerlerini hesapla: "\(trimmed)"
        name: kısa besin adı (Türkçe), calories: kcal, protein/carbs/fat: gram.
        """

        let body: [String: Any] = [
            "contents": [
                ["parts": [["text": prompt]]]
            ],
            "generationConfig": [
                "responseMimeType": "application/json",
                "responseSchema": [
                    "type": "OBJECT",
                    "properties": [
                        "name": ["type": "STRING"],
                        "calories": ["type": "NUMBER"],
                        "protein": ["type": "NUMBER"],
                        "carbs": ["type": "NUMBER"],
                        "fat": ["type": "NUMBER"]
                    ],
                    "required": ["name", "calories", "protein", "carbs", "fat"]
                ]
            ]
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(geminiAPIKey, forHTTPHeaderField: "x-goog-api-key")
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        Task {
            do {
                let (data, response) = try await URLSession.shared.data(for: request)

                if let http = response as? HTTPURLResponse, http.statusCode != 200 {
                    let msg = String(data: data, encoding: .utf8) ?? ""
                    print("GEMINI HTTP \(http.statusCode):", msg)
                    throw NSError(domain: "MacroTracker", code: http.statusCode,
                                  userInfo: [NSLocalizedDescriptionKey: "Sunucu hatası (\(http.statusCode)). API anahtarını kontrol et."])
                }

                let rawText = try extractGeminiText(from: data)
                print("GEMINI CEVAP:", rawText)

                let cleaned = rawText
                    .replacingOccurrences(of: "```json", with: "")
                    .replacingOccurrences(of: "```", with: "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)

                guard let jsonData = cleaned.data(using: .utf8) else {
                    throw NSError(domain: "MacroTracker", code: 1,
                                  userInfo: [NSLocalizedDescriptionKey: "JSON verisi okunamadı."])
                }

                let parsed = try JSONDecoder().decode(GeminiMacroResponse.self, from: jsonData)

                await MainActor.run {
                    foods.append(FoodItem(
                        name: parsed.name,
                        calories: Int(parsed.calories.rounded()),
                        protein: parsed.protein,
                        carbs: parsed.carbs,
                        fat: parsed.fat,
                        date: selectedDate
                    ))
                    saveFoods()
                    aiPromptText = ""
                    isAnalyzingAI = false
                    showAddSheet = false
                }
            } catch {
                print("GEMINI HATA:", error)
                await MainActor.run {
                    aiErrorMessage = "Hesaplanamadı: \(error.localizedDescription)"
                    isAnalyzingAI = false
                }
            }
        }
    }

    private func extractGeminiText(from data: Data) throws -> String {
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let candidates = json["candidates"] as? [[String: Any]],
              let first = candidates.first,
              let content = first["content"] as? [String: Any],
              let parts = content["parts"] as? [[String: Any]],
              let text = parts.first?["text"] as? String else {
            throw NSError(domain: "MacroTracker", code: 2,
                          userInfo: [NSLocalizedDescriptionKey: "API yanıtı beklenmeyen formatta."])
        }
        return text
    }

    // MARK: - Ekran
    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                DatePicker("Tarih Seç", selection: $selectedDate, displayedComponents: .date)
                    .datePickerStyle(.compact)
                    .padding(.horizontal)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Günlük Toplam").font(.subheadline).foregroundStyle(.secondary)
                    Text("\(totalCalories) kcal").font(.title).bold().foregroundStyle(.blue)
                    Text("P: \(Int(totalProtein))g · K: \(Int(totalCarbs))g · Y: \(Int(totalFat))g").font(.subheadline)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(.gray.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal)

                
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Günlük Hedef: \(dayCalories) / \(Int(goalValue)) kcal")
                            .font(.subheadline.weight(.medium))
                        Spacer()
                        Text("%\(calorieProgressPercent) doldu")
                            .font(.subheadline.bold())
                            .foregroundStyle(calorieProgressPercent > 100 ? .orange : .blue)
                    }
                    ProgressView(value: min(max(calorieProgressRatio, 0), 1))
                        .tint(calorieProgressPercent > 100 ? .orange : .blue)
                }
                .padding()
                .background(.gray.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal)

            

                List {
                    ForEach(filteredFoods) { food in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(food.name).font(.headline)
                                Text("P: \(Int(food.protein))g · K: \(Int(food.carbs))g · Y: \(Int(food.fat))g")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(food.calories) kcal").font(.subheadline).bold().foregroundStyle(.blue)
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete { offsets in
                        let toDelete = offsets.map { filteredFoods[$0].id }
                        foods.removeAll { toDelete.contains($0.id) }
                        saveFoods()
                    }
                }
            }
        
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { showSettingsSheet = true } label: { Image(systemName: "gearshape.fill") }
                }


                
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAddSheet = true } label: { Image(systemName: "plus") }
                }
            }
            
            .sheet(isPresented: $showSettingsSheet) {
                SettingsView()
                    .preferredColorScheme(activeColorScheme)
            }
            
            .sheet(isPresented: $showAddSheet) {
                NavigationStack {
                    Form {
                        Section("Yapay Zeka ile Ekle") {
                            TextField("örn: 2 yumurta ve 1 dilim ekmek", text: $aiPromptText)
                            Button {
                                addFoodWithGemini()
                            } label: {
                                if isAnalyzingAI {
                                    ProgressView()
                                } else {
                                    Text("Makroları Hesapla ve Ekle")
                                }
                            }
                            .disabled(isAnalyzingAI)
                            if let err = aiErrorMessage {
                                Text(err).font(.caption).foregroundStyle(.red)
                            }
                        }

                        Section("Manuel Ekle") {
                            TextField("Besin Adı", text: $name)
                            TextField("Kalori (kcal)", text: $calories).keyboardType(.numberPad)
                            TextField("Protein (g)", text: $protein).keyboardType(.decimalPad)
                            TextField("Karbonhidrat (g)", text: $carbs).keyboardType(.decimalPad)
                            TextField("Yağ (g)", text: $fat).keyboardType(.decimalPad)
                        }
                    }
                    .navigationTitle("Yeni Besin Ekle")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("İptal") { showAddSheet = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Kaydet") { addFood() }
                        }
                    }
                }
            }
            .onAppear { loadFoods() }
        }
    }
}

#Preview {
    ContentView()
}
