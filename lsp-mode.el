;; -*- lexical-binding: t ; no-byte-compile: t -*-


(use-package lsp-mode
  :commands (lsp lsp-deferred)
  :hook
  ((python-mode python-ts-mode) . lsp-deferred)
  ((go-mode go-ts-mode) . lsp-deferred)
  ((rust-mode rust-ts-mode) . lsp-deferred)
  ((c-mode c-ts-mode) . lsp-deferred)
  ((c++-mode c++-ts-mode) . lsp-deferred)
  ((java-mode java-ts-mode) . lsp-deferred)
  (typst-ts-mode . lsp-deferred)
  (lua-mode . lsp-deferred)
  ((typescript-ts-mode tsx-ts-mode js-ts-mode) . lsp-deferred)
  :init
  (setq lsp-keymap-prefix "C-c l")
  :bind
  (:map lsp-mode-map
        ("C-c a" . lsp-execute-code-action)
        ("C-c r" . lsp-rename)
        ("C-c f" . lsp-format-buffer))
  :config
  (setq lsp-auto-guess-root t)

  ;; Typst
  (add-to-list 'lsp-language-id-configuration
               '(typst-ts-mode . "typst"))
  (lsp-register-client
   (make-lsp-client
    :new-connection (lsp-stdio-connection "tinymist")
    :major-modes '(typst-ts-mode)
    :server-id 'tinymist))

  ;; TypeScript / JavaScript
  (lsp-register-client
   (make-lsp-client
    :new-connection
    (lsp-stdio-connection
     '("typescript-language-server" "--stdio"))
    :major-modes '(typescript-ts-mode tsx-ts-mode js-ts-mode)
    :server-id 'typescript-language-server))

  ;; Lua: try EmmyLua first, then lua-language-server.
  (lsp-register-client
   (make-lsp-client
    :new-connection (lsp-stdio-connection "emmylua_ls")
    :major-modes '(lua-mode)
    :server-id 'emmylua-ls
    :priority 2))
  (lsp-register-client
   (make-lsp-client
    :new-connection (lsp-stdio-connection "lua-language-server")
    :major-modes '(lua-mode)
    :server-id 'lua-language-server
    :priority 1))

  ;; Java settings corresponding to the Eglot workspace configuration.
  (setq lsp-java-configuration-update-build-configuration "automatic"
        lsp-java-project-source-paths
        ["src" "src/main" "src/test"
         "app/src/main/java" "src/java"]
        lsp-java-references-code-lens-enabled nil))

;; Consult integration
(use-package consult-lsp
  :after (consult lsp-mode)
  :commands (consult-lsp-symbols
             consult-lsp-file-symbols
             consult-lsp-diagnostics)
  :bind
  (:map lsp-mode-map
        ("C-c l s" . consult-lsp-symbols)
        ("C-c l f" . consult-lsp-file-symbols)
        ("C-c l d" . consult-lsp-diagnostics)))
