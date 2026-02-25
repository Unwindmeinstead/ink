import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: NotesViewModel
    
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
            
            EditorView()
            
            if viewModel.isSettingsVisible {
                SettingsView()
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
            }
        }
        .onAppear {
            if viewModel.currentNote == nil && !viewModel.notes.isEmpty {
                viewModel.currentNote = viewModel.notes.first
            }
        }
    }
}
