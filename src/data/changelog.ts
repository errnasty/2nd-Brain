/**
 * User-facing changelog — the single source of truth the app reads to show the
 * "What's New" modal. Entries are newest-first; `id` is a sortable date string.
 *
 * AGENTS/DEVELOPERS: before committing a user-facing change (a new feature, a
 * visible behavior/UX change, or a notable fix), PREPEND an entry here in plain
 * language — no file paths, no code. `LATEST_CHANGELOG_ID` drives the per-user
 * "unseen" watermark, so a new top entry is what users get notified about.
 * Purely internal work (refactors, tests, infra, deps) can be skipped.
 */

export type ChangelogTag = "feature" | "improvement" | "fix";

export type ChangelogEntry = {
  /** Sortable, unique id. Use the date the change shipped: "YYYY-MM-DD". */
  id: string;
  /** Human display date, e.g. "July 13, 2026". */
  date: string;
  /** Short user-facing headline. */
  title: string;
  tag: ChangelogTag;
  /** One or two plain-language sentences. No code or file references. */
  summary: string;
  /** Optional finer-grained bullets. */
  items?: string[];
};

export const CHANGELOG: ChangelogEntry[] = [
  {
    id: "2026-12-13",
    date: "December 13, 2026",
    title: "Second Brain is now Doppelgänger",
    tag: "improvement",
    summary:
      "The app has a new name and a new home for your data. Your notes, feeds, flashcards and settings come with you unchanged; body and money tabs arrive in later updates.",
    items: [
      "Only invited accounts can sign in.",
      "Your library now lives on the same server as your health data, ready for the new tabs.",
    ],
  },
  {
    id: "2026-09-19",
    date: "September 19, 2026",
    title: "Semantic search keeps a rolling month, and stops growing forever",
    tag: "improvement",
    summary:
      "Every article the app had ever seen kept a search vector for good, and that was the largest thing in the database. Articles now keep theirs for a month, and keep it permanently the moment you star, save, open or file them.",
    items: [
      "Nothing about your articles changes — they stay in your feeds with their titles and text, and searching by word still finds every one of them.",
      "What an expired article loses is its place in meaning-based search and in the Related panel. Star it, save it for later, open it, or add it to your Directory and it comes back on the next refresh.",
      "Ask is untouched: it only ever searched things you had saved to your Directory, and those keep their vectors forever. The Daily Brief is untouched too.",
      "Meaning-based search results are now exact rather than approximate, so the closest match really is the closest one. On a big library a search takes a few tens of milliseconds longer.",
    ],
  },
  {
    id: "2026-09-16-d",
    date: "September 16, 2026",
    title: "Sign-in links can only ever send you back into the app",
    tag: "fix",
    summary:
      "The address you land on after signing in was taken from the link you clicked without being checked. A carefully written link could have sent you to another site straight after a successful sign-in. It is now restricted to pages inside the app.",
  },
  {
    id: "2026-09-16-c",
    date: "September 16, 2026",
    title: "Feeds that only ever showed one article now show all of them",
    tag: "fix",
    summary:
      "Some feeds leave the hidden id field on their items blank. We were treating that blank as a real id, so every article in such a feed looked like the same article and only the first one was ever kept. Those feeds now import properly.",
    items: [
      "Articles from affected feeds will appear on the next sync.",
      "Items with a blank headline now read \"Untitled\" instead of showing as an empty row, and a feed with no name of its own falls back to its website address.",
    ],
  },
  {
    id: "2026-09-16-b",
    date: "September 16, 2026",
    title: "Old read articles are actually cleared out now",
    tag: "fix",
    summary:
      "Feeds were meant to clear out articles you had already read and left alone. That clean-up silently failed every time it ran, so nothing was ever removed and libraries grew without limit. It works now, and keeps a rolling month of read articles.",
    items: [
      "Articles you starred, put in Read Later, or saved to your Directory are kept no matter how old they are. Unread articles are never removed at any age.",
      "Your XP, level, streak, stat block, achievements and Study figures are unaffected by the clean-up — they are counted as you earn them, not recounted from articles later. Feed quality scores now measure the same month that is kept, so clearing out old articles cannot change them either.",
      "On the desktop app, the indexes that keep Feeds and the Directory quick were not being created at all, so both got slower as your library grew. They are created properly now.",
    ],
  },
  {
    id: "2026-09-16-a",
    date: "September 16, 2026",
    title: "Ask follows the connections you made",
    tag: "fix",
    summary:
      "Ask was supposed to follow your own links, tags and folders out from whatever it found, so it could reach a note that never uses your words but sits next to three that do. That step silently did nothing. It works now.",
    items: [
      "Asking a question now pulls in items connected to the ones it found — linked from a note, filed under the same tag, or sitting in the same folder — and tells you which connection it followed.",
      "Searching your library for several words at once no longer quietly skips the plain word-match pass, so short and unusual phrasings find more.",
    ],
  },
  {
    id: "2026-09-16",
    date: "September 16, 2026",
    title: "Your library takes up less than half the storage",
    tag: "improvement",
    summary:
      "The same library now fits in a fraction of the space it did before, so a big collection of feeds and saved reading stops bumping into storage limits. Nothing was removed, and search and Ask work exactly as before.",
    items: [
      "The index behind semantic search — the thing that finds related reading and answers questions about your library — was by far the biggest thing stored. It is now roughly a third of its former size, with no change to the results you get.",
      "A copy of every article's title and opening lines was being kept a second time, purely as leftovers. It is gone.",
      "Two indexes on your articles that could never be picked over the ones next to them have been removed, which also makes syncing feeds a little lighter.",
    ],
  },
  {
    id: "2026-08-31-d",
    date: "August 31, 2026",
    title: "Folders full of books open on the shelf, and open faster",
    tag: "improvement",
    summary:
      "A folder that is mostly books now opens as a shelf of covers instead of a list of titles, book folders load noticeably quicker however many books you add, and uploads show a real progress bar.",
    items: [
      "A folder that is mostly books opens on the shelf. Walk into a folder of notes and you get the list back. Pick a view yourself and it stays picked.",
      "Uploading a book now shows how far along it is, not just a spinner — the bar fills as the file goes up, then says it is processing while the book is unpacked. It sits in the strip at the top of the app, so you can carry on working or leave the page.",
      "Book folders open faster, and stay fast as the library grows. Opening a book is quicker too.",
      "Books with no cover art no longer make the app go looking for one.",
      "Books on the board now show their author instead of the first stray lines of a title page.",
    ],
  },
  {
    id: "2026-08-31-c",
    date: "August 31, 2026",
    title: "See where a sort put everything, and stop losing your page",
    tag: "improvement",
    summary:
      "After a sort you can now see exactly which items went into which folder, and put it all back from there. And tapping the middle of a book to check your progress no longer skips you forward a page.",
    items: [
      "“See what moved” after any sort — both sorting unsorted items and reorganising everything — listing every item that moved, which folder it landed in and where it came from, plus anything left where it was and any empty folders cleared out. Undo is in that same window, so you can look before deciding.",
      "It’s on the notification when a sort finishes, and stays available in the sort window afterwards, because the notification is long gone by the time you’ve opened two folders and started wondering.",
      "Fixed: tapping the middle of a book to bring the bars back was nudging you forward a page. The bars now sit over the page instead of squeezing it, so showing them never re-flows the text under you.",
    ],
  },
  {
    id: "2026-08-31-b",
    date: "August 31, 2026",
    title: "A quieter page, and a reader that knows where you are",
    tag: "improvement",
    summary:
      "The bars around a book now get out of the way while you read, the contents list ticks off the chapters you have finished, and the footer tells you how long is left in this one. Plus typeface, line spacing and margins.",
    items: [
      "The top and bottom bars get out of the way while you read, and come back when you move the mouse or tap the middle of the page — on a phone that hands the book most of the screen back.",
      "The contents list ticks the chapters you have actually finished, so it reads as a map of where you have been rather than a flat list.",
      "“About 12 min left” in the footer, for this chapter rather than the whole book — the number you actually want at eleven at night.",
      "Typeface (serif or sans), line spacing and margins, in the reading settings. These three follow you to every book; type size and page colour still belong to the book you set them on.",
      "Reopening a book says where it is picking up, instead of dropping you mid-paragraph with no idea where you are.",
      "The very first book you open shows, once, where to tap to turn the page and where the menus are.",
      "Closing a book takes you back to the folder you opened it from, not to the top of your Directory.",
    ],
  },
  {
    id: "2026-08-31-a",
    date: "August 31, 2026",
    title: "Chapters pay as you read, and any passage can explain itself",
    tag: "feature",
    summary:
      "Reaching the end of a chapter now earns XP, so a book rewards the evenings that read it rather than only the day you finish. And selecting any passage lets you ask what it means, answered from the book itself.",
    items: [
      "Finish a chapter and you get 12 XP, shown briefly above the progress bar rather than as a toast over what you are reading. Each chapter pays once, only once you reach the end of it, and front matter shorter than a few hundred words does not count. A new badge for 100 chapters.",
      "Select a passage and press the sparkle: the reader explains it in a panel beside the page — who that person was, what the term means, what the sentence is actually saying. You can ask a follow-up about the same passage.",
      "The explanation only ever draws on the chapter you are in and the ones before it, so it cannot spoil a book for you even with the spoiler setting off. It uses earlier parts of the book itself, which is how a character introduced three hundred pages ago gets recognised.",
    ],
  },
  {
    id: "2026-08-31",
    date: "August 31, 2026",
    title: "Finishing a book pays properly, and sorting runs in the background",
    tag: "feature",
    summary:
      "A finished book is now the biggest single XP award in the app, scaled by how long the book actually was. Sorting your Directory moved into the background, learned to build folders from scratch, and can now be undone.",
    items: [
      "Mark a book read and you get hundreds of XP — a short book pays 120, a long one up to 600 — credited to the skill that book belongs to, with three new badges for your first, fifth and twenty-fifth book. It pays once per book, so putting one back on the pile and finishing it again is not a way to farm it.",
      "Sorting now runs in the background: start it, close the dialog, and carry on. A progress strip at the top of the app counts items as they are filed, it survives changing page or reloading, and a summary lands when it is done.",
      "Sorting builds folders when there are none. A brand-new library with nothing in it but loose items now gets a structure proposed for it, instead of being told there was nothing to suggest.",
      "New: sort the whole Directory, not just the loose items. It rethinks the structure across everything you have, re-files items that were already in folders, and optionally clears out folders left holding nothing.",
      "Undo. Every sort records where each item came from, so one press puts the whole thing back — folders it removed included. The undo is on the finish notification and stays available in the sort dialog afterwards.",
    ],
  },
  {
    id: "2026-08-30-c",
    date: "August 30, 2026",
    title: "Mark up a book, search it, and see your library",
    tag: "feature",
    summary:
      "Highlights and margin notes that leave the book as a real note, a search across the whole book that lands on the page, and a shelf of your library by cover.",
    items: [
      "Select any passage to highlight it in one of four colours, and add a note to it. Tap a highlight to recolour it, write on it, or remove it.",
      "Highlights do not stay stuck in the reader: one press writes every one of them into an ordinary note in your Directory, grouped by chapter with your own notes underneath and a link back to the book — so they are searchable, linkable, and answerable by Ask like anything else.",
      "Search the whole book from the reader. A result opens the chapter and turns to the page the phrase is actually on.",
      "A shelf view for the Directory: your books as covers, with how far through each one you are, and a tick on the ones you have finished.",
      "Turn the last page and the reader asks whether you have finished, instead of leaving you to find the setting.",
    ],
  },
  {
    id: "2026-08-30-b",
    date: "August 30, 2026",
    title: "A proper contents list, and a two-page spread",
    tag: "improvement",
    summary:
      "The reader now uses the book’s own table of contents instead of a list of its files, reads as two pages side by side on a wide screen, and lets you mark a book read when you finish it.",
    items: [
      "Contents: what the author called the contents, in their order and their nesting — not a list of the book’s internal files with the cover page numbered as Chapter 1. Entries that point partway into a chapter now land where they point.",
      "On a wide screen a book opens as two pages side by side, with the text held to a readable width instead of running the whole way across the window.",
      "Mark a book read when you finish it, from the book’s page or from the reader. Finished books show it on the shelf.",
      "Books on the shelf lead with a larger cover, and show only what you need before opening one: cover, title and tags.",
    ],
  },
  {
    id: "2026-08-30",
    date: "August 30, 2026",
    title: "Read ePubs as books",
    tag: "feature",
    summary:
      "An ePub used to arrive as one long wall of text with the book itself thrown away. Now it opens in a proper reader: real pages you turn, a contents list, your place kept, and the cover on the shelf.",
    items: [
      "Turn pages: arrow keys, a swipe, or a tap near either edge. Where you stopped is remembered and is still right after you change the type size, rotate the phone, or pick the book up on another device — it remembers the words you were on, not the page number.",
      "Find your way: the book’s own contents list, a progress bar, and a page count. Footnote and cross-reference links inside the book work, and take you to the right chapter.",
      "Read how you like: seven type sizes, and a page that can follow the app, or be paper, or be night.",
      "Ask about the book: everything you already had for documents — Ask, Distill, flashcards, Rabbithole — works on a book. If you are reading fiction, one switch keeps the assistant to the chapters you have actually reached, so a question cannot spoil the ending.",
      "Bigger books are welcome: ePubs can now be up to 50MB, because only the chapter you are reading is ever sent to you. Books with their own fixed page designs, like comics, scroll instead of paginating. A book locked with DRM says so plainly rather than failing.",
    ],
  },
  {
    id: "2026-08-29",
    date: "August 29, 2026",
    title: "Notes that read like notes",
    tag: "feature",
    summary:
      "Writing a note used to mean typing into a plain box, and reading one meant reading it at newspaper size. Both have been rebuilt on every screen: the editor now formats as you type, notes are set at a scale meant for headings, bullets and code rather than long-form articles, and on a phone the tools sit where your thumb already is.",
    items: [
      "Formatting as you write: bold, italic and headings show their real shape instead of their asterisks and hashes. Put the cursor on a line and the raw Markdown comes back, so nothing is ever hidden from you.",
      "Shortcuts that work: Cmd/Ctrl+B for bold, +I for italic, +K to turn a selection into a link, +E for code. Enter carries on a list, a numbered list, a quote or a checklist; Tab and Shift+Tab indent inside one.",
      "Linking without remembering: type [[ and pick from your own titles. A link to a note you have not written yet is now a button that writes it and takes you there.",
      "An outline for long notes: your headings become a jump list, following along as you scroll, with a live word count and reading time. It sits beside wide notes and behind a button on narrower screens.",
      "Checkboxes you can tick: a checklist in a note is now clickable where you read it, and the title stays with you in the bar once you scroll past it.",
      "On a phone: a formatting strip rides just above the keyboard — headings, bold, lists, checklists, quotes, code, links and undo — so none of it depends on a keyboard shortcut you cannot press. Done takes you back to reading.",
      "Also on a phone: switching between writing and reading is a button under your thumb rather than a reach to the top corner, titles and spacing are sized for the screen, and what a note links back from is tucked away until you ask for it.",
    ],
  },
  {
    id: "2026-08-24-b",
    date: "August 24, 2026",
    title: "Tap any number in the brief",
    tag: "feature",
    summary:
      "The bracketed numbers in your brief now open a small card: why that story is in front of you, a button to keep the brief on it until it stops running, and a way to say it was filed under the wrong desk. That is the only new thing to learn — everything else in this update either happens on its own or turns up where you were already looking.",
    items: [
      "Why it's here: which desk claimed the story, how many of your feeds carried it, and where it ranked today. No waiting — the brief already knew all of it.",
      "Keep me on this: follows one story rather than a whole desk, so it stays in your brief even on a quiet day. It lets go by itself once the story stops running, so there is no list to tidy up.",
      "Wrong desk: that desk stops claiming the story straight away. And when a few corrections turn out to be about the same subject, the Desks menu offers to give it a desk of its own — as it does when you keep saving articles about something no desk covers.",
      "New in the brief: a short Threads section when several stories on different desks turn out to be circling the same thing — the connection a desk-by-desk brief can't otherwise make. It says so plainly when there isn't one.",
      "Quietly, in the background: feeds you actually read now count for more when the brief works out which stories matter, and each section is checked against its own sources after it lands. You'll only hear about that check if something doesn't hold up.",
    ],
  },
  {
    id: "2026-08-24-a",
    date: "August 24, 2026",
    title: "Tell the brief how you want to be written to",
    tag: "improvement",
    summary:
      "Customizing the brief used to mean replacing it: your prompt, one pass, and none of the desks, depth, clustering or repeat-removal the brief has learned since. Now you write standing instructions instead — voice, emphasis, what to leave out — and they apply to every part of the brief while everything else keeps working.",
    items: [
      'Open Instructions on Today and write one per line: "Write in British English", "always give me the second-order effect", "skip anything that is a product launch". There are one-tap examples to start from.',
      "They apply to the lead, every desk and the quick-clear list at once — and they change how the brief is written, never which stories it covers or where a citation points.",
      "Instructions are saved to your account rather than the browser, so they follow you to your phone. The old custom prompt never did.",
      "If you had written a custom prompt, it is waiting for you in the Instructions panel — nothing was thrown away — with the option to reuse it or discard it.",
    ],
  },
  {
    id: "2026-08-24",
    date: "August 24, 2026",
    title: "Add your own desks, and a brief that stops repeating itself",
    tag: "feature",
    summary:
      "You can now add desks of your own — Singapore, semiconductors, one company, whatever you actually follow — and each gets its own section written up under its own name. The brief also reads a much wider slice of your unread queue, and no longer covers the same story twice.",
    items: [
      "Add a desk from the Desks menu on Today: give it a name and the terms that belong to it. Your desks claim their articles ahead of the built-in ones, so a Singapore story is filed under Singapore rather than World Affairs.",
      "Anything the lead covers is now left out of the desks below it, and the freed space goes to a story you would not otherwise have been told about.",
      "The quick-clear list only offers what nothing else in the brief covered, so it stops handing back articles you have just read about.",
      "Every telling of one story now lands on a single desk, instead of the same event being written up twice under two headings.",
      "The brief now considers several hundred unread articles rather than at most 120, choosing the strongest stories from across all of them — and it says what it was built from at the end.",
    ],
  },
  {
    id: "2026-08-22-b",
    date: "August 22, 2026",
    title: "Reader settings open again, and Ask reads better on a phone",
    tag: "fix",
    summary:
      "The T button in the article reader now opens its font, size, and theme panel — on a phone it was opening into a hidden strip and looked broken. Ask's answers also had the long-form reading size applied to them, which was far too large on a narrow screen; they now use a size meant for reading in a chat column.",
  },
  {
    id: "2026-08-22-a",
    date: "August 22, 2026",
    title: "Ask now follows the connections between your notes",
    tag: "improvement",
    summary:
      "Ask used to judge every item on its own wording, so a note you had deliberately linked, tagged, or filed alongside a match could still be missed. It now follows those connections outward from what it finds and pulls in the strongly connected neighbours.",
    items: [
      "Sources reached this way are marked \"linked\" and say how they connect, instead of showing a match percentage they never earned.",
      "A loose connection only counts when something else backs it up — a second kind of link, or a second matching item — so related material surfaces without dragging in everything that happens to share a busy tag.",
    ],
  },
  {
    id: "2026-08-22",
    date: "August 22, 2026",
    title: "Background updates are running again",
    tag: "fix",
    summary:
      "Since the move to the new host, the scheduled jobs were being bounced to the login page instead of being let through, so feeds, trending scores, and Ask's memory of new material only updated when you did it by hand. They run on their own again.",
    items: [
      "Ask now picks up newly added articles and documents without a manual Refresh memory.",
      "Connecting to your library from an outside app works again for the same reason.",
    ],
  },
  {
    id: "2026-08-21-e",
    date: "August 21, 2026",
    title: "Write your answer, and have it checked",
    tag: "feature",
    summary:
      "Open-ended quiz questions now have a box to write your answer in before you reveal the real one, and a Check my answer button that says whether it holds up and what it missed. You still decide the final grade — the check only suggests one.",
    items: [
      "Both are optional: skip the box and the quiz behaves exactly as before.",
      "Quizzes and flashcards now read far more of each document, so questions stop clustering on the opening pages.",
      "Flashcards are written by the stronger model, and a run that produces the same card twice now keeps one.",
      "A quiz that comes up short says how many questions weren't usable, instead of just handing you fewer than you asked for.",
      "Follow-up questions in Ask are understood more reliably, and answers are ranked against better sources.",
    ],
  },
  {
    id: "2026-08-21-d",
    date: "August 21, 2026",
    title: "Quizzes were sometimes marking the wrong answer correct",
    tag: "fix",
    summary:
      "A quiz question could be graded against the wrong option, so a correct answer came back marked wrong. Questions where the answer was never actually stated are now left out rather than silently defaulting to the first option.",
    items: [
      "Flashcards now read the whole document instead of roughly the first two pages, so cards cover more than the introduction.",
      "A card-making run that produced slightly too many cards used to return none at all. It now just keeps the ones you asked for.",
      "Asking a question on a library that has never been indexed now waits for the one-off indexing to finish, and tells you it's happening, instead of quietly answering with nothing to go on.",
    ],
  },
  {
    id: "2026-08-21-c",
    date: "August 21, 2026",
    title: "Duplicate articles actually collapse now",
    tag: "improvement",
    summary:
      "Hiding duplicates only ever caught headlines that matched character for character, which almost never happens. It now also recognises the same link shared by two feeds and the same headline wearing two different outlet names.",
    items: [
      "\"Quake hits Japan - Reuters\" and \"Quake hits Japan | NHK\" are one row, not two.",
      "The same article carried by two feeds with different tracking links collapses together.",
      "A headline that's another one plus a trailing clause is recognised as the same story.",
      "Long source names no longer push the buttons off the top of the reader on a phone.",
      "Rabbitholes can be deleted from the list — the document itself stays in your Directory.",
    ],
  },
  {
    id: "2026-08-21-b",
    date: "August 21, 2026",
    title: "Trending finally shows the day's actual news",
    tag: "improvement",
    summary:
      "Trending was surfacing mundane articles over the stories that mattered. An article from a single source that happened to mention a widely-talked-about word could outrank a story three of your outlets had independently run. Coverage across your feeds now counts for far more than keyword coincidence.",
    items: [
      "A story several of your sources agree on now clearly beats a lone article using popular words.",
      "Outside signals still help — but only to lift stories your own feeds have actually corroborated.",
      "Scoring reads twice as much of your recent library, so a story no longer looks like a one-off just because its earlier coverage fell outside what was checked.",
      "Every feed and every story now gets scored on each run, instead of the run stopping after a few seconds.",
    ],
  },
  {
    id: "2026-08-21-a",
    date: "August 21, 2026",
    title: "More detail everywhere, and bigger uploads",
    tag: "improvement",
    summary:
      "A lot of the app was quietly holding back to fit a ten-second limit that no longer exists. The brief, quizzes and study plans were being cut short or written by a faster, weaker model to beat the clock.",
    items: [
      "The Daily Brief writes noticeably more in every section.",
      "Quizzes and study plans now use the stronger model and the full length the desktop app always had — plans are detailed instead of deliberately brief.",
      "Uploads go up to 20MB on the web, matching desktop, instead of stopping at 4.5MB.",
      "Translating an article usually takes one pass now rather than five or six, so it finishes much sooner.",
      "Feeds finish a full sync in a single run, so the tail of a long feed list is no longer perpetually stale.",
      "Removed the pixel view and pixel character from Study.",
    ],
  },
  {
    id: "2026-08-05-b",
    date: "August 5, 2026",
    title: "The Directory stops falling over",
    tag: "fix",
    summary:
      "A long session in the Directory could end with \"Something went wrong\" and the whole view gone. The most likely cause was a list row losing the item behind it — usually just after deleting or filtering — which took the entire page down instead of the one row. Several quieter faults went with it.",
    items: [
      "Deleting, filtering and grouping no longer risk crashing the list in either the Directory or Feeds.",
      "If the app updates while you have a tab open, you now get \"A new version is available\" and a reload that actually fixes it, instead of a Try again button that never works.",
      "Scrolling to the end of a long library tells you when it can't fetch more, rather than quietly stopping.",
      "Opening an item with a bad connection says so instead of showing a blank panel.",
      "Folders that somehow ended up inside each other no longer disappear from the sidebar or hang the page when opened.",
    ],
  },
  {
    id: "2026-08-05-a",
    date: "August 5, 2026",
    title: "Your reading progress stays put",
    tag: "fix",
    summary:
      "Leaving the Today tab and coming back used to blank the reading progress bar and the XP line, as though the morning's reading hadn't counted. It had — the brief was just being redrawn as one block with no desks in it. Your progress, XP and streak now come back exactly as you left them.",
    items: [
      "Sections you haven't got to yet are still live: you can finish the brief later in the day and the rest of the XP lands normally.",
      "\"Outside your feeds\" links work after a revisit too, instead of going flat.",
    ],
  },
  {
    id: "2026-08-04-b",
    date: "August 4, 2026",
    title: "A brief that remembers, and feeds that group",
    tag: "feature",
    summary:
      "Your Daily Brief now knows what it told you yesterday and what you have already read today, so it opens with what changed instead of starting every story from scratch. Feeds groups the same story into one row and tells you why it ranked where it did.",
    items: [
      "Stories carried over from a previous brief are marked as such — you get the development, not the background again.",
      "Anything you have already read today is handed to the brief as context, so it stops re-telling you things you know.",
      "Thumbs up or down on any section. More of that desk tomorrow, less of the other one — and the effect fades over a few weeks, so an off day doesn't follow you around.",
      "The depth picker is now a reading time: pick how many minutes you have, not how deep you'd like it to go.",
      "\"Group by story\" in Feeds collapses every telling of a story into one row you can expand, and reading it marks the whole story read.",
      "Feed rows say why something is trending — \"9 outlets in 2h\" rather than a bare count — and stay quiet on ordinary articles.",
    ],
  },
  {
    id: "2026-08-04-a",
    date: "August 4, 2026",
    title: "Trending now means today",
    tag: "improvement",
    summary:
      "Trending used to rank two days of news at once, so yesterday's big story could still be sitting at the top of your feeds this morning. It now covers the day, and your Daily Brief is built from that same day — it opens with the stories breaking now, not the ones that broke last night.",
    items: [
      "A story that carried over from yesterday keeps the credit for every outlet that covered it, but it's today's write-up that gets ranked, not last night's first take.",
      "Older articles stay exactly where they were in your feeds, still showing how many outlets carried them — they just no longer compete with today's news.",
      "\"Outside your feeds\" now only offers stories from the last day, as it always said it did.",
    ],
  },
  {
    id: "2026-08-02-a",
    date: "August 2, 2026",
    title: "Your character sheet",
    tag: "feature",
    summary:
      "The Study hub now has a character: a sigil that is uniquely yours, a five-stat block worked out from how you actually study, and a title that describes your habits rather than your total. There is a pixel-art view if you want it, and a switch back to the normal look if you don't.",
    items: [
      "Five stats — Intellect, Memory, Grit, Precision and Craft — each derived from what you've genuinely done. Nothing is allocated or bought.",
      "Your title changes with your strongest stat and your level: a Rememberer becomes a Mnemonist, then an Archivist.",
      "Your sigil's shape never changes — it's yours. Only its colours shift as you climb the ranks.",
      "Pixel view is off by default and switches on from the character panel; both views show exactly the same numbers.",
    ],
  },
  {
    id: "2026-08-01-k",
    date: "August 1, 2026",
    title: "Brief XP shows up, quizzes reach your chosen length, folders open faster",
    tag: "fix",
    summary:
      "Three fixes to things that were quietly not working: XP from the Daily Brief, quizzes coming back shorter than your setting, and the first visit to a Directory folder being slow.",
    items: [
      "XP earned reading the brief was saved correctly, but the Study hub kept showing its cached total — so the XP looked lost the moment you left the brief. It now updates on its own.",
      'A quiz set to 10 questions could come back with 7: one batch producing nothing was treated as the whole quiz being finished. It now tries again, and if it genuinely falls short it says "7 of 10" instead of just "7".',
      "Directory list previews are stored rather than rebuilt on every load, which is what made the first visit to a folder slow while later visits felt fine.",
    ],
  },
  {
    id: "2026-08-01-j",
    date: "August 1, 2026",
    title: "See quizzes and flashcards being made",
    tag: "improvement",
    summary:
      "A status strip now appears at the top of the app while a quiz or a set of flashcards is being generated, and stays there until the work is done — including when you move to another page.",
    items: [
      "Quizzes show a live count as questions arrive, so you can tell progress from a stall.",
      "It no longer matters that the menu or dialog you started from has closed — the progress is not tied to that button.",
    ],
  },
  {
    id: "2026-08-01-i",
    date: "August 1, 2026",
    title: "Quizzes build a few questions at a time",
    tag: "fix",
    summary:
      "Making a quiz often failed with \"an unexpected response was received from the server\". It was writing every question in one go and running out of time on the server before it finished — so you got nothing, however good the source was.",
    items: [
      "Questions are now written in small batches, one request each, with a live count as they arrive.",
      "The quiz is saved and openable from the first few questions onward, so a hiccup part-way through gives you a shorter quiz instead of no quiz.",
    ],
  },
  {
    id: "2026-08-01-h",
    date: "August 1, 2026",
    title: "No more blank screens on mobile, and faster folders",
    tag: "fix",
    summary:
      "On a phone, opening a folder or tapping an article could show a completely empty page until you reloaded. The page was loading the whole time — the loading placeholder was only ever set up to appear on desktop, so there was nothing on screen to say so.",
    items: [
      "Feeds, Directory and the article and item views now show a loading state on every screen size.",
      "Opening a busy folder is much faster: the list is sorted by Trending by default, but the database had no matching index, so a folder with thousands of unread articles was re-sorted from scratch every time you opened it.",
      "Simplifying an article no longer replaces it with a message from the AI asking for the content. Sections with nothing to rewrite are now left alone, and a reply that isn't a rewrite is discarded in favour of the original text.",
    ],
  },
  {
    id: "2026-08-01-g",
    date: "August 1, 2026",
    title: "AI usage is now counted everywhere",
    tag: "improvement",
    summary:
      "The AI usage figure in Settings only counted Ask and the Daily Brief. Everything else — flashcards, quizzes, tagging, study plans, ThinkTank, summarising and more — ran without being counted, so the number was well under what you were actually using.",
    items: [
      "Usage from every AI feature is now included, so the meter reflects real consumption.",
      "If you set a daily token limit, it now applies across the whole app rather than just a couple of places.",
      "Free-tier models are still not counted, since they cost nothing.",
    ],
  },
  {
    id: "2026-08-01-f",
    date: "August 1, 2026",
    title: "Daily Brief works on every model in the picker",
    tag: "fix",
    summary:
      "Sections of today's brief could come back blank — sometimes the whole brief — when you picked a model that thinks before it answers, like DeepSeek V4. Those models were using up the brief's whole length budget on thinking you never saw, leaving nothing for the write-up.",
    items: [
      "The brief now asks such models to skip the thinking step, and leaves room for it when they do it anyway.",
      "If a section still comes back empty, it is retried once automatically with more room before anything is reported as failed.",
      "Stray internal 'thinking' text no longer leaks into a section in place of the actual brief.",
      "When a section genuinely can't be written, the message now tells you that switching models in Settings is an option.",
    ],
  },
  {
    id: "2026-08-01-e",
    date: "August 1, 2026",
    title: "Quiz length setting is honored again",
    tag: "fix",
    summary:
      "On most setups the quiz generator silently stopped after 4 questions no matter how many you set in Settings. The generation time-budget was too tight and cut off after the first batch — it now runs long enough to actually deliver the question count you chose.",
  },
  {
    id: "2026-08-01-d",
    date: "August 1, 2026",
    title: "Quiz multiple-choice options are always distinct",
    tag: "fix",
    summary:
      "On fast/budget models, a multiple-choice question could come back with the same option repeated four times. The app now rejects and re-asks for genuinely different choices, and the generator is instructed to write four distinct, plausible options.",
  },
  {
    id: "2026-08-01-c",
    date: "August 1, 2026",
    title: "Every AI feature can now generate on any model",
    tag: "fix",
    summary:
      "On fast or budget models the app sometimes failed to generate things — quizzes, flashcards, tags, study plans, decks — with a “could not parse the response” error, because those models format their JSON slightly differently. Every AI-powered feature now retries in a more forgiving mode, so the budget model still produces results.",
  },
  {
    id: "2026-08-01-b",
    date: "August 1, 2026",
    title: "Fresh AI models, including DeepSeek V4 Flash",
    tag: "improvement",
    summary:
      "The built-in AI model list is updated to today's best-value options, headlined by DeepSeek V4 Flash — fast, cheap, and reliable at powering features like quiz generation. It's now the default for background AI work and available to pick in Settings.",
  },
  {
    id: "2026-08-01-a",
    date: "August 1, 2026",
    title: "Quiz generation is more reliable on every AI model",
    tag: "fix",
    summary:
      "Generating a quiz could fail with “could not parse the response” when your AI model returned the questions in a slightly non-standard format. The app now retries in a more forgiving mode and accepts the model's answer however it's wrapped, so a picky model still produces a quiz instead of an error.",
  },
  {
    id: "2026-07-31-h",
    date: "July 31, 2026",
    title: "Code blocks are syntax-highlighted",
    tag: "improvement",
    summary:
      "Code in your notes and documents is now coloured the way it would be in VS Code — keywords, strings, comments and numbers each get their own colour instead of one flat block of grey text. Works in both light and dark themes.",
  },
  {
    id: "2026-07-31-g",
    date: "July 31, 2026",
    title: "Quiz generation works again",
    tag: "fix",
    summary:
      "Generating a quiz often failed with “couldn't generate a quiz from this text”, however good the text was — the request was too large to finish before the server cut it off. Quizzes are now built a few questions at a time, and if something does go wrong you'll see the actual reason instead of a generic retry message.",
  },
  {
    id: "2026-07-31-f",
    date: "July 31, 2026",
    title: "ThinkTank can explore, not just teach a course",
    tag: "feature",
    summary:
      "A new Explore mode next to decks. Give it a topic and it shows you what you probably don't know about it yet — then every card links to a few related ideas, so you can keep following your curiosity instead of finishing a syllabus.",
    items: [
      "Every card is the same four parts: what it is, why it matters, a real-world example, and where to go next. Two minutes each, and the shape never changes.",
      "The “you may not know” list is built from your own library and what you've already read here — and if it guesses wrong, one tap moves a concept to “you already know”.",
      "Tap “Test me” for a question or two that check the idea landed. No marking, no exam.",
      "Save anything interesting and it comes back for a two-minute refresher after a day, then a week, then a month. Nothing to configure.",
      "Cards are kept, so revisiting anything you've already explored is instant.",
    ],
  },
  {
    id: "2026-07-31-e",
    date: "July 31, 2026",
    title: "Decks now actually finish building",
    tag: "fix",
    summary:
      "Deck generation was one long request that the server cut off before it could finish, so decks could sit on “Building…” forever and every retry failed the same way. Decks are now built a few cards at a time and pick up where they left off.",
    items: [
      "You can start reading as soon as the first cards land — the rest fill in behind you.",
      "A deck that hits a problem part-way through keeps the cards it already wrote instead of throwing them away.",
      "The hub shows how many cards are written so far rather than an unchanging spinner.",
    ],
  },
  {
    id: "2026-07-31-d",
    date: "July 31, 2026",
    title: "Decks no longer get stuck saying “Building…”",
    tag: "fix",
    summary:
      "A ThinkTank deck whose build died, or which finished without producing any cards, would sit on a spinner forever — and quietly re-check the server every few seconds while it did. Those decks now say what actually happened and offer a Retry.",
  },
  {
    id: "2026-07-31-c",
    date: "July 31, 2026",
    title: "A progress bar that follows you down the brief",
    tag: "improvement",
    summary:
      "The Daily Brief now has a progress bar pinned to the top of the screen, split into one segment per desk, filling as you scroll. Each desk's segment is as wide as that desk is long, so the bar is a real map of the brief rather than an even split.",
    items: [
      "Segments turn brand-coloured once a desk has actually counted as read, so you can tell “I scrolled past this” from “this counted”.",
      "Your progress and the XP you've earned now survive leaving the page — come back to Today later and the bar is where you left it.",
      "Brief XP is now paid per article rather than per section: every article the brief covers pays into the skill of the folder it came from.",
    ],
  },
  {
    id: "2026-07-31-b",
    date: "July 31, 2026",
    title: "Reading the brief now feeds your skills",
    tag: "feature",
    summary:
      "Reading the Daily Brief earns XP, and it goes into the skills the reading was actually about. A section covering three Data Science articles and one Geopolitics article moves Data Science roughly three times as far.",
    items: [
      "XP is split across the folders the articles came from, in proportion to how much of the section each one accounted for — you'll see “+4 Data Science” under each section as you finish it.",
      "A section counts once you've genuinely spent a few seconds on it. Scrolling to the bottom earns nothing.",
      "A progress rail across the top fills as you go, and finishing the whole brief pays a bonus and starts a brief-reading streak.",
      "Two new achievements for reading 10 and 50 briefs end to end.",
    ],
  },
  {
    id: "2026-07-31-a",
    date: "July 31, 2026",
    title: "Your feeds now lead with what's actually breaking",
    tag: "feature",
    summary:
      "Feeds and Today no longer just show you the newest thing — they show you what's biggest. A story counts as trending when several of your feeds independently pick it up in a short space of time, and that's now the default order everywhere.",
    items: [
      "Trending replaces the old “Hot” sort, which only ever meant “from the last three days”. Newest and Oldest are still one tap away.",
      "When several of your feeds cover the same story, you'll see a “4 sources” badge on it — that's the signal doing the ranking, in plain sight.",
      "Today's brief now writes one item per story instead of one per article, so six papers running the same wire report becomes a single write-up citing all six — and the space that frees up goes to stories that were getting missed.",
      "Standard depth now covers five desks instead of three, and reads a wider slice of your queue.",
      "A new closing section, “Outside your feeds”, shows big stories from the wider news world that none of your subscriptions carried — your blind spots, checked against what you already have.",
    ],
  },
  {
    id: "2026-07-30",
    date: "July 30, 2026",
    title: "Today is now a real brief, written desk by desk",
    tag: "feature",
    summary:
      "Instead of naming two or three articles and lumping the rest into “4 items on AI”, Today now sorts your unread queue into desks — Geopolitics, AI, Markets, Security and more — and writes a proper section on each, citing the articles as it goes. It builds in pieces so you can read the lead while the rest is still being written.",
    items: [
      "Choose how deep to go: Concise, Standard, or Deep. Deep covers every desk in your queue, notes where your sources disagree, and ends each desk with the question today's reading doesn't settle.",
      "Follow the desks you care about — Geopolitics and AI, say — and they lead the brief and get written up first. Your choice is saved to your account, so it holds on every device.",
      "The lead now argues why each story matters rather than restating the headline, and at Deep it tells you the specific thing to watch next.",
      "Any section that fails now has its own Retry button, so one hiccup no longer costs you the whole brief.",
      "A line at the end tells you honestly what was still unread and didn't get written up, with a one-tap way to cover it.",
    ],
  },
  {
    id: "2026-07-26-b",
    date: "July 26, 2026",
    title: "Cards you get right stop coming back tomorrow",
    tag: "improvement",
    summary:
      "A card graded anything other than “Again” now always waits longer than it did last time, so answering it correctly actually buys you a break instead of seeing the same handful every morning. Points have been rebalanced to match.",
    items: [
      "“Hard” no longer means “see you tomorrow” — it now buys at least a couple of days, and the gap keeps stretching every time you get the card right.",
      "“Again” still brings the card back the next day, and still re-appears later in the same session.",
      "Quizzes are worth considerably more, and much more of it depends on your score — up to 50 points for a perfect run, since a quiz is actually marked rather than self-rated.",
      "Individual card reviews are worth slightly less, to balance that out.",
      "Reading an article pays a bit more, and starring one or sending it to read-later now earns a little too — once per article, so flicking a star on and off doesn't count.",
    ],
  },
  {
    id: "2026-07-26-a",
    date: "July 26, 2026",
    title: "Simplified articles look like articles again",
    tag: "fix",
    summary:
      "A plainer version could come back with stray asterisks around phrases instead of bold text, and occasionally with a whole paragraph sitting where the headline should be. Both are fixed, and anything already simplified will be redone properly the next time you open it.",
  },
  {
    id: "2026-07-26",
    date: "July 26, 2026",
    title: "Translate and simplify actually work now",
    tag: "fix",
    summary:
      "Both features failed on anything longer than a few paragraphs — the work couldn't finish before the server cut it off. They now rewrite an article section by section, so the text fills in as it arrives instead of failing with nothing to show.",
    items: [
      "Translation no longer goes through an AI model. It uses a proper translation engine: much faster, consistent every time, and it can't decide to summarise your article instead.",
      "The translate option now appears whenever an article might not be in your language, rather than staying hidden when it wasn't sure.",
      "If a long article only partly finishes, you keep the part that did instead of losing all of it.",
    ],
  },
  {
    id: "2026-07-25-h",
    date: "July 25, 2026",
    title: "Every page starts up lighter",
    tag: "improvement",
    summary:
      "Roughly a fifth of the code the app used to load on every single page has moved off the startup path. The offline folder cache, the ⌘K palette and quick capture now load quietly in the background instead of holding up the first paint — they still open instantly when you reach for them.",
  },
  {
    id: "2026-07-25-g",
    date: "July 25, 2026",
    title: "The Directory opens faster",
    tag: "improvement",
    summary:
      "The Directory now downloads noticeably less before it can show your library. The item reader, the board view and the dialogs are fetched the moment you actually open one, instead of on every visit.",
  },
  {
    id: "2026-07-25-f",
    date: "July 25, 2026",
    title: "Levels come faster, and milestones look the part",
    tag: "improvement",
    summary:
      "Studying now levels you up several times quicker, and every milestone you cross changes how the Study tab looks — new rank colors, glowing skill tiers, and a track showing what's next.",
    items: [
      "Levelling is roughly three to four times faster, and the high tiers are actually reachable now instead of decorative.",
      "Skills climb eight tiers from Common to Celestial; Legendary and above glow.",
      "A rank track shows the milestone you're on and the one coming up, so you always know how close you are.",
      "Keeping a streak is worth more (up to +60% XP), a run of reviews in one sitting pays a growing momentum bonus, hitting your daily goal pays a bonus on the spot, and finishing a full session pays another.",
      "Confetti and level-up messages now match the colors of the milestone you just crossed.",
    ],
  },
  {
    id: "2026-07-25-e",
    date: "July 25, 2026",
    title: "Highlight passages, and see them first on re-read",
    tag: "feature",
    summary:
      "Selecting text now offers Highlight alongside Make flashcard. Re-open the article later and the passages you marked appear above it, so a second read starts from your own first read.",
    items: [
      "Highlighting is instant and costs nothing — use it for anything worth keeping, not just study material.",
      "Highlights are saved on the device you read on.",
    ],
  },
  {
    id: "2026-07-25-d",
    date: "July 25, 2026",
    title: "“Explain this more simply”",
    tag: "feature",
    summary:
      "Any article can now be rewritten at a plainer reading level: shorter sentences, everyday words, jargon explained the first time it appears. Useful for subjects outside your field or reading in a second language.",
    items: [
      "Nothing is left out — it's a rewrite, not a summary.",
      "The original wording is always one tap away.",
      "Remembered on your device, so re-opening the article is instant.",
    ],
  },
  {
    id: "2026-07-25-c",
    date: "July 25, 2026",
    title: "See what connected your week's reading",
    tag: "feature",
    summary:
      "A new section in your brief looks at the last seven days as one body of work: the thread running through it, the recurring themes, and the places your sources contradicted each other.",
    items: [
      "Generated only when you ask for it, then kept for the rest of the week.",
      "Disagreements between sources are called out separately — that's usually where the interesting part is.",
      "Needs at least five articles read in the week to say anything useful.",
    ],
  },
  {
    id: "2026-07-25-b",
    date: "July 25, 2026",
    title: "Points now reward remembering, not just reading",
    tag: "improvement",
    summary:
      "Reading an article earns a token amount, while reviewing cards, making cards, quizzes and finishing decks are worth considerably more. Getting through 30 articles isn't the same as learning from them.",
  },
  {
    id: "2026-07-25-a",
    date: "July 25, 2026",
    title: "A quick recall check in your daily brief",
    tag: "feature",
    summary:
      "Your brief now slips in a question or two from cards that are due, so a little review happens without opening Study at all. Nothing appears on days when nothing is due.",
    items: [
      "See the question, reveal the answer, rate how it went.",
      "Ratings feed the same review schedule as a normal study session.",
    ],
  },
  {
    id: "2026-07-25",
    date: "July 25, 2026",
    title: "Turn an article into flashcards as you finish it",
    tag: "feature",
    summary:
      "At the end of every article there's now a \"Make cards from this\" button that drafts a few flashcards from what you just read. Nothing is added to your deck unless you keep it — review each card and discard the rest.",
    items: [
      "Cards are drafted only when you ask, never automatically.",
      "Keep the ones worth remembering, discard the rest.",
      "Kept cards go straight into your normal review schedule.",
    ],
  },
  {
    id: "2026-07-23-v",
    date: "July 23, 2026",
    title: "Read news in any language",
    tag: "feature",
    summary:
      "Articles in a language you don't read now offer a one-tap translation that keeps the original formatting, headings and links intact. Turn on automatic translation and they'll simply arrive readable — and the original is always one tap away.",
    items: [
      "Pick the language you read in, and optionally translate foreign articles automatically.",
      "Flip between the translation and the original at any time.",
      "Listen and Ask follow whichever version you're reading.",
      "Translations are remembered on your device, so re-opening an article is instant.",
    ],
  },
  {
    id: "2026-07-23-u",
    date: "July 23, 2026",
    title: "More of the screen for the article on phones",
    tag: "improvement",
    summary:
      "The article toolbar now slides out of the way as you read down a story and comes straight back when you scroll up or reach the top — so a phone spends its screen on the words instead of the buttons.",
  },
  {
    id: "2026-07-23-t",
    date: "July 23, 2026",
    title: "Read straight through, instantly, without leaving the article",
    tag: "improvement",
    summary:
      "While you're reading, the next article is quietly loaded in the background — so scrolling into it is instant instead of showing a loading placeholder. Reading now also keeps pulling in more articles as you go, instead of stopping at the end of the first batch. And on a phone you can swipe left or right to move between articles.",
  },
  {
    id: "2026-07-23-s",
    date: "July 23, 2026",
    title: "A calmer, uninterrupted reading experience",
    tag: "fix",
    summary:
      "Scrolling the Feeds list no longer marks everything you scroll past as read — that's now an option you can turn on, and it waits until you've actually settled on a spot. Reaching the end of an article and continuing to scroll now opens the next one. And opening an article no longer breaks the navigation tabs.",
    items: [
      "Scrolling the list no longer silently clears your unread articles. Turn it back on under Sort & filter → \"Mark read while scrolling\" if you liked it.",
      "Keep scrolling at the end of an article to slide straight into the next one, with a \"Next up\" preview showing what's coming.",
      "Fixed being stuck in an article — tapping another tab did nothing until you reloaded the whole app.",
      "Opening a new article now starts you at the top instead of keeping the previous article's scroll position.",
    ],
  },
  {
    id: "2026-07-23-r",
    date: "July 23, 2026",
    title: "Knowledge map is far easier to read",
    tag: "improvement",
    summary:
      "The map now opens grouped into folder clusters with tags hidden, so it reads as neighborhoods instead of a hairball, and it uses your chosen colour theme's colours. Click any folder (or a row in the new Clusters panel) to isolate its cluster, click a legend entry to show or hide that kind of node, and tag connections now stay out of the way until you hover.",
    items: [
      "Opens in a cluster-by-folder layout with tags hidden by default.",
      "Node and link colours follow your selected colour theme, in light and dark.",
      "New Clusters panel lists your folders with item counts and their top tags.",
      "Isolate a folder to dim everything except its cluster.",
      "Click legend entries to toggle folders, tags, articles, documents, or notes.",
    ],
  },
  {
    id: "2026-07-23-q",
    date: "July 23, 2026",
    title: "Knowledge map labels no longer overlap into a soup",
    tag: "improvement",
    summary:
      "The Knowledge map used to draw every folder, tag, and item name on top of each other, so nothing was readable. It now shows as many labels as actually fit without overlapping — prioritizing folders and whatever you've hovered or selected — so you can read the map at a glance. Zoom in to reveal more.",
  },
  {
    id: "2026-07-23-p",
    date: "July 23, 2026",
    title: "Three new colour themes, and a tidier theme picker",
    tag: "feature",
    summary:
      "Added Soft Beach, Purple 90's, and Bright Power to the colour theme options in Settings — each one now shows its actual reference colours right in the picker, not just a single dot. The picker is also a compact dropdown instead of a row of buttons, so it fits comfortably on mobile screens too.",
  },
  {
    id: "2026-07-23-o",
    date: "July 23, 2026",
    title: "Directory bug fixes and reliability improvements",
    tag: "fix",
    summary:
      "Fixed a case where deleting a folder with subfolders inside could leave them stranded instead of properly reorganizing, dragging items onto a subfolder tile that also appeared in the sidebar, keyboard navigation skipping past hidden filtered items, and auto-organize silently skipping a group of items when its suggested folder name already existed.",
    items: [
      "Deleting a folder now correctly handles its subfolders (moved up or removed together, depending on your choice) instead of leaving them stranded.",
      "Drag-and-drop onto a folder now works reliably whether you drop on the sidebar or on a folder tile.",
      "Up/down keyboard navigation in the item list now respects your active filters.",
      "Recently-viewed items are now tracked no matter where you opened them from.",
      "Auto-organize now tells you if any items couldn't be filed, instead of silently skipping them.",
    ],
  },
  {
    id: "2026-07-23-n",
    date: "July 23, 2026",
    title: "Create folders right where you're browsing",
    tag: "feature",
    summary:
      "You can now add a new subfolder directly from inside the folder you're viewing, or with a quick hover button in the sidebar tree — no need to jump back to the top-level folder list.",
  },
  {
    id: "2026-07-23-m",
    date: "July 23, 2026",
    title: "Breadcrumbs, drag-to-nest, and bulk folder actions",
    tag: "feature",
    summary:
      "The Directory now shows a breadcrumb trail so you always know where you are, and you can drag folder tiles onto each other to nest them. Select multiple folders at once to move or delete them together.",
  },
  {
    id: "2026-07-23-l",
    date: "July 23, 2026",
    title: "Recently viewed, filtering, and saved views in the sidebar",
    tag: "feature",
    summary:
      "The Directory sidebar now keeps a short list of recently opened folders and notes, lets you filter the folder tree by typing, and lets you save a combination of tags as a named view you can jump back to.",
  },
  {
    id: "2026-07-23-i",
    date: "July 23, 2026",
    title: "Browse folders like a file tree",
    tag: "feature",
    summary:
      "The Directory sidebar now expands folders to show their subfolders and files right in the tree, like a code editor. Opening a folder that only contains subfolders now shows those subfolders as clickable tiles instead of a confusing empty screen.",
  },
  {
    id: "2026-07-23-j",
    date: "July 23, 2026",
    title: "A cleaner Directory toolbar",
    tag: "improvement",
    summary:
      "Less-used actions (curriculum, knowledge gaps, save from URL, study folder) are now tucked into a single \"More\" menu, and folder labels are simpler — so the toolbar and headings stay tidy on both desktop and mobile.",
  },
  {
    id: "2026-07-23-k",
    date: "July 23, 2026",
    title: "Review auto-organize suggestions before they apply",
    tag: "improvement",
    summary:
      "Auto-organize now shows exactly what it wants to do — including any new folders it wants to create — as a checklist you approve before anything moves, instead of silently reorganizing your library.",
  },
  {
    id: "2026-07-23-f",
    date: "July 23, 2026",
    title: "Ask no longer shows a scary error on long answers",
    tag: "fix",
    summary:
      "Long answers used to sometimes fail with a generic \"network error\" that threw away everything already written. Ask now starts streaming right away, and if the connection ever does drop mid-answer, whatever was written stays on screen with a Retry option instead of vanishing.",
  },
  {
    id: "2026-07-23-g",
    date: "July 23, 2026",
    title: "See what the model is thinking",
    tag: "feature",
    summary:
      "A new \"Show thinking\" option in the Tools menu streams the model's reasoning in a collapsible panel above the answer, for Claude models and several reasoning-capable OpenRouter models.",
  },
  {
    id: "2026-07-23-h",
    date: "July 23, 2026",
    title: "Agent mode can now propose changes to your library",
    tag: "feature",
    summary:
      "In Agent mode, the assistant can propose creating or editing notes, adding tasks, tagging, moving items, or deleting something — each shown as an Approve/Discard card so nothing changes in your Directory until you say yes. Deletions always require your explicit approval.",
  },
  {
    id: "2026-07-23-e",
    date: "July 23, 2026",
    title: "Ask is faster and more reliable",
    tag: "fix",
    summary:
      "A round of Ask fixes: asking a question right after creating a study plan no longer errors, the assistant now remembers facts in normal chats (not just Agent mode), Agent mode works whichever provider you use, and answers stream more smoothly.",
    items: [
      "Fixed an error that could occur on your next question after a study plan was created.",
      "Suggestions and follow-up chips now respect the mode you're in (Agent / Study plan).",
      "Remembered facts are used in ordinary Ask chats too, not only Agent mode.",
      "Faster: skips unnecessary work on self-contained questions and overlaps setup steps.",
    ],
  },
  {
    id: "2026-07-23-d",
    date: "July 23, 2026",
    title: "Ask can now work in multiple steps",
    tag: "feature",
    summary:
      "A new Agent mode lets Ask take several steps to answer harder questions — searching your library, opening specific items, and checking the web as needed — and it can remember lasting facts about you across conversations.",
    items: [
      "Turn on “Agent (multi-step)” in the Tools menu for questions that need digging — comparing across documents, following a trail, or blending your notes with fresh web facts. You'll see each step as it works.",
      "The agent can remember durable facts you tell it (like what you're studying) and use them in future chats.",
      "If your selected model can't run tools, the agent automatically uses a capable one for that answer.",
    ],
  },
  {
    id: "2026-07-23-c",
    date: "July 23, 2026",
    title: "Ask answers you can trust",
    tag: "improvement",
    summary:
      "The [1], [2] references in an Ask answer are now tappable and jump straight to the note or article they came from. And a new “Verify answers” option double-checks the answer against your sources and flags anything they don't actually support.",
    items: [
      "Tap any citation in an answer to open the exact source it's drawn from.",
      "Turn on “Verify answers” (in the Tools menu) to get a badge on each answer — verified, partly supported, or unsupported — with the specific claims your sources don't back.",
    ],
  },
  {
    id: "2026-07-23-b",
    date: "July 23, 2026",
    title: "Ask gives sharper, more honest answers",
    tag: "improvement",
    summary:
      "Ask now understands follow-up questions in context and digs up better sources — and when something genuinely isn't in your library, it says so instead of bluffing.",
    items: [
      "Follow-ups like “what about the second one?” now search correctly by resolving what you meant from the conversation.",
      "Retrieved sources are re-ranked by how well they actually answer your question, so the strongest evidence leads.",
      "When your library doesn't cover a question, Ask tells you plainly and suggests turning on web search — rather than answering as if it came from your notes.",
    ],
  },
  {
    id: "2026-07-23",
    date: "July 23, 2026",
    title: "Ask now remembers your conversations",
    tag: "feature",
    summary:
      "Ask has been rebuilt into a proper assistant: your conversations are saved, so you can leave and come back to them, and they follow you across your devices. It's the first step of a bigger Ask overhaul.",
    items: [
      "A conversation sidebar (and a slide-in drawer on mobile) with all your past chats — rename, delete, and jump back into any of them.",
      "“New chat” starts a fresh thread; refreshing the page no longer loses your conversation.",
      "A cleaner, roomier chat layout on both desktop and phone, with the extra tools (web search, study plan, voice, attach) tucked into one tidy menu so the composer stays uncluttered.",
    ],
  },
  {
    id: "2026-07-22",
    date: "July 22, 2026",
    title: "A new logo",
    tag: "improvement",
    summary:
      "Second Brain has a new mark — a small neural network standing for knowledge as a connected web. You'll see it in the sidebar, on the sign-in screen, and as the app icon and browser tab favicon.",
  },
  {
    id: "2026-07-21-b",
    date: "July 21, 2026",
    title: "A smarter, faster Today page",
    tag: "feature",
    summary:
      "Your daily brief now generates once and loads instantly on every device, and the Today page opens with an at-a-glance strip of everything due — reviews, new deck cards, tasks, and your streak.",
    items: [
      "Your brief is saved to your account, so opening Today on another device loads it instantly instead of regenerating (and burning tokens) again.",
      "A new day auto-refreshes the brief in the background — yesterday's stays on screen until the fresh one is ready.",
      "The [1], [2] references in the brief are now tappable and jump straight to that article.",
      "One tidy “at a glance” row replaces the stacked banners — due cards, unlocked deck cards, tasks due today, and your streak, in one place. In the evening it switches to a wind-down view that leads with your reviews.",
      "Briefs are leaner to generate, cutting their token cost roughly in half with no change to what you read.",
    ],
  },
  {
    id: "2026-07-21",
    date: "July 21, 2026",
    title: "Today page fits your phone",
    tag: "fix",
    summary:
      "The Regenerate button no longer runs off the edge of the screen on phones, the review reminder is tighter, and the greeting now matches the actual time of day instead of staying stuck on last night's.",
  },
  {
    id: "2026-07-20-d",
    date: "July 20, 2026",
    title: "Housekeeping AI now runs on free models",
    tag: "improvement",
    summary:
      "Auto-tagging, folder routing, auto-organize, and skill classification now run on free OpenRouter models (with automatic fallback to your regular model if they're busy) — the high-volume background chores stop costing you tokens.",
  },
  {
    id: "2026-07-20-c",
    date: "July 20, 2026",
    title: "Your model choice now applies everywhere",
    tag: "improvement",
    summary:
      "The model you pick in Settings (including “Auto — best value”) now drives every AI feature in the app — ThinkTank decks, quizzes, flashcards, summaries, tagging, and study plans — not just the Ask tab. Works with Claude direct, OpenRouter, and OpenAI models, and syncs across your devices.",
  },
  {
    id: "2026-07-20-b",
    date: "July 20, 2026",
    title: "Deck building works reliably at every depth",
    tag: "fix",
    summary:
      "Standard and Deep decks were running out of room mid-write and failing with “couldn't build a deck”. Decks now get a writing budget sized to their depth, a deck that comes back slightly short or long is kept instead of rejected, and when a build does fail the app tells you the actual reason.",
  },
  {
    id: "2026-07-20",
    date: "July 20, 2026",
    title: "ThinkTank and Rabbithole work properly on your phone",
    tag: "fix",
    summary:
      "Two big mobile fixes: decks can no longer get stuck on “Building…” forever, and selecting text in a rabbithole on your phone now brings up the dig tools.",
    items: [
      "A deck build that silently dies now shows as “Stalled” with a one-tap retry — and opening the deck restarts it automatically. Builds also get twice as long to finish before timing out.",
      "On phones, selecting text in a rabbithole now opens a bottom bar with the Explain / ELI5 / Example / Go Deeper lenses — adjusting the selection with the drag handles works too.",
      "Topic suggestions are now a tidy row of six instead of a wall of chips.",
    ],
  },
  {
    id: "2026-07-19-c",
    date: "July 19, 2026",
    title: "Snappier everywhere",
    tag: "improvement",
    summary:
      "The app ships less code up front and shows instant feedback while screens load. The Study hub in particular opens noticeably faster, and opening a deck, the rabbithole, search, settings, or the map now paints immediately instead of pausing on a blank screen.",
  },
  {
    id: "2026-07-19-b",
    date: "July 19, 2026",
    title: "ThinkTank levels up: daily decks, quizzes, and more",
    tag: "feature",
    summary:
      "ThinkTank decks can now drip out a few cards a day so a topic becomes a habit instead of a one-sitting read — and finishing a deck opens a whole toolkit for locking the ideas in.",
    items: [
      "New “Daily” pace when building a deck: 5 fresh cards unlock each day, and your Today page nudges you when they're ready.",
      "Finish a deck and you can quiz yourself on it, turn the whole deck into flashcards in one tap, or rebuild the topic at full depth — plus you now earn XP for finishing.",
      "“Go deeper” on a card now drops you straight into a rabbithole on that idea (saving the card for you along the way).",
      "On your phone, tap the left or right edge of a card to flip between cards.",
      "The deck list now updates itself while a deck is building, shows each deck's depth, and failed decks can be retried right from the list.",
      "Topic suggestions now include things you've just read in Feeds.",
    ],
  },
  {
    id: "2026-07-19",
    date: "July 19, 2026",
    title: "Feeds and Directory are much faster with big libraries",
    tag: "improvement",
    summary:
      "The two heaviest screens got dedicated database tuning. Opening Feeds views (All, Hot, Starred) and Directory lists (default, a folder, Unsorted) now uses purpose-built indexes instead of scanning your whole collection — the bigger your library, the bigger the speedup.",
    items: [
      "Every Feeds view and Directory list now reads straight from an index built for it.",
      "Desktop gets the same tuning automatically on next launch.",
      "Also speeds up desktop-cloud sync for directory items.",
    ],
  },
  {
    id: "2026-07-18-i",
    date: "July 18, 2026",
    title: "Curriculum and research now build reliably in the background",
    tag: "improvement",
    summary:
      "Building a curriculum or researching a knowledge gap now runs as a tracked background job, the same way ThinkTank decks do. The app watches the job and takes you to the finished note when it lands — you can even close the dialog and the note still arrives in your Directory.",
    items: [
      "Long curriculum and research jobs can't show false errors anymore, no matter how long they take.",
      "Closing the dialog no longer risks losing the result — it finishes in the background.",
      "If a job genuinely fails, you get the real reason.",
    ],
  },
  {
    id: "2026-07-18-h",
    date: "July 18, 2026",
    title: "Snappier pages, and long AI jobs never cry wolf",
    tag: "improvement",
    summary:
      "Pages fetch their data more efficiently — duplicate lookups are gone and independent ones run at the same time — so switching sections feels quicker, especially with several people using the app. And every long-running AI job (curriculum, gap research, saving a slow web page, flashcards) now says \"still working\" instead of showing a false error when it takes a while.",
    items: [
      "The app shell, Today, and Settings load with fewer, parallel database reads.",
      "Curriculum building, gap research, and page saving no longer show an error just because they took long — the result still arrives in your Directory.",
    ],
  },
  {
    id: "2026-07-18-g",
    date: "July 18, 2026",
    title: "ThinkTank decks build reliably — and check their facts",
    tag: "improvement",
    summary:
      "Building a deck no longer shows an error while the deck quietly finishes in the background — you now land on a live progress screen that flips into the reader the moment the cards are ready. And the AI now verifies facts with a quick web search while writing, so cards cite real sources you can open.",
    items: [
      "No more false errors on long generations; the app waits and updates itself.",
      "Cards now show their sources — links from the web and from your own library.",
      "If a build genuinely fails, you get a clear retry button instead of a dead deck.",
      "Making flashcards no longer alarms you if it takes a moment — they arrive in Study either way.",
    ],
  },
  {
    id: "2026-07-18-f",
    date: "July 18, 2026",
    title: "ThinkTank: learn any topic in bite-sized idea cards",
    tag: "feature",
    summary:
      "A new tab for learning. Type any topic — or tap a suggestion drawn from your interests — and the AI builds a swipeable deck of short idea cards, ordered from the basics to the advanced stuff and connected to what's already in your library.",
    items: [
      "Each deck is 8–12 cards, one big idea each, readable in under a minute apiece.",
      "Cards cite related notes and articles you've already saved.",
      "Save any card to your library, turn it into flashcards for review, or go deeper in Rabbithole.",
      "Finish a deck and build a full curriculum note in one tap.",
      "Your reading position is remembered, so decks work in short sittings.",
      "Find it in the sidebar, the More menu on mobile, or jump with g then k.",
    ],
  },
  {
    id: "2026-07-18-e",
    date: "July 18, 2026",
    title: "The app now gets to know you",
    tag: "feature",
    summary:
      "The welcome tour now asks your name, what you want to learn, and your preferred look — and the app uses it: the daily brief greets you by name, your interests power upcoming topic suggestions, and your chosen palette applies right away. Everything is editable later in Settings.",
    items: [
      "New-user intro asks for your name, learning interests, and favorite color palette.",
      "Today's brief and the sidebar greet you by your chosen name.",
      "A new Profile section in Settings lets you change your name and interests anytime.",
      "The tour now remembers you finished it across all your devices.",
    ],
  },
  {
    id: "2026-07-18-d",
    date: "July 18, 2026",
    title: "Your settings are now yours alone on shared computers",
    tag: "improvement",
    summary:
      "Appearance settings — color palette, font, text size, reduce motion — and your AI model choice now belong to your account instead of the browser. Two people sharing one computer each keep their own look, and signing back in restores yours instantly.",
    items: [
      "Each account gets its own palette, font, text size, motion, and model preferences.",
      "Existing settings carry over automatically to the first account that signs in.",
      "Signing out keeps your preferences safe for the next time you sign in.",
    ],
  },
  {
    id: "2026-07-18-c",
    date: "July 18, 2026",
    title: "Clear loading feedback everywhere + smoother mobile navigation",
    tag: "improvement",
    summary:
      "Every create and generate action now shows a spinner while it works, so you always know something is happening. On the phone, switching between the bottom tabs slides in the direction you're heading, and a slim progress bar appears at the top whenever a page takes a moment to load.",
    items: [
      "Saving a capture, adding a feed, saving a page, uploading files, and AI generation all show consistent progress indicators.",
      "Longer AI jobs (like building a curriculum) show a clear overlay with what's happening.",
      "Mobile bottom-tab switches now slide left or right to match where you're going; other page changes keep the gentle fade.",
      "A loading bar at the top of the screen and a spinning tab icon show when a page is still on its way.",
      "All of it respects your reduce-motion preference.",
    ],
  },
  {
    id: "2026-07-18-b",
    date: "July 18, 2026",
    title: "A new front page + black-and-white default theme",
    tag: "feature",
    summary:
      "The landing page is now a full editorial front page — masthead, staggered hero headline, four pillars that invert on hover, product mockups, a comparison table, and a big closing call to action, all with scroll-triggered animations. The default theme is now pure black and white.",
    items: [
      "New landing page with a newspaper-style masthead, animated hero, and product screenshots of every part of the app.",
      "Default color theme is now black and white; the warm brass accent is gone.",
      "Hover any pillar to invert it, watch section rules grow in as you scroll, and the hero words rise in sequence.",
      "The whole page reflows cleanly on a phone — no horizontal scroll, grids stack, the comparison table scrolls.",
    ],
  },
  {
    id: "2026-07-18-a",
    date: "July 18, 2026",
    title: "Reading text finally fits the phone screen + smoother page changes",
    tag: "fix",
    summary:
      "The last piece of the mobile text-overflow puzzle: the scroll container under every reader could still grow wider than the phone, so articles, documents, notes, and rabbithole text kept spilling off the right edge. That container is now hard-capped to the screen width. Mobile page transitions also get a small fade/rise so drilling into a folder, article, or hole feels like a deliberate move instead of an abrupt swap.",
    items: [
      "Articles, documents, notes, and rabbithole text now stay fully within the phone screen — no more horizontal clipping.",
      "Opening an item on mobile plays a short fade-in so the transition feels intentional.",
      "Respects the system reduce-motion setting — the animation is skipped for users who prefer it off.",
    ],
  },
  {
    id: "2026-07-18",
    date: "July 18, 2026",
    title: "Consistent mobile layout on any screen size",
    tag: "fix",
    summary:
      "Narrowing your desktop browser now shows the exact same mobile layout as your phone. The shell, side-by-side readers, and loading screens all switch to mobile at a single width, so there's no more in-between view that matched neither.",
  },
  {
    id: "2026-07-13",
    date: "July 13, 2026",
    title: "A proper welcome — guide, landing page & What's New",
    tag: "feature",
    summary:
      "New here? There's now a full guide covering every feature, an animated welcome page, and this very panel so you always see what's changed since your last visit.",
    items: [
      "A complete, plain-English guide to every part of the app — open it anytime from the command palette or Settings.",
      "This “What's New” panel appears when there are updates you haven't seen yet.",
    ],
  },
  {
    id: "2026-07-12b",
    date: "July 12, 2026",
    title: "Pure-black dark theme",
    tag: "improvement",
    summary:
      "Dark mode is now true black instead of dark grey across every colour theme — easier on the eyes and on OLED screens. Cards and menus still stand out cleanly.",
  },
  {
    id: "2026-07-12a",
    date: "July 12, 2026",
    title: "Rabbithole now works on phones",
    tag: "fix",
    summary:
      "You can now highlight text and dig into it on a touchscreen — the “dig” prompt appears on tap-select, and a Holes button lets you jump back out on mobile.",
  },
  {
    id: "2026-07-11b",
    date: "July 11, 2026",
    title: "A smoother mobile experience",
    tag: "improvement",
    summary:
      "Tapping a text box no longer zooms the page on iPhone, dialogs fit and scroll on small screens, and the Tags table is readable on mobile.",
  },
  {
    id: "2026-07-11a",
    date: "July 11, 2026",
    title: "Faster Feeds & Directory",
    tag: "improvement",
    summary:
      "Opening Feeds and the Directory is noticeably quicker — pages load with fewer round-trips, and switching articles feels instant.",
  },
];

/** The newest entry's id — the watermark a user acknowledges by dismissing What's New. */
export const LATEST_CHANGELOG_ID: string | null = CHANGELOG[0]?.id ?? null;

/** Entries the user hasn't acknowledged yet (newer than their saved watermark). */
export function unseenChangelog(lastSeenId: string | null | undefined): ChangelogEntry[] {
  if (!lastSeenId) return CHANGELOG;
  return CHANGELOG.filter((e) => e.id > lastSeenId);
}
