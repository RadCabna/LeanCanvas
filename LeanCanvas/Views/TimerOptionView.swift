import SwiftUI

struct TimerOptionView: View {
    let onStart: (Bool) -> Void
    let onCancel: () -> Void
    
    @State private var useTimer = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.9)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text("Брось вызов себе!")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                
                Image(systemName: "timer")
                    .font(.system(size: 60))
                    .foregroundColor(.yellow)
                
                Text("Оформи идею за 10 минут")
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(.gray)
                
                Toggle(isOn: $useTimer) {
                    Text("Запустить челлендж")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                }
                .toggleStyle(SwitchToggleStyle(tint: .yellow))
                .padding(.horizontal, 40)
                
                HStack(spacing: 20) {
                    Button(action: {
                        onCancel()
                    }) {
                        Text("Отмена")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(12)
                    }
                    
                    Button(action: {
                        onStart(useTimer)
                    }) {
                        Text("Начать")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.yellow)
                            .cornerRadius(12)
                    }
                }
                .padding(.horizontal, 40)
            }
            .padding()
        }
    }
}
