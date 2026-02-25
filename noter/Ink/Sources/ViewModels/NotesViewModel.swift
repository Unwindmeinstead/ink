import Foundation
import Combine
import SwiftUI
import Speech
import AVFoundation

class NotesViewModel: ObservableObject {
    enum SaveState {
        case idle
        case pending
        case saving
        case saved
    }

    @Published var notes: [Note] = []
    @Published var folders: [Folder] = []
    @Published var currentNote: Note?
    @Published var selectedFolder: Folder?
    @Published var selectedSmartFilter: SmartFilter = .all
    @Published var searchQuery: String = ""
    @Published var sortMode: SortMode = .updated
    
    @Published var isSidebarVisible: Bool = true
    @Published var isSettingsVisible: Bool = false
    @Published var isSaving: Bool = false
    @Published var saveState: SaveState = .idle
    @Published var fontSize: CGFloat = 18
    @Published var fontFamily: String = "Poppins"
    
    @Published var isAddingFolder: Bool = false
    @Published var newFolderName: String = ""
    
    private var saveTask: DispatchWorkItem?
    private let saveDelay: TimeInterval = 1.5
    
    init() {
        loadNotes()
        loadFolders()
        loadSettings()
    }
    
    private func loadSettings() {
        if let savedFontSize = UserDefaults.standard.value(forKey: "fontSize") as? CGFloat {
            fontSize = savedFontSize
        }
        if let savedFontFamily = UserDefaults.standard.string(forKey: "fontFamily") {
            fontFamily = savedFontFamily
        }
    }
    
    func loadNotes() {
        notes = DatabaseService.shared.fetchAllNotes()
        if currentNote == nil && !notes.isEmpty {
            currentNote = filteredNotes.first
        }
    }
    
    func loadFolders() {
        folders = DatabaseService.shared.fetchAllFolders()
    }
    
    var filteredNotes: [Note] {
        var result = notes
        
        // Apply smart filter
        switch selectedSmartFilter {
        case .all:
            result = result.filter { !$0.isArchived }
        case .favorites:
            result = result.filter { $0.isFavorite && !$0.isArchived }
        case .pinned:
            result = result.filter { $0.isPinned && !$0.isArchived }
        case .archived:
            result = result.filter { $0.isArchived }
        }
        
        // Apply folder filter
        if let folder = selectedFolder {
            result = result.filter { $0.folderId == folder.id }
        }
        
        // Apply search
        if !searchQuery.isEmpty {
            result = result.filter {
                $0.computedTitle.localizedCaseInsensitiveContains(searchQuery) ||
                $0.computedPreview.localizedCaseInsensitiveContains(searchQuery)
            }
        }
        
        // Apply sorting
        switch sortMode {
        case .updated:
            result.sort { ($0.isPinned ? 1 : 0, $1.updatedAt) > ($1.isPinned ? 1 : 0, $0.updatedAt) }
        case .created:
            result.sort { $0.createdAt > $1.createdAt }
        case .title:
            result.sort { $0.computedTitle.localizedCompare($1.computedTitle) == .orderedAscending }
        }
        
        return result
    }
    
    var pinnedNotes: [Note] {
        filteredNotes.filter { $0.isPinned }
    }
    
    var regularNotes: [Note] {
        filteredNotes.filter { !$0.isPinned }
    }
    
    func createNewNote() {
        saveCurrentNoteIfNeeded()
        var newNote = Note()
        newNote.folderId = selectedFolder?.id
        currentNote = newNote
        notes.insert(newNote, at: 0)
        withAnimation(Animation.spring(response: 0.35, dampingFraction: 0.75)) {
            isSidebarVisible = true
        }
    }
    
    func selectNote(_ note: Note) {
        saveCurrentNoteIfNeeded()
        currentNote = note
    }
    
    func selectFolder(_ folder: Folder?) {
        selectedFolder = folder
        selectedSmartFilter = .all
        if let note = filteredNotes.first {
            currentNote = note
        }
    }
    
