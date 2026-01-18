import SwiftUI
import UIKit

struct MultilineTextField: UIViewRepresentable {
    @Binding var text: String
    @Binding var textHeight: CGFloat
    var placeholder: String
    var maxCharacters: Int
    var width: CGFloat
    var onTextChange: (Int) -> Void
    
    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.delegate = context.coordinator
        textView.font = UIFont.systemFont(ofSize: UIScreen.main.bounds.height * 0.02)
        textView.backgroundColor = .clear
        textView.textColor = .white
        textView.textContainerInset = UIEdgeInsets(top: 8, left: 0, bottom: 8, right: 0)
        textView.textContainer.lineFragmentPadding = 0
        textView.textContainer.lineBreakMode = .byWordWrapping
        textView.textContainer.widthTracksTextView = true
        textView.isScrollEnabled = false
        textView.autocorrectionType = .no
        textView.autocapitalizationType = .sentences
        textView.returnKeyType = .default
        
        textView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            textView.widthAnchor.constraint(equalToConstant: width)
        ])
        
        if text.isEmpty {
            textView.text = placeholder
            textView.textColor = .gray
        } else {
            textView.text = text
            textView.textColor = .white
        }
        
        return textView
    }
    
    func updateUIView(_ uiView: UITextView, context: Context) {
        if text.isEmpty && !uiView.isFirstResponder {
            uiView.text = placeholder
            uiView.textColor = .gray
        } else if !text.isEmpty && uiView.text == placeholder {
            uiView.text = text
            uiView.textColor = .white
        }
        
        DispatchQueue.main.async {
            let size = uiView.sizeThatFits(CGSize(width: width, height: .infinity))
            if size.height != textHeight {
                textHeight = max(50, size.height)
            }
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UITextViewDelegate {
        var parent: MultilineTextField
        
        init(_ parent: MultilineTextField) {
            self.parent = parent
        }
        
        func textViewDidBeginEditing(_ textView: UITextView) {
            if textView.text == parent.placeholder {
                textView.text = ""
                textView.textColor = .white
            }
        }
        
        func textViewDidEndEditing(_ textView: UITextView) {
            if textView.text.isEmpty {
                textView.text = parent.placeholder
                textView.textColor = .gray
            }
        }
        
        func textViewDidChange(_ textView: UITextView) {
            if textView.text != parent.placeholder {
                parent.text = textView.text
                parent.onTextChange(textView.text.count)
                
                let size = textView.sizeThatFits(CGSize(width: parent.width, height: .infinity))
                parent.textHeight = max(50, size.height)
            }
        }
        
        func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
            let currentText = textView.text ?? ""
            guard let stringRange = Range(range, in: currentText) else { return false }
            let updatedText = currentText.replacingCharacters(in: stringRange, with: text)
            return updatedText.count <= parent.maxCharacters
        }
    }
}

struct CustomTextInputView: View {
    let blockType: BlockType
    @Binding var text: String
    let onClose: () -> Void
    
    @State private var characterCount: Int = 0
    @State private var textHeight: CGFloat = 50
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
                .onTapGesture {
                    onClose()
                }
            
            ZStack(alignment: .topTrailing) {
                VStack(alignment: .leading, spacing: screenHeight * 0.02) {
                    Text(blockType.rawValue)
                        .font(.system(size: screenHeight * 0.025, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.top, screenHeight * 0.03)
                        .padding(.horizontal, screenWidth * 0.05)
                    
                    VStack(alignment: .leading, spacing: screenHeight * 0.01) {
                        MultilineTextField(
                            text: $text,
                            textHeight: $textHeight,
                            placeholder: "Enter your notes here…",
                            maxCharacters: 200,
                            width: screenWidth * 0.75,
                            onTextChange: { count in
                                characterCount = count
                            }
                        )
                        .frame(width: screenWidth * 0.75, height: textHeight)
                        .padding(.horizontal, screenWidth * 0.05)
                        
                        Rectangle()
                            .fill(Color.white)
                            .frame(height: 1)
                            .padding(.horizontal, screenWidth * 0.05)
                        
                        HStack {
                            Spacer()
                            Text("\(text.isEmpty ? 0 : characterCount)/200")
                                .font(.system(size: screenHeight * 0.016))
                                .foregroundColor(.gray)
                                .padding(.horizontal, screenWidth * 0.05)
                        }
                    }
                    .padding(.bottom, screenHeight * 0.03)
                }
                .frame(width: screenWidth * 0.85)
                .background(
                    RoundedRectangle(cornerRadius: screenWidth * 0.04)
                        .fill(Color.black)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: screenWidth * 0.04)
                        .stroke(Color("lineColor"), lineWidth: 2)
                )
                
                Button(action: onClose) {
                    Image("miniCrossButton")
                        .resizable()
                        .scaledToFit()
                        .frame(width: screenWidth * 0.08, height: screenWidth * 0.08)
                }
                .offset(x: screenWidth * 0.02, y: -screenWidth * 0.02)
            }
        }
        .onAppear {
            characterCount = text.count
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
