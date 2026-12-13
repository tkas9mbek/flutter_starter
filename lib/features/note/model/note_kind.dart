// The kinds a user can create. Never read from JSON: a stored note's kind is its variant, unknown is `UnknownNote`.
enum NoteKind { task, event, memory, checklist, link }
