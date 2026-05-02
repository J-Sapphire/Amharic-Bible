# Lumina Bible App - Product Requirements Document (PRD)

> **Note:** This document is the single source of truth for all features, user flows, and UX/UI specifications. It represents the "why" and "what" of the Lumina Bible App.

## 1. Product Vision & Target Audience

*To be populated by the Human Architect.*

## 2. Target Hardware Constraints

*   **Primary Target Devices:** Low-to-mid spec Android devices (e.g., Samsung A35/A55).
*   **Performance Goals:** 60fps scrolling, minimal memory footprint, efficient offline search.

## 3. Core Features & User Flows

### 3.1 Main Bible Reader: Features & User Flow

**Core Features:**

*   **High-Fidelity Text Rendering:** Displays the Bible text using specified Amharic (`Abyssinica SIL`) and English fonts. Automatically strips HTML tags from the source data and renders text within parentheses `()` in italics for stylistic emphasis. Verse numbers are smaller, bold, and colored distinctly from the main text.
*   **Dynamic `AppBar` Title:** The `AppBar` dynamically displays the localized book name (from our canonical map) and the chapter number (e.g., `"ማቴዎስ 2"`), providing clear context.
*   **Fluid Chapter Navigation:** Users can navigate linearly to the previous or next chapter using prominent, floating chevron buttons (`<`, `>`).
*   **Last Read Persistence:** The app automatically saves the user's current location (book and chapter) to `SharedPreferences` as soon as they land on the `ReaderScreen`. This populates the "Continue Reading" card on the `HomeScreen`.
*   **Verse Selection & Interaction:** A single tap on a verse selects it, changing its background to a neutral selection tint and triggering the appearance of the Verse Action Toolbar (CAB). This is the entry point for all study tools.

**User Flow: "Seamless Reading and Chapter Hopping" (Persona: Yohannes)**

1.  **Arrive on Screen:** Yohannes lands on the `ReaderScreen` (e.g., at "ማቴዎስ 1") either from the `HomeScreen` or by re-opening the app to his last-read location.
2.  **Read & Scroll:** He scrolls through the chapter. The text is large, clear, and easy to read.
3.  **Navigate to Next Chapter:** After finishing Chapter 1, he taps the floating `>` chevron on the right side of the screen.
4.  **Instant Update:** The `ReaderScreen`'s content seamlessly updates to display the text of "ማቴዎስ 2". The `AppBar` title also instantly changes to `"ማቴዎስ 2"`.
5.  **State Save:** In the background, the app automatically saves his new location (Book 40, Chapter 2) as his last-read position.
6.  **Return Later:** If he closes the app now and re-opens it, the "Continue Reading" card on the `HomeScreen` will show "ማቴዎስ 2," allowing him to jump back in with a single tap.

---

### 3.2 Search (FTS): Features & User Flow

**Core Features:**

*   **High-Performance Search:** Leverages a pre-built **SQLite FTS5 virtual table** (`verse_search`) for instantaneous full-text search across the entire Bible, even on low-spec devices.
*   **Dedicated Search Interface:** Search is handled in a clean, full-screen UI (`SearchScreen`) that slides in from the right, focusing the user entirely on the search task.
*   **Live/Instant Results:** The UI updates with search results in real-time as the user types, using `Riverpod` providers to handle the asynchronous search queries efficiently.
*   **Clear Results Display:** Each search result item clearly shows the verse reference (e.g., "John 3:16") and the verse text, with the matching search term **bolded or highlighted** for quick identification.
*   **Recent Searches:** The `SearchScreen` displays a list of the user's recent search queries upon opening, allowing for quick re-execution of common searches.

**User Flow: "Finding a Specific Verse" (Persona: Meron)**

1.  **Initiate Search:** From the `ReaderScreen`, Meron taps the Search icon (stylized magnifying glass 🔍) in the `AppBar`.
2.  **Enter Search UI:** The `SearchScreen` slides in from the right. The keyboard immediately appears, and the cursor is focused in the search input field. A list of her "Recent Searches" is visible below the bar.
3.  **Type Query:** Meron starts typing "love one another". As she types, the "Recent Searches" list disappears and is replaced by a live list of verses containing those words.
4.  **Review Results:** The results list populates instantly. She sees entries like:
    *   **John 13:34** - "A new command I give you: **Love one another**..."
    *   **1 John 4:7** - "Dear friends, let us **love one another**, for love comes from God..."
5.  **Navigate to Verse:** She taps the "John 13:34" result item.
6.  **Contextual Arrival:** The `SearchScreen` slides away, and she is instantly taken to the `ReaderScreen`. The view automatically scrolls down to John, Chapter 13, and **verse 34 is briefly highlighted or animated** to visually confirm she has landed in the correct spot.

---

### 3.3 Study Tools (Highlights & Notes): Features & User Flow

**Core Features:**

*   **Contextual Action Toolbar (CAB):** A single-tap on a verse brings up a non-intrusive, floating toolbar with all available study actions (Highlight colors, Add Note, Copy, Share). This keeps the reading UI clean by default.
*   **Multi-Color Highlighting:** A palette of 12 distinct colors is available from the CAB. Highlights are saved instantly and persistently to the local **Drift (SQLite) database**.
*   **Focused Note-Taking:** The note editor is presented in a **`ModalBottomSheet`**, allowing the user to type their reflections while still seeing the main `ReaderScreen` in the background. Notes are saved to the database.
*   **Visual Indicators:** A subtle icon (e.g., speech bubble 💬) appears next to the verse number of any verse that has a note, making annotations easily discoverable without cluttering the text. Highlighted verses are visually distinct via their background color.

**User Flow: "Highlighting a Verse and Adding a Note" (Persona: Selam)**

1.  **Identify Verse:** While reading, Selam is moved by Luke 24:16. She wants to highlight it and add a note.
2.  **Initiate Action:** She **single-taps anywhere on the text of verse 16**.
3.  **CAB Appears:** The verse background changes to a neutral selection tint, and the **Floating Action Toolbar** smoothly appears above the bottom navigation bar.
4.  **Apply Highlight:** She sees the color swatches in the toolbar. She taps the **yellow swatch**.
5.  **Instant Feedback:** The background of verse 16 instantly changes to yellow. The selection tint and the CAB disappear. The highlight is now saved.
6.  **Re-select to Add Note:** She **single-taps the now-yellow verse 16 again**.
7.  **CAB Reappears:** The Verse Action Toolbar appears again.
8.  **Enter Note Editor:** This time, she taps the "Add Note" icon (e.g., 📝).
9.  **Compose Note:** A **`ModalBottomSheet` slides up**. It displays "Luke 24:16" at the top for context. She types her reflection into the text field: "A reminder that spiritual blindness can be a real barrier."
10. **Save Note:** She taps the "Save" button within the bottom sheet.
11. **Final Feedback:** The bottom sheet slides down and dismisses. A "Note Saved!" toast message appears briefly. A small note icon (💬) now **persistently appears next to the verse number "16"** on the `ReaderScreen`, indicating that her annotation is saved and viewable.

## 4. UI/UX Aesthetic Rules

*   **Theme:** "Digital & Devotional"
*   **Color Palette:** *(To be defined)*
*   **Typography:**
    *   Bible Text: Abyssinica SIL
    *   UI Elements: Noto Sans Ethiopic

## 5. Data Sources

*   **Initial Database:** `amharic_1962.db` (Amharic 1962 Translation)
*   **Future Databases:** `NASV'01.SQLite3` (NASV Translation), etc.
