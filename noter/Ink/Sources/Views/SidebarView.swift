import SwiftUI

struct SidebarView: View {
    @EnvironmentObject var viewModel: NotesViewModel
    @State private var hoveredNoteId: String?
    @State private var expandedSections: Set<String> = ["smart", "folders"]
    
    var body: some View {
        VStack(spacing: 0) {
            header
            searchBar
            divider
            scrollContent
            footer
        }
        .frame(width: 260)
        .background(Color.black)
    }
    
    private var header: some View {
        HStack {
            Text("NOTES")
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(Color(white: 0.35))
                .tracking(2)
            
            Spacer()
            
            Button(action: {
                viewModel.createNewNote()
            }) {
                Image(systemName: "plus")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color(white: 0.35))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .padding(.bottom, 16)
    }
    
    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 11))
                .foregroundColor(Color(white: 0.3))
            
            TextField("Search", text: $viewModel.searchQuery)
                .font(.system(size: 12))
                .foregroundColor(.white)
                .textFieldStyle(.plain)
            
            if !viewModel.searchQuery.isEmpty {
                Button(action: { viewModel.searchQuery = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 11))
                        .foregroundColor(Color(white: 0.3))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(white: 0.06))
        .cornerRadius(8)
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
    }
    
    private var divider: some View {
        Rectangle()
            .fill(Color(white: 0.08))
            .frame(height: 1)
    }
    
    private var scrollContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                smartFiltersSection
                foldersSection
                notesSection
            }
            .padding(.vertical, 12)
        }
    }
    
    private var smartFiltersSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            sectionHeader(
                title: "SMART",
                isExpanded: expandedSections.contains("smart"),
                action: {
                    if expandedSections.contains("smart") {
                        expandedSections.remove("smart")
                    } else {
                        expandedSections.insert("smart")
                    }
                }
            )
            
            if expandedSections.contains("smart") {
                VStack(spacing: 2) {
                    ForEach(SmartFilter.allCases, id: \.self) { filter in
                        SidebarSmartItem(
                            filter: filter,
                            isSelected: viewModel.selectedSmartFilter == filter && viewModel.selectedFolder == nil,
                            count: viewModel.notesCount(forSmartFilter: filter)
                        ) {
                            viewModel.selectSmartFilter(filter)
                        }
                    }
                }
                .padding(.horizontal, 8)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
    
    private var foldersSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            sectionHeader(
                title: "FOLDERS",
                isExpanded: expandedSections.contains("folders"),
                action: {
                    if expandedSections.contains("folders") {
                        expandedSections.remove("folders")
                    } else {
                        expandedSections.insert("folders")
                    }
                }
            )
            
            if expandedSections.contains("folders") {
                VStack(spacing: 2) {
                    ForEach(viewModel.folders) { folder in
                        SidebarFolderItem(
                            folder: folder,
                            isSelected: viewModel.selectedFolder?.id == folder.id,
                            count: viewModel.notesCount(forFolder: folder)
                        ) {
                            viewModel.selectFolder(folder)
                        }
                        .contextMenu {
                            Button(role: .destructive) {
                                viewModel.deleteFolder(folder)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                    
                    addFolderButton
                }
                .padding(.horizontal, 8)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
    
    private var addFolderButton: some View {
        Group {
            if viewModel.isAddingFolder {
                HStack(spacing: 8) {
                    Image(systemName: "folder")
                        .font(.system(size: 11))
                        .foregroundColor(Color(white: 0.4))
                    
                    TextField("Folder name", text: $viewModel.newFolderName)
                        .font(.system(size: 12))
                        .foregroundColor(.white)
                        .textFieldStyle(.plain)
                        .onSubmit {
                            viewModel.createFolder(name: viewModel.newFolderName)
                        }
                    
                    Button(action: { viewModel.isAddingFolder = false }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 10))
                            .foregroundColor(Color(white: 0.3))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            } else {
                Button(action: { viewModel.isAddingFolder = true }) {
                    HStack(spacing: 8) {
                        Image(systemName: "folder.badge.plus")
                            .font(.system(size: 11))
                        Text("New Folder")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(Color(white: 0.4))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    private var notesSection: some View {
        Group {
            if !viewModel.filteredNotes.isEmpty {
                VStack(alignment: .leading, spacing: 2) {
                    sectionHeader(
                        title: viewModel.selectedSmartFilter == .all && viewModel.selectedFolder == nil ? "ALL NOTES" : "NOTES",
                        isExpanded: true,
                        action: {}
                    )
                    .padding(.horizontal, 8)
                    
                    VStack(spacing: 1) {
                        ForEach(viewModel.filteredNotes) { note in
                            NoteRowView(
                                note: note,
                                isSelected: viewModel.currentNote?.id == note.id,
                                isHovered: hoveredNoteId == note.id,
                                onDelete: { viewModel.deleteNote(note) },
                                onPin: { viewModel.togglePin(note) },
                                onFavorite: { viewModel.toggleFavorite(note) }
                            )
                            .onTapGesture { viewModel.selectNote(note) }
                            .onHover { isHovered in hoveredNoteId = isHovered ? note.id : nil }
                        }
                    }
                    .padding(.horizontal, 4)
                }
            } else if viewModel.searchQuery.isEmpty {
                VStack(spacing: 6) {
                    Spacer()
                    Text("No notes")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(white: 0.25))
                    Spacer()
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            }
        }
    }
    
    private func sectionHeader(title: String, isExpanded: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundColor(Color(white: 0.3))
                    .tracking(1)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 8, weight: .semibold))
                    .foregroundColor(Color(white: 0.25))
                    .rotationEffect(.degrees(isExpanded ? 90 : 0))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .buttonStyle(.plain)
    }
    
    private var footer: some View {
        Group {
            Rectangle()
                .fill(Color(white: 0.08))
                .frame(height: 1)
            
            HStack(spacing: 16) {
                Button(action: { viewModel.toggleSettings() }) {
                    Image(systemName: "gearshape")
                        .font(.system(size: 12))
                        .foregroundColor(Color(white: 0.3))
                }
                .buttonStyle(.plain)
                
                if let note = viewModel.currentNote {
                    Text(viewModel.wordCountText(for: note))
                        .font(.system(size: 10))
                        .foregroundColor(Color(white: 0.2))
                        .tracking(-0.1)
                }
                
                Spacer()
                
                Text("\(viewModel.filteredNotes.count)")
                    .font(.system(size: 10))
                    .foregroundColor(Color(white: 0.2))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
        }
    }
}

struct SidebarSmartItem: View {
    let filter: SmartFilter
    let isSelected: Bool
    let count: Int
    let onTap: () -> Void
    
    @State private var isHovered = false
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 10) {
                Image(systemName: filter.icon)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(isSelected ? .white : Color(white: 0.5))
                    .frame(width: 20)
                
                Text(filter.title)
                    .font(.system(size: 12, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? .white : Color(white: 0.6))
                
                Spacer()
                
                Text("\(count)")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(Color(white: 0.3))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(isSelected ? Color(white: 0.12) : (isHovered ? Color(white: 0.06) : Color.clear))
            )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovered = hovering
        }
    }
}

struct SidebarFolderItem: View {
    let folder: Folder
    let isSelected: Bool
    let count: Int
    let onTap: () -> Void
    
    @State private var isHovered = false
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 10) {
                Image(systemName: isSelected ? "folder.fill" : "folder")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color(hex: folder.colorHex))
                    .frame(width: 20)
                
                Text(folder.name)
                    .font(.system(size: 12, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? .white : Color(white: 0.6))
                    .lineLimit(1)
                
                Spacer()
                
                Text("\(count)")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(Color(white: 0.3))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(isSelected ? Color(white: 0.12) : (isHovered ? Color(white: 0.06) : Color.clear))
            )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovered = hovering
        }
    }
}

struct NoteRowView: View {
    let note: Note
    let isSelected: Bool
    let isHovered: Bool
    let onDelete: () -> Void
    let onPin: () -> Void
    let onFavorite: () -> Void
    
    var body: some View {
        HStack(spacing: 0) {
            HStack(spacing: 6) {
                if note.isPinned {
                    Image(systemName: "pin.fill")
                        .font(.system(size: 7))
                        .foregroundColor(Color(white: 0.5))
                        .rotationEffect(.degrees(45))
                }
                
                if note.isFavorite {
                    Image(systemName: "star.fill")
                        .font(.system(size: 8))
                        .foregroundColor(.yellow)
                }
            }
            .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 3) {
                Text(note.computedTitle)
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundColor(isSelected ? .white : Color(white: 0.85))
                    .tracking(-0.2)
                    .lineLimit(1)
                
                if !note.computedPreview.isEmpty {
                    Text(note.computedPreview)
                        .font(.system(size: 10.5))
                        .foregroundColor(Color(white: 0.35))
                        .tracking(-0.1)
                        .lineLimit(1)
                }
                
                Text(relativeTime(from: note.updatedAt))
                    .font(.system(size: 9.5))
                    .foregroundColor(Color(white: 0.2))
                    .tracking(-0.1)
            }
            
            Spacer()
            
            if isHovered || isSelected {
                HStack(spacing: 6) {
                    Button(action: onFavorite) {
                        Image(systemName: note.isFavorite ? "star.fill" : "star")
                            .font(.system(size: 10))
                            .foregroundColor(note.isFavorite ? .yellow : Color(white: 0.4))
                            .frame(width: 20, height: 20)
                            .background(Color(white: 0.1))
                            .cornerRadius(4)
                    }
                    .buttonStyle(.plain)
                    
                    Button(action: onPin) {
                        Image(systemName: note.isPinned ? "pin.slash" : "pin")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(note.isPinned ? .white : Color(white: 0.4))
                            .frame(width: 20, height: 20)
                            .background(note.isPinned ? Color(white: 0.25) : Color(white: 0.1))
                            .cornerRadius(4)
                    }
                    .buttonStyle(.plain)
                    
                    Button(action: onDelete) {
                        Image(systemName: "xmark")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(Color(white: 0.4))
                            .frame(width: 20, height: 20)
                            .background(Color(white: 0.1))
                            .cornerRadius(4)
                    }
                    .buttonStyle(.plain)
                }
                .transition(.opacity)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isSelected ? Color(white: 0.08) : (isHovered ? Color(white: 0.04) : Color.clear))
        )
        .contentShape(Rectangle())
    }
    
    private func relativeTime(from date: Date) -> String {
        let now = Date()
        let interval = now.timeIntervalSince(date)
        
        if interval < 60 {
            return "Just now"
        } else if interval < 3600 {
            return "\(Int(interval / 60))m"
        } else if interval < 86400 {
            return "\(Int(interval / 3600))h"
        } else if interval < 172800 {
            return "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM d"
            return formatter.string(from: date)
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: UInt64
        switch hex.count {
        case 3:
            (r, g, b) = ((int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (r, g, b) = (int >> 16, int >> 8 & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (255, 255, 255)
        }
        self.init(.sRGB, red: Double(r)/255, green: Double(g)/255, blue: Double(b)/255)
    }
}
