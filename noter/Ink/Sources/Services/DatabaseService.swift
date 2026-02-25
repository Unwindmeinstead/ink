import Foundation
import SQLite

class DatabaseService {
    static let shared = DatabaseService()
    
    private var db: Connection?
    private let notes = Table("notes")
    private let folders = Table("folders")
    
    // Notes columns
    private let id = Expression<String>("id")
    private let content = Expression<String>("content")
    private let folderIdCol = Expression<String?>("folder_id")
    private let tags = Expression<String>("tags")
    private let createdAt = Expression<Double>("created_at")
    private let updatedAt = Expression<Double>("updated_at")
    private let isPinned = Expression<Bool>("is_pinned")
    private let isArchived = Expression<Bool>("is_archived")
    private let isFavorite = Expression<Bool>("is_favorite")
    private let colorAccent = Expression<String>("color_accent")
    
    // Folders columns
    private let name = Expression<String>("name")
    private let icon = Expression<String>("icon")
    private let colorHex = Expression<String>("color_hex")
    private let sortOrder = Expression<Int>("sort_order")
    
    private init() {
        setupDatabase()
    }
    
    private func setupDatabase() {
        do {
            let path = getDatabasePath()
            db = try Connection(path)
            try createTables()
        } catch {
            print("Database setup error: \(error)")
        }
    }
    
    private func getDatabasePath() -> String {
        let fileManager = FileManager.default
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let inkDirectory = appSupport.appendingPathComponent("Ink")
        
        if !fileManager.fileExists(atPath: inkDirectory.path) {
            try? fileManager.createDirectory(at: inkDirectory, withIntermediateDirectories: true)
        }
        
        return inkDirectory.appendingPathComponent("notes.db").path
    }
    
    private func createTables() throws {
        try db?.run(notes.create(ifNotExists: true) { t in
            t.column(id, primaryKey: true)
            t.column(content)
            t.column(folderIdCol)
            t.column(tags, defaultValue: "")
            t.column(createdAt)
            t.column(updatedAt)
            t.column(isPinned, defaultValue: false)
            t.column(isArchived, defaultValue: false)
            t.column(isFavorite, defaultValue: false)
            t.column(colorAccent, defaultValue: "#FFFFFF")
        })
        
        try db?.run(folders.create(ifNotExists: true) { t in
            t.column(id, primaryKey: true)
            t.column(name)
            t.column(icon, defaultValue: "folder")
            t.column(colorHex, defaultValue: "#4A90E2")
            t.column(sortOrder, defaultValue: 0)
            t.column(createdAt)
        })
    }
    
    // MARK: - Notes
    
    func fetchAllNotes() -> [Note] {
        var result: [Note] = []
        do {
            let query = notes.order(isPinned.desc, updatedAt.desc)
            for row in try db!.prepare(query) {
                let note = Note(
                    id: row[id],
                    content: row[content],
                    folderId: row[folderIdCol],
                    tags: parseTags(row[tags]),
                    isPinned: row[isPinned],
                    isArchived: row[isArchived],
                    isFavorite: row[isFavorite],
                    colorAccent: row[colorAccent],
                    createdAt: Date(timeIntervalSince1970: row[createdAt]),
                    updatedAt: Date(timeIntervalSince1970: row[updatedAt])
                )
                result.append(note)
            }
        } catch {
            print("Fetch error: \(error)")
        }
        return result
    }
    
    func saveNote(_ note: Note) {
        do {
            let insert = notes.insert(or: .replace,
                id <- note.id,
                content <- note.content,
                folderIdCol <- note.folderId,
                tags <- note.tags.joined(separator: ","),
                createdAt <- note.createdAt.timeIntervalSince1970,
                updatedAt <- note.updatedAt.timeIntervalSince1970,
                isPinned <- note.isPinned,
                isArchived <- note.isArchived,
                isFavorite <- note.isFavorite,
                colorAccent <- note.colorAccent
            )
            try db?.run(insert)
        } catch {
            print("Save error: \(error)")
        }
    }
    
    func deleteNote(withId noteId: String) {
        do {
            let noteToDelete = notes.filter(id == noteId)
            try db?.run(noteToDelete.delete())
        } catch {
            print("Delete error: \(error)")
        }
    }
    
    func getNote(withId noteId: String) -> Note? {
        do {
            let query = notes.filter(id == noteId)
            if let row = try db?.pluck(query) {
                return Note(
                    id: row[id],
                    content: row[content],
                    folderId: row[folderIdCol],
                    tags: parseTags(row[tags]),
                    isPinned: row[isPinned],
                    isArchived: row[isArchived],
                    isFavorite: row[isFavorite],
                    colorAccent: row[colorAccent],
                    createdAt: Date(timeIntervalSince1970: row[createdAt]),
                    updatedAt: Date(timeIntervalSince1970: row[updatedAt])
                )
            }
        } catch {
            print("Get note error: \(error)")
        }
        return nil
    }
    
    // MARK: - Folders
    
    func fetchAllFolders() -> [Folder] {
        var result: [Folder] = []
        do {
            let query = folders.order(sortOrder.asc)
            for row in try db!.prepare(query) {
                let folder = Folder(
                    id: row[id],
                    name: row[name],
                    icon: row[icon],
                    colorHex: row[colorHex],
                    sortOrder: row[sortOrder],
                    createdAt: Date(timeIntervalSince1970: row[createdAt])
                )
                result.append(folder)
            }
        } catch {
            print("Fetch folders error: \(error)")
        }
        return result
    }
    
    func saveFolder(_ folder: Folder) {
        do {
            let insert = folders.insert(or: .replace,
                id <- folder.id,
                name <- folder.name,
                icon <- folder.icon,
                colorHex <- folder.colorHex,
                sortOrder <- folder.sortOrder,
                createdAt <- folder.createdAt.timeIntervalSince1970
            )
            try db?.run(insert)
        } catch {
            print("Save folder error: \(error)")
        }
    }
    
    func deleteFolder(withId folderId: String) {
        do {
            let folderToDelete = folders.filter(id == folderId)
            try db?.run(folderToDelete.delete())
            
            let notesInFolder = notes.filter(folderIdCol == folderId)
            try db?.run(notesInFolder.update(folderIdCol <- nil))
        } catch {
            print("Delete folder error: \(error)")
        }
    }
    
    // MARK: - Helpers
    
    private func parseTags(_ tagsString: String) -> [String] {
        if tagsString.isEmpty { return [] }
        return tagsString.components(separatedBy: ",").filter { !$0.isEmpty }
    }
}
