import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var viewModel: NotesViewModel
    @State private var localFontSize: CGFloat = 16
    @State private var localFontFamily: String = "Poppins"
    
    private let fontFamilies = ["Poppins", "System", "Mono", "Serif"]
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.85)
                .ignoresSafeArea()
                .onTapGesture {
                    viewModel.toggleSettings()
                }
            
            VStack(spacing: 0) {
                HStack {
                    Text("Settings")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .tracking(-0.3)
                    
                    Spacer()
                    
                    Button(action: {
                        viewModel.toggleSettings()
                    }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(white: 0.5))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                .padding(.bottom, 20)
                
                Rectangle()
                    .fill(Color(white: 0.15))
                    .frame(height: 1)
                
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Font Family")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(white: 0.6))
                            .tracking(-0.2)
                        
                        HStack(spacing: 8) {
                            ForEach(fontFamilies, id: \.self) { family in
                                Button(action: {
                                    localFontFamily = family
                                    viewModel.saveFontFamily(family)
                                }) {
                                    Text(family)
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(localFontFamily == family ? .black : Color(white: 0.6))
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(localFontFamily == family ? Color.white : Color(white: 0.1))
                                        .cornerRadius(6)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    
                    Rectangle()
                        .fill(Color(white: 0.12))
                        .frame(height: 1)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Font Size")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(white: 0.6))
                            .tracking(-0.2)
                        
                        HStack {
                            Text("A")
                                .font(.system(size: 11))
                                .foregroundColor(Color(white: 0.4))
                            
                            Slider(value: $localFontSize, in: 12...28, step: 1) {
                                Text("Font Size")
                            }
                            .tint(.white)
                            .onChange(of: localFontSize) { newValue in
                                viewModel.saveFontSize(newValue)
                            }
                            
                            Text("A")
                                .font(.system(size: 22))
                                .foregroundColor(Color(white: 0.4))
                        }
                        
                        Text("\(Int(localFontSize))pt")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(Color(white: 0.35))
                            .tracking(-0.1)
                    }
                    
                    Rectangle()
                        .fill(Color(white: 0.12))
                        .frame(height: 1)
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text("About")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(white: 0.6))
                            .tracking(-0.2)
                        
                        Text("Ink v1.0")
                            .font(.system(size: 12))
                            .foregroundColor(Color(white: 0.35))
                        
                        Text("Minimal note-taking")
                            .font(.system(size: 11.5))
                            .foregroundColor(Color(white: 0.3))
                            .tracking(-0.1)
                    }
                    
                    Spacer()
                }
                .padding(24)
            }
            .frame(width: 340, height: 420)
            .background(Color(white: 0.06))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.6), radius: 30)
        }
        .onAppear {
            localFontSize = viewModel.fontSize
            localFontFamily = viewModel.fontFamily
        }
    }
}
