import SwiftUI
import Foundation

struct EditorView: View {
    @EnvironmentObject var viewModel: NotesViewModel
    @State private var text: String = ""
    @State private var wordCount: Int = 0
    @State private var selectedType: NoteType = .note
    @State private var isRecording = false
    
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
            Text("NOTE")
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(Color(white: 0.35))
                .tracking(2)
            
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
            }
        }
    }
    
    private var editorArea: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color(white: 0.08))
                .frame(height: 1)
            
            TextEditor(text: $text)
                .font(.system(size: 18))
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
