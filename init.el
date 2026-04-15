;;; init.el --- Dave's Professional Dvorak/TypeScript Environment

;; ==========================================
;; 1. PATH & SHELL (The Foundation)
;; ==========================================
(add-to-list 'exec-path "/Users/dave_cockrell/.local/share/nvim/mason/bin")
(setenv "PATH" (concat "/Users/dave_cockrell/.local/share/nvim/mason/bin:" (getenv "PATH")))

(use-package exec-path-from-shell
  :ensure t
  :if (memq window-system '(mac ns x))
  :config
  (exec-path-from-shell-initialize))

;; ==========================================
;; 2. SYSTEM, UI & THEME (Clean & Fast)
;; ==========================================
(setq mac-right-control-modifier 'super) 
(setq ns-right-control-modifier 'super)  
(setq mac-option-modifier 'meta)
(setq ns-option-modifier 'meta)

(setq-default indent-tabs-mode nil) ; Use spaces, not tabs
(setq ring-bell-function 'ignore)   ; Silence!
(setq scroll-margin 8)              
(setq inhibit-startup-screen t)

(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)
(global-display-line-numbers-mode 1)
(electric-pair-mode 1)
(global-auto-revert-mode t)

;; --- Contain the Litter (Backups & Auto-saves) ---
(setq backup-directory-alist `(("." . ,(expand-file-name "backups" user-emacs-directory))))
(setq auto-save-file-name-transforms `((".*" ,(expand-file-name "auto-save-list/" user-emacs-directory) t)))
(make-directory (expand-file-name "backups" user-emacs-directory) t)
(make-directory (expand-file-name "auto-save-list" user-emacs-directory) t)

;; Bootstrap use-package
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)
(unless (package-installed-p 'use-package)
  (package-refresh-contents)
  (package-install 'use-package))

;; --- Visual Theme ---
(use-package doom-themes
  :ensure t
  :config
  (setq doom-themes-enable-bold t    
        doom-themes-enable-italic t) 
  (load-theme 'doom-one t)
  (doom-themes-visual-bell-config))

;; The "Cheat Sheet" Menu
(use-package which-key
  :ensure t
  :init (which-key-mode))
;; ==========================================
;; THE DASHBOARD (Recent Files & Projects)
;; ==========================================
(require 'recentf)
(recentf-mode 1)
(setq recentf-max-menu-items 25)
(setq recentf-max-saved-items 25)

(use-package dashboard
  :ensure t
  :config
  (dashboard-setup-startup-hook)
  (setq dashboard-startup-banner 'logo) ; Shows the Emacs logo
  (setq dashboard-center-content t)     ; Centers the lists
  (setq dashboard-items '((recents  . 5)
                          (projects . 5)))
  (setq initial-buffer-choice (lambda () (get-buffer-create "*dashboard*"))))
;; ==========================================
;; 3. PROJECT & WORKSPACE MANAGEMENT
;; ==========================================
(use-package projectile
  :ensure t
  :init (projectile-mode +1)
  :config
  (setq projectile-project-search-path '(("~/Projects/IO" . 1) ("~/Projects/OSS" . 1)))
  (setq projectile-indexing-method 'alien)
  (setq projectile-sort-order 'recentf))

(use-package perspective
  :ensure t
  :init
  (setq persp-mode-prefix-key (kbd "C-x x"))
  (persp-mode +1)
  :config
  (setq persp-sort 'created))

;; This is the "glue" that makes Projectile and Perspective talk
(use-package persp-projectile
  :ensure t
  :config
  (defun my/persp-switch-and-anchor-dir ()
    "Switch workspace and forcefully anchor the project root directory."
    (let ((proj-root (projectile-project-root))
          (proj-name (projectile-project-name)))
      (persp-switch proj-name)
      (setq default-directory proj-root)
      (call-interactively 'projectile-find-file)))
  (setq projectile-switch-project-action 'my/persp-switch-and-anchor-dir))

;; ==========================================
;; 4. THE "MINAD" STACK (Search & UI)
;; ==========================================
(use-package vertico :ensure t :init (vertico-mode))
(use-package orderless :ensure t :custom (completion-styles '(orderless basic)))
(use-package marginalia :ensure t :init (marginalia-mode))
(use-package consult :ensure t)
(use-package ace-window 
  :ensure t 
  :config (setq aw-keys '(?1 ?2 ?3 ?4 ?5 ?6 ?7 ?8 ?9)))

;; ==========================================
;; 5. TYPESCRIPT, LSP, & LINTING
;; ==========================================
(use-package treesit
  :ensure nil
  :config
  (setq treesit-font-lock-level 4)
  (add-to-list 'auto-mode-alist '("\\.ts\\'" . typescript-ts-mode))
  (add-to-list 'auto-mode-alist '("\\.tsx\\'" . tsx-ts-mode))
  (setq major-mode-remap-alist
        '((typescript-mode . typescript-ts-mode)
          (tsx-mode . tsx-ts-mode)
          (javascript-mode . js-ts-mode))))

(use-package flycheck 
  :ensure t 
  :init (global-flycheck-mode))

(use-package apheleia
  :ensure t
  :init (apheleia-global-mode +1))

(use-package lsp-mode
  :ensure t
  :hook ((typescript-ts-mode . lsp-deferred)
         (tsx-ts-mode . lsp-deferred)
         (lsp-mode . lsp-enable-which-key-integration))
  :config
  (setq lsp-enable-on-type-formatting nil)
  (setq lsp-enable-formatting nil)
  (setq lsp-headerline-breadcrumb-enable nil)
  (setq lsp-diagnostics-provider :flycheck)
  (setq lsp-typescript-preferences-import-module-specifier "project-relative")
  
  ;; --- MONSTER IMPORT PROTECTION ---
  (add-to-list 'lsp-file-watch-ignored-directories "[/\\\\]\\.config/emacs/backups$")
  (setq lsp-ignored-resources '(".config/emacs/backups" "node_modules" ".git")))

;; ==========================================
;; 6. EVIL MODE
;; ==========================================
(use-package evil
  :ensure t
  :init
  (setq evil-want-integration t)
  (setq evil-want-keybinding nil)
  :config
  (evil-mode 1))

(use-package evil-collection :after evil :ensure t :config (evil-collection-init))

;; ==========================================
;; 7. KEYBINDINGS (Space Leader + Kinesis Nav)
;; ==========================================
(use-package general
  :ensure t
  :config
  (general-create-definer my/leader-keys
    :states '(normal visual)
    :keymaps 'override
    :prefix "SPC"
    :global-prefix "C-SPC")

  (my/leader-keys
    "p" 'projectile-command-map
    "f" 'my/smart-find-file
    "b" 'consult-buffer
    "g" 'magit-status
    "w" 'persp-list-buffers
    "[" 'persp-prev
    "]" 'persp-next
    "a" 'lsp-execute-code-action
    "e" 'consult-lsp-diagnostics
    "." 'lsp-find-definition
    "c" (lambda () (interactive) (find-file user-init-file))
    "r" (lambda () (interactive) (load-file user-init-file))
    "q q" 'save-buffers-kill-emacs
    
    ;; Search Group
    "s"   '(:ignore t :which-key "search")
    "s p" 'project-find-regexp
    "s s" 'consult-line

    "o"   '(:ignore t :which-key "org")
    "o c" 'org-capture
    "o a" 'org-agenda
    )

  (general-define-key
   :keymaps 'override
   "s-d" 'backward-char "s-n" 'forward-char "s-h" 'previous-line "s-t" 'next-line
   "s-D" 'backward-word "s-N" 'forward-word "s-H" 'backward-paragraph "s-T" 'forward-paragraph
   "s-RET" 'my/open-line-below
   "s-O" 'my/open-line-above
   "s-o" 'ace-window
   "s-0" 'delete-window
   "s-1" 'delete-other-windows))

;; ==========================================
;; 8. TOOLS & CUSTOM FUNCTIONS
;; ==========================================
(use-package magit :ensure t)

(defun my/smart-find-file ()
  "Find file in project if possible, otherwise anywhere."
  (interactive)
  (if (projectile-project-p)
      (projectile-find-file)
    (call-interactively 'find-file)))

(defun my/open-line-below ()
  (interactive)
  (end-of-line)
  (newline-and-indent))

(defun my/open-line-above ()
  (interactive)
  (beginning-of-line)
  (open-line 1)
  (indent-according-to-mode))

(global-set-key (kbd "C-x C-f") 'my/smart-find-file)

;; ==========================================
;; 9. ORG MODE & PRODUCTIVITY
;; ==========================================
(use-package org
  :ensure t
  :config
  (setq org-hide-leading-stars t)
  (setq org-startup-truncated nil)
  
  ;; 1. Where do things go?
  (setq org-directory "~/Projects/Notes")
  (setq org-default-notes-file (concat org-directory "/inbox.org"))
  
  ;; 2. Custom TODO states
  (setq org-todo-keywords
        '((sequence "TODO(t)" "IN-PROGRESS(i)" "|" "DONE(d)")))

  ;; 3. The Capture Templates
  (setq org-capture-templates
        '(("t" "Task (Out of the woodwork)" entry (file "inbox.org")
           "* TODO %?\n  Captured: %U")
          
          ("m" "Meeting Idea" entry (file "inbox.org")
           "* IDEA %? :meeting:\n  Captured: %U")
          
          ("p" "Pain Point / Fix" entry (file "inbox.org")
           "* TODO Fix: %? :painpoint:\n  Captured: %U\n  Context: %a"))))

(add-hook 'org-mode-hook 'visual-line-mode)
