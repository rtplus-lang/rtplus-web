;;; rt-mode.el --- Major mode for rt+ (.rt) -*- lexical-binding: t; -*-

;;; Commentary:
;; Syntax highlighting and Eglot LSP integration for rt+ (Rufus y Tito Mejorado).

;;; Code:

(defvar rt-mode-syntax-table
  (let ((st (make-syntax-table)))
    (modify-syntax-entry ?/ ". 124b" st)
    (modify-syntax-entry ?* ". 23n" st)
    (modify-syntax-entry ?\n "> b" st)
    (modify-syntax-entry ?_ "w" st)
    (modify-syntax-entry ?\" "\"" st)
    st)
  "Syntax table for `rt-mode'.")

(defconst rt-font-lock-keywords
  (let ((kw-decl '("module" "import" "as" "pub" "export" "fn" "struct" "enum" "let" "mut" "const" "test"))
        (kw-ctrl '("if" "else" "while" "for" "in" "match" "break" "continue" "return" "assert" "panic" "and" "or" "not"))
        (kw-types '("int" "i32" "i64" "f32" "float" "f64" "bool" "str" "void" "never" "Option" "Result"))
        (kw-consts '("true" "false" "Some" "None" "Ok" "Err")))
    `((,(regexp-opt kw-decl 'symbols) . font-lock-keyword-face)
      (,(regexp-opt kw-ctrl 'symbols) . font-lock-keyword-face)
      (,(regexp-opt kw-types 'symbols) . font-lock-type-face)
      (,(regexp-opt kw-consts 'symbols) . font-lock-constant-face)
      ("\\(|>\\|->\\|=>\\|::\\)" . font-lock-builtin-face)
      ("\\b[[:upper:]][[:alnum:]_]*\\b" . font-lock-type-face)
      ("\\b\\([[:lower:]_][[:alnum:]_]*\\)\\s-*(" (1 font-lock-function-name-face)))))

;;;###autoload
(define-derived-mode rt-mode prog-mode "rt+"
  "Major mode for editing rt+ (.rt) source files."
  :syntax-table rt-mode-syntax-table
  (setq-local comment-start "// ")
  (setq-local comment-end "")
  (setq-local indent-tabs-mode nil)
  (setq-local tab-width 4)
  (setq-local font-lock-defaults '(rt-font-lock-keywords)))

;;;###autoload
(add-to-list 'auto-mode-alist '("\\.rt\\'" . rt-mode))

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs '(rt-mode . ("rtplus" "lsp"))))

(provide 'rt-mode)
;;; rt-mode.el ends here
