// Why a note cannot be saved; the editor maps each to a field and a message.
enum NoteIssue {
  endNotAfterStart,
  memoryEmpty,
  tooManyAttachments,
  attachmentTooLarge,
  checklistEmpty,
  tooManyItems,
  urlInvalid,
}
