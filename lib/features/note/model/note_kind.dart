// The kinds a user can create. Never read from JSON: a stored note's kind is
// its `Note` variant, and an unknown one is `UnknownNote`.
enum NoteKind { task, event, memory, checklist, link }
