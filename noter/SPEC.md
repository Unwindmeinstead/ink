# Ink - Project Specification

## 1. Project Overview

- **Project Name:** Ink
- **Bundle Identifier:** com.ink.notes
- **Core Functionality:** A minimalist, pitch-black note-taking app where users click to type. First line is title. Auto-saves with subtle animation. Local-only, offline, blazing fast.
- **Target Users:** Writers, thinkers, minimalists who want distraction-free note capture
- **macOS Version Support:** macOS 13.0+ (Ventura and later)

## 2. UI/UX Specification

### Window Structure
- **Main Window:** Single window app with toggleable sidebar
- **Window Size:** Default 900x700, min 600x400
- **Title Bar:** Hidden (full custom control)
- **Sidebar:** Collapsed by default, slides in from left (width: 280pt)

### Visual Design

#### Color Palette
- **Background:** #000000 (pure black)
- **Text Primary:** #FFFFFF (pure white)
- **Text Secondary:** #666666 (gray for metadata)
- **Accent:** #333333 (subtle highlight)
- **Cursor:** #FFFFFF with subtle glow
- **Save Indicator:** #FFFFFF with 0.3 opacity pulse

#### Typography
- **Title (first line):** SF Mono Bold, 24pt
- **Body:** SF Mono Regular, 16pt
- **Sidebar Note Title:** SF Pro Text Medium, 14pt
- **Sidebar Note Preview:** SF Pro Text Regular, 12pt, #666666

#### Spacing System (8pt grid)
- **Editor Padding:** 64pt horizontal, centered content (max-width: 720pt)
- **Sidebar Item Padding:** 16pt vertical, 20pt horizontal
- **Sidebar Width:** 280pt
- **Animation Duration:** 200ms ease-out

### Views & Components

#### Main Editor View
- Pure black (#000000) background
- Centered text area (max-width 720pt)
- Blinking white cursor
- Placeholder text: "Click to write..." (appears only when empty)
- First line styled as title (larger, bold)
- Auto-save indicator: tiny white dot that pulses (top-right corner)

#### Sidebar
- Toggle with Cmd+N or hamburger icon
- Note list with:
  - Title (first line, truncated)
  - Preview (second line, truncated to 50 chars)
  - Last modified date (relative: "2m ago", "1h ago", "Yesterday")
- New note button (+ icon)
- Settings button (gear icon) at bottom

#### Settings Panel
- Appears as overlay or sheet
- Options:
  - Font size slider (12-24pt)
  - Theme toggle (future: light mode)
  - Export all notes
  - About

### Animations
- **Sidebar Toggle:** 200ms slide + fade
- **Save Indicator:** 150ms scale pulse (0.8 → 1.0 → 0.8), then fade
- **New Note:** 150ms fade-in cursor blink
- **Note Selection:** 100ms crossfade

## 3. Functionality Specification

### Core Features

1. **Note Creation**
   - Click anywhere in editor to start typing
   - Cmd+N creates new note (clears editor)
   - First line automatically treated as title

2. **Text Editing**
   - Full macOS text editing (undo/redo, copy/paste)
   - Keyboard shortcuts work natively
   - Auto-focus on click

3. **Auto-Save**
   - Saves 500ms after user stops typing (debounced)
   - Visual feedback: tiny pulse animation
   - No manual save needed
   - Saves to local SQLite database

4. **Note Management**
   - List all notes in sidebar
   - Click note to load it
   - Delete note (swipe or right-click)
   - Notes sorted by last modified (newest first)

5. **Sidebar**
   - Toggle with Cmd+S or click menu icon
   - Shows all notes with title + preview
   - Collapsed by default

### Data Handling
- **Storage:** SQLite via SQLite.swift
- **Location:** ~/Library/Application Support/Ink/notes.db
- **Schema:**
  ```
  notes (
    id TEXT PRIMARY KEY,
    content TEXT NOT NULL,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
  )
  ```

### Architecture
- **Pattern:** MVVM (Model-View-ViewModel)
- **Models:** Note (id, content, createdAt, updatedAt)
- **ViewModels:** NotesViewModel (observable), EditorViewModel
- **Views:** ContentView, EditorView, SidebarView, SettingsView

### Edge Cases
- Empty note: Don't save if content is empty
- Duplicate titles: Allowed (differentiated by ID)
- App crash: Auto-save ensures no data loss
- Very long notes: Virtualized rendering not needed (Swift handles efficiently)

## 4. Technical Specification

### Dependencies
- **SQLite.swift** (v0.14.1+) - Local database

### UI Framework
- **SwiftUI** - Native, fast, declarative

### Asset Requirements

#### App Icon (Black & White)
- Simple design: White "I" letterform or minimalist pen tip on black square
- Sizes: 16, 32, 64, 128, 256, 512, 1024 (standard macOS)

#### SF Symbols Used
- `plus` - New note
- `gearshape` - Settings
- `sidebar.left` - Toggle sidebar
- `trash` - Delete note
- `doc.text` - Note icon

### Keyboard Shortcuts
- `Cmd+N` - New note
- `Cmd+S` - Toggle sidebar
- `Cmd+,` - Settings
- `Cmd+Shift+N` - New note (alternative)
- `Escape` - Deselect / close settings

### Performance Targets
- App launch: < 500ms
- Typing latency: < 16ms (60fps)
- Save operation: < 50ms
- Note load: < 100ms
