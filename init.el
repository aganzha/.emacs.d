;;; init.el --- Emacs init file -*- lexical-binding: t; no-byte-compile: t; -*-
;; Sorted: early -> late by dependency, grouped thematically.

;;; ---------------------------------------------------------------
;;; 1. Startup basics, bootstrap
;;; ---------------------------------------------------------------

(setq native-comp-mode nil)
(setq byte-compile-enable nil)
(setq make-backup-files nil)
(setq package-enable-at-startup nil)

;; No litter in the working tree.  Emacs normally drops two kinds of
;; transient files next to the file you are editing: auto-saves (#foo#) and
;; lock files (.#foo).  Both name-generators honour a transform list, so
;; send them to one directory under `user-emacs-directory' instead.
;; The trailing t asks for collision-free "detached" names, so two files
;; called foo.py in different projects do not overwrite each other's save.
;; The target directory must already exist: auto-save fails silently if not.
;; (Backups (foo~) are already off via `make-backup-files' above; if you ever
;; want them back, give them a home with `backup-directory-alist'.)
(let ((debris (expand-file-name "auto-save-list/" user-emacs-directory)))
  (make-directory debris t)
  (setq auto-save-file-name-transforms `((".*" ,debris t))
        lock-file-name-transforms `((".*" ,debris t))
        auto-save-list-file-prefix (expand-file-name ".saves-" debris)))

(defvar bootstrap-version)
(let ((bootstrap-file
       (expand-file-name "straight/repos/straight.el/bootstrap.el"
                         (or (bound-and-true-p straight-base-dir)
                             user-emacs-directory)))
      (bootstrap-version 7))
  (unless (file-exists-p bootstrap-file)
    (with-current-buffer
        (url-retrieve-synchronously
         "https://raw.githubusercontent.com/radian-software/straight.el/develop/install.el"
         'silent
         'inhibit-cookies)
      (goto-char (point-max))
      (eval-print-last-sexp)))
  (load bootstrap-file nil 'nomessage))

;; secrets.el must be loaded before packages that need credentials
(load (expand-file-name "secrets.el" user-emacs-directory) nil 'nomessage)

;; dbus must be required early: the first `dbus-register-signal' establishes
;; the session bus connection, and doing it inside side-mirror.el (loaded
;; later) hangs at startup. Requiring dbus here reproduces the working
;; load order from the old .emacs.
(require 'dbus)

;;; ---------------------------------------------------------------
;;; 2. Early UI / frame
;;; ---------------------------------------------------------------

(menu-bar-mode -1)
(toggle-scroll-bar -1)
(tool-bar-mode -1)

(setq frame-title-format
      (concat "%b - emacs@" (system-name)))

(set-face-attribute 'default nil :height 160)

(custom-set-faces
 '(line-number ((t (:foreground "#AFAFAF" :height 1.0)))))

(unless (getenv "NO_ALPHA")
  (add-to-list 'default-frame-alist '(undecorated . t))
  (set-frame-parameter nil 'fullscreen 'maximized)
  (set-frame-parameter nil 'alpha-background 1.0))

;;; ---------------------------------------------------------------
;;; 3. General settings (alphabetical by variable)
;;; ---------------------------------------------------------------

(setq-default indent-tabs-mode nil)
(setq-default tab-width 4)
(setq c-basic-offset 4)

(setq diff-switches "-u")

(setq show-paren-delay 0
      show-paren-style 'parenthesis)
(show-paren-mode 1)

(setq x-select-enable-clipboard t)
(setq save-interprogram-paste-before-kill t)
(setq kill-do-not-save-duplicates t)
(setq window-combination-resize t)

(setq set-mark-command-repeat-pop t)
(setq save-place-mode 1)
(advice-add 'save-place-find-file-hook :after
            (lambda (&rest _)
              (when buffer-file-name (ignore-errors (recenter)))))

(subword-mode 1)
(global-subword-mode 1)
(setq transient-mark-mode nil)

(put 'narrow-to-region 'disabled nil)
(put 'downcase-region 'disabled nil)
(put 'upcase-region 'disabled nil)
(put 'erase-buffer 'disabled nil)
(put 'overwrite-mode 'disabled nil)

(windmove-default-keybindings)
(winner-mode +1)

(setq-default flycheck-disabled-checkers '(typescript-tslint javascript-eslint))

;; custom-set-variables leftovers, folded into normal setq
(setq package-vc-selected-packages
      '((tmux-ctl :url "https://github.com/aganzha/tmux-ctl")
        (live-ring :url "https://github.com/aganzha/live-ring")))
(setq project-vc-extra-root-markers '(".dir-locals.el"))
(setq warning-suppress-types '((use-package)))
(setq load-prefer-newer t)

;;; ---------------------------------------------------------------
;;; 4. treesit, auto-mode-alist
;;; ---------------------------------------------------------------

(setq treesit-language-source-alist
      '((bash "https://github.com/tree-sitter/tree-sitter-bash")
        (cmake "https://github.com/uyha/tree-sitter-cmake")
        (css "https://github.com/tree-sitter/tree-sitter-css")
        (elisp "https://github.com/Wilfred/tree-sitter-elisp")
        (go "https://github.com/tree-sitter/tree-sitter-go")
        (html "https://github.com/tree-sitter/tree-sitter-html")
        (javascript "https://github.com/tree-sitter/tree-sitter-javascript" "master" "src")
        (json "https://github.com/tree-sitter/tree-sitter-json")
        (make "https://github.com/alemuller/tree-sitter-make")
        (markdown "https://github.com/ikatyang/tree-sitter-markdown")
        (python "https://github.com/tree-sitter/tree-sitter-python")
        (toml "https://github.com/tree-sitter/tree-sitter-toml")
        (tsx "https://github.com/tree-sitter/tree-sitter-typescript" "master" "tsx/src")
        (typescript "https://github.com/tree-sitter/tree-sitter-typescript" "master" "typescript/src")
        (rust "https://github.com/tree-sitter/tree-sitter-rust")
        (yaml "https://github.com/ikatyang/tree-sitter-yaml")))

(setq major-mode-remap-alist
      '((rust-mode . rust-ts-mode)
        (python-mode . python-ts-mode)))

(add-to-list 'auto-mode-alist '("\\.js$" . javascript-mode))
(add-to-list 'auto-mode-alist '("\\.ts$" . typescript-mode))
(add-to-list 'auto-mode-alist '("\\.tsx$" . typescript-mode))
(add-to-list 'auto-mode-alist '("\\.json$" . javascript-mode))
(add-to-list 'auto-mode-alist '("\\.handlebars$" . html-mode))
(add-to-list 'auto-mode-alist '("\\.tmpl$" . html-mode))
(add-to-list 'auto-mode-alist '("\\.wml$" . html-mode))
(add-to-list 'auto-mode-alist '("\\.xhtml$" . html-mode))
(add-to-list 'auto-mode-alist '("\\.g4$" . antlr-mode))
(add-to-list 'auto-mode-alist '("\\.txt$" . org-mode))

;;; ---------------------------------------------------------------
;;; 5. Built-in modes and hooks
;;; ---------------------------------------------------------------

(require 'dired-x)
(setq dired-dwim-target t)

(setq ibuffer-saved-filter-groups
      '(("default"
         ("py" (name . "\\.py$"))
         ("css" (name . "\\.css$"))
         ("scss" (name . "\\.scss$"))
         ("html" (name . "\\.html$"))
         ("handlebars" (name . "\\.handlebars$"))
         ("js" (name . "\\.js$"))
         ("go" (name . "\\.go$"))
         ("ts" (name . "\\.tsx?$"))
         ("php" (name . "\\.php$"))
         ("C++ Source" (name . "\\.cc$"))
         ("C++ Header" (name . "\\.h$"))
         ("rs" (name . "\\.rs$"))
         ("md" (name . "\\.md$"))
         ("sql" (name . "\\.sql$"))
         ("emacs" (or
                   (name . "^\\*scratch\\*$")
                   (name . "^\\*Messages\\*$")
                   (name . "^\\.emacs$")))
         ("magit" (name . "\\*magit.+"))
         ("org" (name . "\\.org$"))
         ("elisp" (mode . emacs-lisp-mode)))))

(add-hook 'ibuffer-mode-hook
          (lambda ()
            (ibuffer-switch-to-saved-filter-groups "default")
            (let ((name "Default"))
              (unless (member name ibuffer-hidden-filter-groups)
                (push name ibuffer-hidden-filter-groups))
              (ibuffer-update nil t))))

(display-time-mode 1)
(setq display-time-24hr-format t)

(which-function-mode 1)

(org-babel-do-load-languages
 'org-babel-load-languages
 '((dot . t)))

;; this is for babel execution of shell scripts
(require 'ob-shell)

(setq org-agenda-files '("~/self/2026/dec"))

;; it works on regular file, but breaks in gptel :( lines become not truncated in gptel (looks like it switch it himself)
(add-hook 'org-mode-hook 'toggle-truncate-lines)

(require 'project)

;;; ---------------------------------------------------------------
;;; 6. Language hooks
;;; ---------------------------------------------------------------

(add-hook 'rust-ts-mode-hook
          (lambda ()
            (local-set-key (kbd "C-c C-f") 'rust-format-buffer)
            (prettify-symbols-mode)))
(add-hook 'rust-ts-mode-hook 'display-line-numbers-mode)

(add-hook 'python-ts-mode-hook 'display-line-numbers-mode)
(add-hook 'python-ts-mode-hook (lambda ()
                                 (local-set-key (kbd "C-c C-f") 'ruff-format)))

(add-hook 'typescript-mode-hook
          (lambda () (local-set-key (kbd "C-c c") 'my-compile-runtsc)))

(add-hook
 'emacs-lisp-mode-hook
 (lambda () (local-set-key (kbd "C-c C-f") 'elisp-autofmt-region)))

;; compilation mode
(with-eval-after-load 'rust-ts-mode
  (add-hook 'rust-ts-mode-hook
            (lambda ()
              (setq-local compile-command "cargo build")))
  (define-key rust-ts-mode-map (kbd "C-c C-c") 'compile))

;;; ---------------------------------------------------------------
;;; 7. Packages (alphabetical)
;;; ---------------------------------------------------------------

(use-package beacon
  :straight t
  :custom
  (beacon-color "yellow")
  (beacon-push-mark 5)
  :config
  ;; gptel buffers are written to constantly, and every streamed chunk and
  ;; tool call moves point: blinking there is noise and costs redisplay.
  (add-hook 'beacon-dont-blink-predicates
            (lambda () (bound-and-true-p gptel-mode)))
  (beacon-mode 1))

(use-package cape
  :straight t
  :init
  (add-hook 'completion-at-point-functions #'cape-dabbrev)
  :custom
  (cape-dabbrev-check-other-buffers nil)
  (cape-dabbrev-min-length 2)
  (dabbrev-case-fold-search nil))

(use-package consult
  :straight t)

(use-package corfu
  :straight (:files (:defaults "extensions/*"))
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.1)
  (corfu-auto-prefix 2)
  :init
  (corfu-history-mode 1)
  (savehist-mode 1)
  (add-to-list 'savehist-additional-variables 'corfu-history)
  (global-corfu-mode)
  ;; gptel buffers are chat, not code: the popup keeps reopening while the
  ;; response streams in, and its keymap takes RET and the arrow keys.
  (with-eval-after-load 'gptel
    (add-hook 'gptel-mode-hook
              (lambda () (when gptel-mode (corfu-mode -1))))))

(require 'rust-rustfmt)

(use-package daemonctl
  :vc (:url "https://github.com/aganzha/daemonctl.el")
  :load-path "~/daemonctl/"
  :demand t
  :custom
  (daemonctl-debug t)
  :bind ("C-c a" . daemonctl))

(use-package dumb-jump
  :straight t
  :custom
  (dumb-jump-prefer-searcher 'rg)
  (xref-show-definitions-function #'consult-xref)
  :config
  (add-hook 'xref-backend-functions #'dumb-jump-xref-activate)
  (setq dumb-jump-default-project "~/old_docs/")
  (setq dumb-jump-quiet t)
  (setq dumb-jump-force-searcher 'rg)
  (global-set-key (kbd "C-c d") 'xref-find-definitions))

(use-package elisp-autofmt :straight t)

;; FLYCHECK =====================================================
(use-package flycheck
  :straight (flycheck :type git :host github :repo "flycheck/flycheck")
  :ensure t)

(global-flycheck-mode)

(flycheck-add-mode 'rust-cargo 'rust-ts-mode)

(add-to-list 'flycheck-checkers 'typescript)


(defun flycheck-pyright--parse-error (output checker buffer)
  "Parse pyright errors/warnings from JSON OUTPUT.
CHECKER and BUFFER denote the CHECKER that returned OUTPUT and
the BUFFER that was checked respectively."
  (seq-map
   (lambda (err)
     (let-alist err
       (flycheck-error-new-at
        (+ 1 .range.start.line)
        (+ 1 .range.start.character)
        (pcase .severity
          ("error" 'error)
          ("warning" 'warning)
          (_ 'warning))
        .message
        :end-line (+ 1 .range.end.line)
        :end-column (+ 1 .range.end.character)
        :checker checker
        :buffer buffer
        :filename (buffer-file-name buffer))))
   (cdr (nth 2 (car (flycheck-parse-json output))))))

(flycheck-define-checker python-pyright
  "Static type checker for Python

See URL https://github.com/microsoft/pyright."
  :command ("pyright.sh"
            source-inplace)
  :error-parser flycheck-pyright--parse-error
  :modes (python-ts-mode))

(flycheck-define-checker python-ruff
  "Static type checker for Python

See URL https://github.com/microsoft/pyright."
  :command ("ruff" "check" "--output-format=concise"
            source-inplace)
  :error-patterns
  ((warning line-start
            (file-name) ":" line ":" (optional column ":") " "
            (id (one-or-more (any alpha)) (one-or-more digit)) " "
            (message (one-or-more not-newline))
            line-end))
  :modes (python-ts-mode))

(add-to-list 'flycheck-checkers 'python-ruff)
(add-to-list 'flycheck-checkers 'python-pyright)

(with-eval-after-load 'flycheck
  (flycheck-add-next-checker 'python-pyright 'python-ruff)
  (flycheck-add-mode 'python-pyright 'python-mode)
  (flycheck-add-mode 'python-ruff 'python-mode)
  (flycheck-add-mode 'python-pyright 'python-ts-mode)
  (flycheck-add-mode 'python-ruff 'python-ts-mode))

(use-package flycheck-gtk-tip
  :vc (:url "https://github.com/aganzha/flycheck-gtk-tip")
  :load-path "~/flycheck-gtk-tip")


(straight-use-package 'gptel)
(require 'gptel)
(require 'gptel-openai)
(require 'gptel-openai-responses)

;; sourcecraft
(use-package gptel-edit
  :vc (:url "https://sourcecraft.dev/aganzha/gptel-edit")
  :load-path "~/gptel-edit/")

(use-package highlight-indent-guides
  :straight t
  :hook ((python-ts-mode rust-ts-mode emacs-lisp-mode) . highlight-indent-guides-mode)
  :custom (highlight-indent-guides-method 'bitmap))

(use-package live-ring
  :vc (:url "https://github.com/aganzha/live-ring"))

(use-package marginalia
  :ensure t
  :straight t
  :config
  (marginalia-mode))

(use-package embark
  :ensure t
  :straight t
  :bind
  (("C-." . embark-act)
   ("C-;" . embark-dwim)
   ("C-h b" . embark-bindings)
   ("M-e" . embark-export))
  :init
  (setq prefix-help-command #'embark-prefix-help-command)
  :config
  (add-to-list 'display-buffer-alist
               '("\\`\\*Embark Collect \\(Live\\|Completions\\)\\*"
                 nil
                 (window-parameters (mode-line-format . none)))))

(use-package embark-consult
  :ensure t
  :straight t
  :hook
  (embark-collect-mode . consult-preview-at-point-mode))

(use-package orderless
  :straight t
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package side-mirror
  :vc (:url "https://github.com/aganzha/side-mirror")
  :load-path "~/side-mirror")

(use-package vterm
  :straight t)

(use-package tmux-ctl
  :vc (:url "https://github.com/aganzha/tmux-ctl")
  :load-path "~/tmux-ctl/"
  :bind ("C-c x" . tmux-ctl)
  :custom (tmux-ctl-terminal 'vterm))


(use-package vertico
  :straight t
  :custom
  (vertico-resize t)
  (vertico-scroll-margin 2)
  (vertico-count 5)
  :init
  (vertico-mode))

(use-package ws-butler
  :straight (ws-butler :type git :host github :repo "lewang/ws-butler" :branch "master")
  :ensure t
  :hook ((python-ts-mode rust-ts-mode) . ws-butler-mode))

;;; ---------------------------------------------------------------
;;; 8. Custom functions
;;; ---------------------------------------------------------------

(defun ruff-format ()
  "Ruff formatter."
  (interactive)
  (let* ((orig-point (line-number-at-pos))
         (from-point (line-number-at-pos (mark)))
         (start-point (if (> orig-point from-point) from-point orig-point))
         (end-point (if (> orig-point from-point) orig-point from-point))
         (cmd (concat (format "ruff format --line-length=79 --range=%s:1-%s:1 " start-point end-point) (buffer-file-name))))
    (shell-command cmd)
    (revert-buffer :ignore-auto :noconfirm)
    (goto-line orig-point)))

(defun consult-up-directory (consult-func)
  "Step up in consult minibuffer.  CONSULT-FUNC - consult-find etc.."
  (interactive)
  (let ((parent-dir "~/"))
    (when parent-dir
      (run-at-time 0 nil
                   consult-func
                   parent-dir
                   (ignore-errors
                     (buffer-substring-no-properties
                      (1+ (minibuffer-prompt-end)) (point-max))))))
  (minibuffer-quit-recursive-edit))

(defun consult-choose-project (consult-func)
  "Choose project in consult minibuffer.  CONSULT-FUNC - consult-find etc.."
  (interactive)
  (run-at-time 0 nil (lambda ()
                       (with-temp-buffer
                         (setq default-directory "~/")
                         (let ((current-prefix-arg '(16)))
                           (call-interactively consult-func)))))
  (minibuffer-quit-recursive-edit))

(defun consult-choose-folder (consult-func)
  "Choose project in consult minibuffer.  CONSULT-FUNC - consult-find etc.."
  (interactive)
  (run-at-time 0 nil (lambda ()
                       (let ((current-prefix-arg '(4)))
                         (call-interactively consult-func))))
  (minibuffer-quit-recursive-edit))

(consult-customize consult-ripgrep
                   :keymap (let ((map (make-sparse-keymap)))
                             (define-key map (kbd "M-u") (lambda ()
                                                           (interactive)
                                                           (consult-up-directory 'consult-ripgrep)))
                             (define-key map (kbd "M-i") (lambda ()
                                                           (interactive)
                                                           (consult-choose-folder 'consult-ripgrep)))
                             (define-key map (kbd "M-o") (lambda ()
                                                           (interactive)
                                                           (consult-choose-project 'consult-ripgrep)))
                             (define-key map (kbd "C-<up>") 'previous-history-element)
                             (define-key map (kbd "C-<down>") 'next-history-element)
                             (define-key map (kbd "C-<left>") (lambda ()
                                                                (interactive)
                                                                (consult-up-directory 'consult-ripgrep)))
                             (define-key map (kbd "C-<right>") (lambda ()
                                                                 (interactive)
                                                                 (consult-choose-folder 'consult-ripgrep)))
                             map))

(consult-customize consult-find :keymap (let ((map (make-sparse-keymap)))
                                          (define-key map (kbd "M-u") (lambda ()
                                                                        (interactive)
                                                                        (consult-up-directory 'consult-find)))
                                          (define-key map (kbd "M-o") (lambda ()
                                                                        (interactive)
                                                                        (consult-choose-project 'consult-find)))
                                          (define-key map (kbd "C-<up>") 'previous-history-element)
                                          (define-key map (kbd "C-<down>") 'next-history-element)
                                          (define-key map (kbd "C-<left>") (lambda ()
                                                                             (interactive)
                                                                             (consult-up-directory 'consult-find)))
                                          (define-key map (kbd "C-<right>") (lambda ()
                                                                              (interactive)
                                                                              (consult-choose-folder 'consult-find)))
                                          map))

(consult-customize consult-line :keymap (let ((map (make-sparse-keymap)))
                                          (define-key map (kbd "C-<up>") 'previous-history-element)
                                          (define-key map (kbd "C-<down>") 'next-history-element)
                                          map))

(defun my-consult-line-symbol ()
  "Search for the symbol at point using consult-line."
  (interactive)
  (let ((symbol (thing-at-point 'symbol)))
    (when symbol
      (consult-line symbol))))

(defun my/toggle-flycheck-rust-crate-type ()
  "Toggle `flycheck-rust-crate-type' between \"lib\" and \"bin\" and save via Customize."
  (interactive)
  (setq flycheck-rust-crate-type
        (if (string= (or flycheck-rust-crate-type "") "lib") "bin" "lib"))
  (customize-save-variable 'flycheck-rust-crate-type flycheck-rust-crate-type)
  (message "flycheck-rust-crate-type -> %s" flycheck-rust-crate-type))

(defun my/format-time-string-en (format &optional time)
  "Like `format-time-string' but with English month and day names.
The `%b'/`%a' conversions are localized, so under a Russian locale
`%b' yields `дек' instead of `dec', which would put the daily note
in a directory named with Cyrillic.  Formatting under the C locale
keeps the result ASCII and therefore usable in a file name."
  (let ((system-time-locale "C"))
    (format-time-string format time)))

(defun my/find-daily-note ()
  "Visit today's org note at ~/self/YEAR/mon/DAY.org.
Months are always English abbreviations, whatever the locale."
  (interactive)
  (find-file
   (expand-file-name
    (downcase (my/format-time-string-en "%Y/%b/%d.org"))
    "~/self/")))

(defun my/copy-buffer-line-info (&optional buffer-only)
  "Copy \"buffer: <name> line no: <n> =<line content>=\" to the kill ring.
With prefix argument BUFFER-ONLY, copy just \"buffer: =<name>=\"."
  (interactive "P")
  (kill-new
   (if buffer-only
       (format "buffer: =%s=" (buffer-name))
     (let ((line (string-trim
                  (buffer-substring-no-properties
                   (line-beginning-position)
                   (line-end-position)))))
       (format "buffer: =%s= line no: %d =%s="
               (buffer-name)
               (line-number-at-pos)
               line)))))

(defun my/gptel-save-or-open ()
  "Save gptel buffer to ~/gptel/...; in other buffers open that file."
  (interactive)
  (let ((path
         (expand-file-name
          (format "%s-%s.org" (format-time-string "%d")
                  (or (bound-and-true-p server-name) "emacs"))
          (expand-file-name (downcase (my/format-time-string-en "%Y/%b"))
                            "~/gptel/"))))
    (cond
     ((bound-and-true-p gptel-mode)
      (if (buffer-file-name)
          (progn
            (save-buffer)
            (message "Saved %s" (buffer-file-name)))
        (make-directory (file-name-directory path) t)
        (write-region nil nil path nil nil)
        (set-visited-file-name path t)
        (message "Saved %s" path)))
     ((file-exists-p path)
      (find-file path))
     (t
      (message "no gptel file")))))



(defun toggle-delete-other-windows ()
  "Delete other windows in frame if any, or restore previous window config."
  (interactive)
  (if (and winner-mode
           (equal (selected-window) (next-window)))
      (winner-undo)
    (delete-other-windows)))

(defun my/magit-open-commit-files ()
  "Open all files changed in the commit shown by magit-revision buffer."
  (interactive)
  (unless (derived-mode-p 'magit-revision-mode 'magit-commit-mode)
    (user-error "Not in a magit revision buffer"))
  (condition-case err
      (let* ((rev (or (bound-and-true-p magit-buffer-revision)
                      (magit-commit-at-point)
                      (user-error "No commit at point")))
             (topdir (magit-toplevel))
             (files (process-lines
                     "git" "-C" topdir "diff-tree" "--no-commit-id"
                     "--name-only" "-r" "--root" rev))
             ;; merges: diff-tree prints nothing, diff against 1st parent
             (files (if files
                        files
                      (process-lines "git" "-C" topdir
                                     "diff" "--name-only"
                                     (concat rev "^") rev))))
        (if (not files)
            (user-error "No files changed in %s" rev)
          (dolist (f files)
            (find-file-noselect (expand-file-name f topdir)))
          (pop-to-buffer
           (find-buffer-visiting (expand-file-name (car files) topdir)))
          (message "Opened %d file(s) from %s" (length files) rev)))
    (error (message "my/magit-open-commit-files FAILED: %S" err))))

(with-eval-after-load 'magit
  (define-key magit-revision-mode-map (kbd "C-c c")
    #'my/magit-open-commit-files))

;;; ---------------------------------------------------------------
;;; 9. GNOME keyboard layout indicator (dbus, required early in section 1)
;;; ---------------------------------------------------------------

(defun my/get-current-layout ()
  "Return the current GNOME keyboard layout id, or nil if unknown."
  (let ((out (shell-command-to-string
              "gsettings get org.gnome.desktop.input-sources mru-sources")))
    (when (string-match "'xkb', '\\([^']+\\)'" out)
      (match-string 1 out))))

(defun my/update-modeline-for-layout ()
  "Paint modeline red when Russian layout is active, else back to the theme."
  (let ((layout (my/get-current-layout)))
    (if (and layout (string-match-p "ru" layout))
        (let ((box (face-attribute 'mode-line :box nil t)))
          (set-face-attribute 'mode-line nil
                              :background "red"
                              :foreground "white"
                              :box (and (consp box)
                                        (plist-put (copy-sequence box)
                                                   :color "red"))))
      ;; Do NOT reset with :background nil / :foreground nil: nil means
      ;; "unspecified", which discards leuven's own mode-line colours for
      ;; good -- that is why the bar turned transparent and only the
      ;; default white text was left.  Recompute the face from the enabled
      ;; theme instead, so leuven's blue comes back.
      (custom-theme-recalc-face 'mode-line)
      ;; safety net: a theme that never touches `mode-line' would keep red
      (when (equal "red" (face-attribute 'mode-line :background nil t))
        (set-face-attribute 'mode-line nil
                            :background nil :foreground nil :box nil)))
    (force-mode-line-update)))

;; Subscribe to the GNOME portal Settings signal.
;; Fires on every layout switch - no polling needed.
(defvar my/kbd-layout-dbus-registration
    (dbus-register-signal
     :session
     "org.freedesktop.portal.Desktop"
     "/org/freedesktop/portal/desktop"
     "org.freedesktop.portal.Settings"
     "SettingChanged"
     #'(lambda (namespace key _value)
         (message "🪛 namespace %s key %s value %s" namespace key _value)
         (when (string= namespace "org.gnome.desktop.input-sources")
           (my/update-modeline-for-layout)))))

;; Initial paint + cold-start fallback (mru-sources may be empty
;; until the first switch this session).
(my/update-modeline-for-layout)

;;; ---------------------------------------------------------------
;;; 10. Keybindings (grouped by prefix)
;;; ---------------------------------------------------------------

;; window management
(global-set-key (kbd "C-x 1") #'toggle-delete-other-windows)
(global-set-key (kbd "C-x 2") 'split-window-below)
(global-set-key (kbd "C-x 4") 'delete-window)
(global-set-key [f4] 'delete-window)

;; help: C-h -> help-command
(global-set-key (kbd "C-h") 'help-command)

;; F-keys
(global-set-key [f1] 'ibuffer)
(global-set-key [f2] 'magit-status)
(global-set-key [f5] 'occur)
(global-set-key [f7] 'goto-line)
(global-set-key [f8] 'avy-goto-char-2)
(global-set-key [f9] 'query-replace)
(global-set-key [f10] 'whitespace-cleanup)

;; C-c prefix
(global-set-key (kbd "C-c r") 'query-replace)
(global-set-key (kbd "C-c b") 'whitespace-cleanup)
(global-set-key (kbd "C-c t") (lambda () (interactive) (revert-buffer :ignore-auto :noconfirm)))
(global-set-key (kbd "C-c e") (lambda () (interactive) (find-file "~/.emacs.d/init.el")))
(global-set-key (kbd "C-c s") #'my/find-daily-note)
(global-set-key (kbd "C-c g") 'gptel-menu)
(global-set-key (kbd "C-c j") 'emoji-insert)
(global-set-key (kbd "C-c n") #'my/copy-buffer-line-info)
(global-set-key (kbd "C-c w") #'my/gptel-save-or-open)

(global-set-key (kbd "C-c v") #'my/toggle-flycheck-rust-crate-type)
(global-set-key (kbd "C-c .") #'flycheck-next-error)
(global-set-key (kbd "C-c ,") #'flycheck-previous-error)

;; consult
(global-set-key (kbd "C-c f") 'consult-find)
(global-set-key (kbd "C-c h") 'consult-ripgrep)
(global-set-key (kbd "C-c o") 'consult-line)
(global-set-key (kbd "C-c M-o") 'consult-line-multi)
(global-set-key (kbd "C-x b") 'consult-buffer)
(global-set-key (kbd "C-t") 'consult-goto-line)
(global-set-key (kbd "C-c m") 'consult-imenu)
(global-set-key (kbd "C-c M-m") 'consult-imenu-multi)
(global-set-key (kbd "C-c p") 'consult-mark)
(global-set-key (kbd "M-y") 'consult-yank-pop)
(global-set-key (kbd "M-o") 'my-consult-line-symbol)

;; Cyrillic keyboard translation (deduped)
(define-key function-key-map [?\C-ч] [?\C-x])
(define-key function-key-map [?\C-ы] [?\C-s])
(define-key function-key-map [?\C-ф] [?\C-a])
(define-key function-key-map [?\C-у] [?\C-e])
(define-key function-key-map [?\C-н] [?\C-y])
(define-key function-key-map [?\M-ц] [?\M-w])
(define-key function-key-map [?\C-ц] [?\C-w])

;;; ---------------------------------------------------------------
;;; 11. Daemon / server
;;; ---------------------------------------------------------------

(setq server-kill-new-buffers nil)

;;; ---------------------------------------------------------------
;;; 12. Guard: face specs with a broken (non-positive) :height
;;; ---------------------------------------------------------------

;; A face height of 0 is fatal: realising such a face signals "Face height
;; does not produce a positive integer", and face realisation happens WHILE a
;; frame is being built, so EVERY client frame aborts.  `emacsclient -c' then
;; connects, fails, and prints nothing (and `-n' hides even that) -- the
;; daemon looks dead while `emacsclient -e' still answers normally.
;;
;; Something in this setup rewrites the STORED spec of a builtin face to
;; `:height 0.0'.  The writer is still unidentified (2026-12-28: rg finds no
;; `:height 0' in init.el or in straight/, it does not fire during load, and a
;; fresh daemon is clean), so instead of chasing it, heal every broken spec:
;;
;;   * in `before-make-frame-hook' -- it runs INSIDE `make-frame', before the
;;     frame's faces are realised.  `server-after-make-frame-hook' is useless
;;     here: it fires only once the frame exists, i.e. after the abort;
;;   * after every `load', at init, and on an idle timer (a write can happen
;;     minutes into the session);
;;   * and *around* `face-spec-set'/`custom-declare-face', which stamp the
;;     stored spec -- each repair is appended to `my/face-poison-log-file'
;;     together with a backtrace, so the culprit can be read off the log.
;;
;; Repair keeps the known stock height (`my/face-stock-heights') and otherwise
;; DROPS the broken :height rather than inventing one -- the attribute then
;; falls back to the inherited/unspecified value, which is what a face with no
;; :height means anyway.
;;
;; Constraints that each cost a debugging session:
;;   * Store only, never re-apply.  `face-spec-set' applies a spec and stores
;;     it AFTERWARDS; with `:height 0.0' live, the APPLY inside it is exactly
;;     what signals, so the broken spec stays behind -- plausibly how the face
;;     got poisoned to begin with.  Writing the property directly is the only
;;     safe repair.
;;   * `&rest _args' is mandatory: `after-load-functions' calls its functions
;;     with one argument (the file just loaded).  A zero-arg function there
;;     aborts init.el with "Wrong number of arguments".

(defvar my/face-poison-log-file
  (expand-file-name "face-poison.log" user-emacs-directory)
  "Log of repaired face specs and of the code that wrote them.")

(defconst my/face-stock-heights '((custom-visibility . 0.8))
  "Broken faces whose stock :height is known, as (FACE . HEIGHT).
Read off stock Emacs: `custom-visibility' is ((t :height 0.8 :inherit link)).")

(defun my/face-plist-fix-height (face plist)
  "Return PLIST with a non-positive :height repaired.
The stock value from `my/face-stock-heights' replaces it when known,
otherwise the :height attribute is dropped.  Positive values, and
plists without a :height, are returned unchanged."
  (let ((height (plist-get plist :height))
        (stock (cdr (assq face my/face-stock-heights)))
        (out nil))
    (if (not (and (numberp height) (<= height 0)))
        plist
      (while plist
        (unless (eq (car plist) :height)
          (push (car plist) out)
          (push (cadr plist) out))
        (setq plist (cddr plist)))
      (setq plist (nreverse out))
      (when (and stock (zerop (% (length plist) 2)))
        (setq plist (append plist (list :height stock))))
      plist)))

(defun my/face-attrs-fix (face attrs)
  "Return ATTRS with every non-positive height repaired.
ATTRS is either a plist or (inside a defface spec) a list of plists."
  (cond
   ((null attrs) attrs)
   ((keywordp (car attrs)) (my/face-plist-fix-height face attrs))
   (t (mapcar (lambda (a)
                (if (and (consp a) (keywordp (car a)))
                    (my/face-plist-fix-height face a)
                  a))
              attrs))))

(defun my/face-attrs-bad-p (attrs)
  "Return non-nil when ATTRS carries a non-positive :height."
  (catch 'bad
    (cond
     ((null attrs) nil)
     ((keywordp (car attrs))
      (let ((h (plist-get attrs :height)))
        (when (and (numberp h) (<= h 0)) (throw 'bad t))))
     (t (dolist (a attrs)
          (when (my/face-attrs-bad-p a) (throw 'bad t)))))
    nil))

(defun my/face-spec-fix (face spec)
  "Return SPEC (a defface spec) with every non-positive :height repaired."
  (mapcar (lambda (entry) (cons (car entry) (my/face-attrs-fix face (cdr entry))))
          spec))

(defun my/face-spec-broken-p (spec)
  "Return non-nil when SPEC carries a non-positive :height."
  (catch 'bad
    (dolist (entry spec)
      (when (my/face-attrs-bad-p (cdr entry)) (throw 'bad t)))
    nil))

(defun my/face-poison-log (&rest args)
  "Append ARGS as one line of `my/face-poison-log-file'.  Never signals."
  (ignore-errors
    (with-temp-buffer
      (insert (format-time-string "[%F %T] ") (apply #'format args) "\n")
      (append-to-file (point-min) (point-max) my/face-poison-log-file))))

(defun my/heal-face-specs (&rest _args)
  "Repair every face whose stored defface spec has a non-positive :height.
Accepts any ARGS: also runs from `after-load-functions', which calls its
functions with the name of the file just loaded.  Returns the repaired faces.
Only the stored spec is touched -- see the note above about never
re-applying, and never calling `face-spec-set' here."
  (let ((healed nil))
    (dolist (face (face-list))
      (let ((spec (get face 'face-defface-spec)))
        (when (and spec (my/face-spec-broken-p spec))
          (let ((new (my/face-spec-fix face spec)))
            (put face 'face-defface-spec new)
            (push face healed)
            (my/face-poison-log "healed %s\n    old: %S\n    new: %S"
                                face spec new)))))
    healed))

(defun my/face-poison-watch (orig face &rest args)
  "Log a backtrace when ORIG leaves FACE's stored spec broken.
ORIG is `face-spec-set' or `custom-declare-face'; ARGS are its arguments."
  (prog1 (apply orig face args)
    (let ((spec (get face 'face-defface-spec)))
      (when (and spec (my/face-spec-broken-p spec))
        (my/face-poison-log "POISONED STORE of %s by %S %S\n%s"
                            face orig args
                            (ignore-errors (backtrace-to-string 40)))))))

;; heal what is already broken in this session, before installing the hooks
(my/heal-face-specs)

;; frame creation is the point of no return: heal BEFORE the frame is built
(add-hook 'before-make-frame-hook #'my/heal-face-specs)
(add-hook 'after-load-functions #'my/heal-face-specs) ; lazy libs
(add-hook 'after-init-hook #'my/heal-face-specs)
(add-hook 'server-after-make-frame-hook #'my/heal-face-specs) ; late writers
(run-with-idle-timer 5 t #'my/heal-face-specs)               ; minutes later

(dolist (fn '(face-spec-set custom-declare-face))
  (unless (advice-member-p #'my/face-poison-watch fn)
    (advice-add fn :around #'my/face-poison-watch)))

;;; ---------------------------------------------------------------
;;; Footer
;;; ---------------------------------------------------------------

(provide 'init)

;;; init.el ends here