    func selectSmartFilter(_ filter: SmartFilter) {
        selectedSmartFilter = filter
        selectedFolder = nil
        if let note = filteredNotes.first {
            currentNote = note
        }
    }
    
    func updateContent(_ newContent: String) {
        guard var note = currentNote else { return }
        
        note.content = newContent
        note.updatedAt = Date()
        currentNote = note
        
        if let index = notes.firstIndex(where: { $0.id == note.id }) {
            notes[index] = note
        }
        
        saveState = .pending
        scheduleSave()
    }
    
    func updateNoteType(_ type: NoteType) {
        guard var note = currentNote else { return }
        
        note.noteType = type
        note.updatedAt = Date()
        currentNote = note
        
        if let index = notes.firstIndex(where: { $0.id == note.id }) {
            notes[index] = note
        }
        
        saveState = .pending
        scheduleSave()
    }
    
    private func scheduleSave() {
        saveTask?.cancel()
        
        let task = DispatchWorkItem { [weak self] in
            self?.performSave()
        }
        saveTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + saveDelay, execute: task)
    }
    
    private func performSave() {
        guard let note = currentNote, !note.isEmpty else { return }

        isSaving = true
        saveState = .saving
        DatabaseService.shared.saveNote(note)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.isSaving = false
            self?.saveState = .saved
        }
    }

    private func saveCurrentNoteIfNeeded() {
        saveTask?.cancel()
        if let note = currentNote, !note.isEmpty {
            DatabaseService.shared.saveNote(note)
            saveState = .saved
        }
    }
    
    func deleteNote(_ note: Note) {
        DatabaseService.shared.deleteNote(withId: note.id)
        notes.removeAll { $0.id == note.id }
        
        if currentNote?.id == note.id {
            currentNote = filteredNotes.first
        }
    }
    
    func togglePin(_ note: Note) {
        guard let index = notes.firstIndex(where: { $0.id == note.id }) else { return }
        
        withAnimation(Animation.spring(response: 0.3, dampingFraction: 0.7)) {
            notes[index].isPinned.toggle()
            DatabaseService.shared.saveNote(notes[index])
        }
    }
    
    func toggleFavorite(_ note: Note) {
        guard let index = notes.firstIndex(where: { $0.id == note.id }) else { return }
        
        withAnimation(Animation.spring(response: 0.3, dampingFraction: 0.7)) {
            notes[index].isFavorite.toggle()
            DatabaseService.shared.saveNote(notes[index])
        }
    }
    
    func archiveNote(_ note: Note) {
        guard let index = notes.firstIndex(where: { $0.id == note.id }) else { return }
        
        withAnimation(Animation.spring(response: 0.3, dampingFraction: 0.7)) {
            notes[index].isArchived = true
            DatabaseService.shared.saveNote(notes[index])
            notes.removeAll { $0.id == note.id }
        }
        
        if currentNote?.id == note.id {
            currentNote = filteredNotes.first
        }
    }
    
    func unarchiveNote(_ note: Note) {
        guard let index = notes.firstIndex(where: { $0.id == note.id }) else { return }
        
        withAnimation(Animation.spring(response: 0.3, dampingFraction: 0.7)) {
            notes[index].isArchived = false
            DatabaseService.shared.saveNote(notes[index])
        }
    }
    
    func moveNoteToFolder(_ note: Note, folder: Folder?) {
        guard let index = notes.firstIndex(where: { $0.id == note.id }) else { return }
        
        notes[index].folderId = folder?.id
        DatabaseService.shared.saveNote(notes[index])
    }
    
    func createFolder(name: String) {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        
        let folder = Folder(name: name, sortOrder: folders.count)
        DatabaseService.shared.saveFolder(folder)
        folders.append(folder)
        newFolderName = ""
        isAddingFolder = false
    }
    
    func deleteFolder(_ folder: Folder) {
        DatabaseService.shared.deleteFolder(withId: folder.id)
        folders.removeAll { $0.id == folder.id }
        
        if selectedFolder?.id == folder.id {
            selectedFolder = nil
            selectSmartFilter(.all)
        }
        
        // Reload notes as their folderId is now nil
        loadNotes()
    }
    
    func notesCount(forFolder folder: Folder?) -> Int {
        if let f = folder {
            return notes.filter { $0.folderId == f.id && !$0.isArchived }.count
        }
        return notes.filter { $0.folderId == nil && !$0.isArchived }.count
    }
    
    func notesCount(forSmartFilter filter: SmartFilter) -> Int {
        switch filter {
        case .all:
            return notes.filter { !$0.isArchived }.count
        case .favorites:
            return notes.filter { $0.isFavorite && !$0.isArchived }.count
        case .pinned:
            return notes.filter { $0.isPinned && !$0.isArchived }.count
        case .archived:
            return notes.filter { $0.isArchived }.count
        }
    }
    
    func toggleSidebar() {
        withAnimation(Animation.easeInOut(duration: 0.25)) {
            isSidebarVisible.toggle()
        }
    }
    
    func toggleSettings() {
        withAnimation(Animation.easeInOut(duration: 0.2)) {
            isSettingsVisible.toggle()
        }
    }
    
    func saveFontSize(_ size: CGFloat) {
        fontSize = size
        UserDefaults.standard.set(size, forKey: "fontSize")
    }
    
    func saveFontFamily(_ family: String) {
        fontFamily = family
        UserDefaults.standard.set(family, forKey: "fontFamily")
    }
    
    func formattedDate(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM d"
            return formatter.string(from: date)
        }
    }
    
    func formattedDetailedDate(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today at \(date.formatted(.dateTime.hour().minute()))"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            return date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
        }
    }
    
    func wordCountText(for note: Note) -> String {
        let count = note.wordCount
        return count == 1 ? "1 word" : "\(count) words"
    }
    
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    private var recordingCallback: ((String) -> Void)?
    private var accumulatedTranscript: String = ""
    
    func startRecording(onResult: @escaping (String) -> Void) {
        recordingCallback = onResult
        accumulatedTranscript = ""
        
        SFSpeechRecognizer.requestAuthorization { [weak self] status in
            guard status == .authorized else {
                print("Speech recognition not authorized")
                return
            }
            
            DispatchQueue.main.async {
                self?.beginRecording()
            }
        }
    }
    
    private func beginRecording() {
        speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
        
        guard let speechRecognizer = speechRecognizer, speechRecognizer.isAvailable else {
            print("Speech recognizer not available")
            return
        }
        
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        
        guard let recognitionRequest = recognitionRequest else { return }
        
        recognitionRequest.shouldReportPartialResults = true
        
        let inputNode = audioEngine.inputNode
        
        recognitionTask = speechRecognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self = self else { return }
            
            if let result = result {
                let transcript = result.bestTranscription.formattedString
                self.accumulatedTranscript = transcript
                
                if result.isFinal {
                    self.recordingCallback?(transcript)
                    self.stopRecording()
                }
            }
            
            if error != nil {
                self.audioEngine.stop()
                inputNode.removeTap(onBus: 0)
                self.recognitionRequest = nil
                self.recognitionTask = nil
            }
        }
        
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            self.recognitionRequest?.append(buffer)
        }
        
        audioEngine.prepare()
        
        do {
            try audioEngine.start()
            print("Audio engine started successfully")
        } catch {
            print("Failed to start audio engine: \(error)")
        }
    }
    
    func stopRecording() {
        audioEngine.stop()
        if audioEngine.inputNode.numberOfInputs > 0 {
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        recognitionRequest = nil
        recognitionTask = nil
        
        if !accumulatedTranscript.isEmpty {
            recordingCallback?(accumulatedTranscript)
        }
        recordingCallback = nil
    }
}
