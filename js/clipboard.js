export function copy_text(text, on_done) {
  if (typeof navigator !== "undefined" && navigator.clipboard && navigator.clipboard.writeText) {
    navigator.clipboard.writeText(text).then(
      () => on_done(true),
      () => on_done(false)
    );
    return;
  }
  on_done(false);
}
