import SwiftUI
import Foundation

struct EditorView: View {
    @EnvironmentObject var viewModel: NotesViewModel
    @State private var text: String = ""
    @State private var wordCount: Int = 0
    @State private var selectedType: NoteType = .note
    @State private var isRecording = false
    @State private var savePulse = false
    
    var body: some View {
        VStack(spacing: 0) {
            topToolbar
                .padding(.horizontal, 40)
                .padding(.top, 16)
                .padding(.bottom, 16)
            
            editorArea
            
            bottomBar
        }
        .background(Color.black)
        .onAppear {
            loadNote()
        }
        .onChange(of: viewModel.currentNote?.id) { _ in
            loadNote()
        }
    }
    
    private var topToolbar: some View {
        HStack(spacing: 4) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Text("SELECTED")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundColor(Color(white: 0.35))
                        .tracking(1.8)

                    Text(selectedType.label.uppercased())
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.white)
                        .tracking(1.6)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(Color.white.opacity(0.08))
                        )
                        .overlay(
                            Capsule()
                                .stroke(Color.white.opacity(0.18), lineWidth: 1)
                        )
                }

                editorTools
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                TypeButton(type: .note, isSelected: selectedType == .note) {
                    selectedType = .note
                    saveNoteType()
                }
                
                TypeButton(type: .task, isSelected: selectedType == .task) {
                    selectedType = .task
                    saveNoteType()
                }
                
                Rectangle()
                    .fill(Color(white: 0.2))
                    .frame(width: 1, height: 18)
                    .padding(.horizontal, 4)
                
                micButton
                
                Rectangle()
                    .fill(Color(white: 0.2))
                    .frame(width: 1, height: 18)
                    .padding(.horizontal, 4)
                
                wordCounter

                saveIndicator
            }
        }
    }

    private var editorTools: some View {
        HStack(spacing: 8) {
            Text("EDIT")
                .font(.system(size: 9, weight: .medium))
                .foregroundColor(Color(white: 0.28))
                .tracking(1.6)

            EditorToolButton(label: "H1") {
                appendSnippet("\n# ")
            }

            EditorToolButton(label: "•") {
                appendSnippet("\n• ")
            }

            EditorToolButton(label: "☑") {
                appendSnippet("\n- [ ] ")
            }

            EditorToolButton(label: "\"") {
                appendSnippet("\n> ")
            }
        }
    }
    
    private var editorArea: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color(white: 0.08))
                .frame(height: 1)
            
            TextEditor(text: $text)
                .font(.system(size: viewModel.fontSize))
                .foregroundColor(.white)
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .padding(.horizontal, 40)
                .padding(.vertical, 16)
                .onChange(of: text) { newValue in
                    viewModel.updateContent(newValue)
                    wordCount = newValue.split(whereSeparator: \.isWhitespace).count
                }
            
            Rectangle()
                .fill(Color(white: 0.08))
                .frame(height: 1)
        }
    }
    
    private var bottomBar: some View {
        HStack {
            if let note = viewModel.currentNote {
                Text(viewModel.formattedDate(note.updatedAt))
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(Color(white: 0.25))
            }
            
            Spacer()
        }
        .padding(.horizontal, 40)
        .padding(.vertical, 12)
    }
    
    private var micButton: some View {
        Button(action: {
            if isRecording {
                viewModel.stopRecording()
            } else {
                viewModel.startRecording { [self] transcript in
                    text = text + " " + transcript
                    viewModel.updateContent(text)
                }
            }
            isRecording.toggle()
        }) {
            Image(systemName: isRecording ? "mic.fill" : "mic")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(isRecording ? .red : Color(white: 0.5))
                .frame(width: 26, height: 26)
                .background(isRecording ? Color.red.opacity(0.15) : Color(white: 0.1))
                .cornerRadius(5)
        }
        .buttonStyle(.plain)
    }
    
    private var wordCounter: some View {
        Text("\(wordCount) words")
            .font(.system(size: 11, weight: .medium, design: .rounded))
            .foregroundColor(Color(white: 0.4))
    }

    private var saveIndicator: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(saveColor)
                .frame(width: 7, height: 7)
                .scaleEffect(savePulse ? 1.2 : 0.9)
                .opacity(savePulse ? 1.0 : 0.5)
                .animation(
                    viewModel.saveState == .saving || viewModel.saveState == .pending
                        ? .easeInOut(duration: 0.75).repeatForever(autoreverses: true)
                        : .easeOut(duration: 0.2),
                    value: savePulse
                )

            Text(saveLabel)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(Color(white: 0.45))
        }
        .onAppear {
            updateSavePulse(for: viewModel.saveState)
        }
        .onChange(of: viewModel.saveState) { newValue in
            updateSavePulse(for: newValue)
        }
    }

    private var saveColor: Color {
        switch viewModel.saveState {
        case .saving, .pending:
            return Color(red: 0.36, green: 0.73, blue: 0.95)
        case .saved:
            return Color(red: 0.45, green: 0.84, blue: 0.58)
        case .idle:
            return Color(white: 0.25)
        }
    }

    private var saveLabel: String {
        switch viewModel.saveState {
        case .saving:
            return "Saving"
        case .pending:
            return "Autosave queued"
        case .saved:
            return "Saved"
        case .idle:
            return "Ready"
        }
    }
    
    private func loadNote() {
        if let note = viewModel.currentNote {
            text = note.content
            selectedType = note.noteType
            let words = note.content.split { $0.isWhitespace }
            wordCount = words.count
        }
    }
    
    private func saveNoteType() {
        viewModel.updateNoteType(selectedType)
    }

    private func appendSnippet(_ snippet: String) {
        text += snippet
    }

    private func updateSavePulse(for state: NotesViewModel.SaveState) {
        switch state {
        case .saving, .pending:
            savePulse = true
        case .saved, .idle:
            savePulse = false
        }
    }
}

struct EditorToolButton: View {
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(Color(white: 0.72))
                .frame(minWidth: 24, minHeight: 22)
                .padding(.horizontal, 5)
                .background(
                    RoundedRectangle(cornerRadius: 5)
                        .fill(Color(white: 0.08))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 5)
                        .stroke(Color(white: 0.18), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

struct TypeButton: View {
    let type: NoteType
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(type.label.uppercased())
                .font(.system(size: 10, weight: isSelected ? .bold : .medium))
                .foregroundColor(isSelected ? .white : Color(white: 0.4))
                .tracking(1.5)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(
                    RoundedRectangle(cornerRadius: 4)
                        .fill(isSelected ? Color.white.opacity(0.1) : Color.clear)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(isSelected ? Color.white.opacity(0.3) : Color(white: 0.15), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}
