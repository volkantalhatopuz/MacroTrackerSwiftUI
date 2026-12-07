import SwiftUI

struct SplashView: View {
    @State private var isActive = false
    @State private var scale = 0.8
    @State private var opacity = 0.5
    
    var body: some View {
        if isActive {
            ContentView()
        } else {
            ZStack {
                Color(.systemBackground).ignoresSafeArea()
                
                VStack(spacing: 16) {
                    Image(systemName: "speedometer")
                        .font(.system(size: 80))
                        .foregroundStyle(.blue.gradient)
                    
                    Text("Makro Takipçisi")
                        .font(.largeTitle.bold())
                    
                    Text("Akıllı Beslenme Asistanın")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .scaleEffect(scale)
                .opacity(opacity)
                .onAppear {
                    withAnimation(.easeOut(duration: 1.0)) {
                        self.scale = 1.0
                        self.opacity = 1.0
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                        withAnimation {
                            self.isActive = true
                        }
                    }
                }
            }
        }
    }
}

