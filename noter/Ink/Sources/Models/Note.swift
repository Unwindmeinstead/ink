import Foundation

enum NoteType: String, CaseIterable {
    case note = "note"
    case task = "task"
    
    var label: String {
        switch self {
        case .note: return "Note"
        case .task: return "Task"
        }
    }
    
    var icon: String {
        switch self {
        case .note: return "doc.text"
        case .task: return "checklist"
        }
    }
}

struct Note: Identifiable {
    let id: String
    var content: String
    var folderId: String?
    var tags: [String]
    var isPinned: Bool
    var isArchived: Bool
    var isFavorite: Bool
    var colorAccent: String
    var noteType: NoteType
    let createdAt: Date
    var updatedAt: Date
    
    static func == (lhs: Note, rhs: Note) -> Bool {
        lhs.id == rhs.id &&
        lhs.content == rhs.content &&
        lhs.noteType == rhs.noteType
    }
    
    var computedTitle: String {
        let lines = content.components(separatedBy: .newlines)
        let firstLine = lines.first ?? ""
        let title = firstLine.isEmpty ? "Untitled" : firstLine
        return title.prefix(1).uppercased() + title.dropFirst()
    }
    
    var computedPreview: String {
        let lines = content.components(separatedBy: .newlines)
        if lines.count > 1 {
            let secondLine = lines[1].trimmingCharacters(in: .whitespaces)
            if secondLine.count > 50 {
                return String(secondLine.prefix(50)) + "..."
            }
            return secondLine
        }
        return ""
    }
    
    var isEmpty: Bool {
        content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var wordCount: Int {
        content.split(whereSeparator: \.isWhitespace).count
    }
    
    init(
        id: String = UUID().uuidString,
        content: String = "",
        folderId: String? = nil,
        tags: [String] = [],
        isPinned: Bool = false,
        isArchived: Bool = false,
        isFavorite: Bool = false,
        colorAccent: String = "#FFFFFF",
        noteType: NoteType = .note,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.content = content
        self.folderId = folderId
        self.tags = tags
        self.isPinned = isPinned
        self.isArchived = isArchived
        self.isFavorite = isFavorite
        self.colorAccent = colorAccent
        self.noteType = noteType
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

struct Folder: Identifiable, Equatable {
    let id: String
    var name: String
    var icon: String
    var colorHex: String
    var sortOrder: Int
    let createdAt: Date
    
    init(
        id: String = UUID().uuidString,
        name: String,
        icon: String = "folder",
        colorHex: String = "#4A90E2",
        sortOrder: Int = 0,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.icon = icon
        self.colorHex = colorHex
        self.sortOrder = sortOrder
        self.createdAt = createdAt
    }
}

enum SmartFilter: String, CaseIterable {
    case all = "all"
    case favorites = "favorites"
    case pinned = "pinned"
    case archived = "archived"
    
    var title: String {
        switch self {
        case .all: return "All Notes"
        case .favorites: return "Favorites"
        case .pinned: return "Pinned"
        case .archived: return "Archive"
        }
    }
    
    var icon: String {
        switch self {
        case .all: return "doc.text"
        case .favorites: return "star.fill"
        case .pinned: return "pin.fill"
        case .archived: return "archivebox"
        }
    }
}

enum SortMode: String, CaseIterable {
    case updated = "updated"
    case created = "created"
    case title = "title"
    
    var label: String {
        switch self {
        case .updated: return "Date Modified"
        case .created: return "Date Created"
        case .title: return "Title A-Z"
        }
    }
}
