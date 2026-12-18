;;; -*- lexical-binding: t; -*-
(add-hook 'LaTeX-mode-hook 'my-latex-mode-setup)
(add-hook 'after-init-hook 'global-company-mode)
(add-hook 'before-save-hook 'whitespace-cleanup)
(add-hook 'c-mode 'my-add-hook-c-mode)

(require 'package)
(dolist (elem '(("melpa" . "https://melpa.org/packages/")
		("org" . "https://elpa.gnu.org/packages/")))
  (add-to-list 'package-archives elem t))
(package-initialize)
(unless package-archive-contents (package-refresh-contents))
(unless (package-installed-p 'use-package)
  (package-install 'use-package))
(require 'use-package)
(setq use-package-always-ensure t)

(use-package ispell)
(use-package auctex)
(use-package lsp-mode)
(use-package magit)
(use-package avy)
(use-package company-math)
(use-package company)
(company-mode 1)
(defun my-latex-mode-setup ()
  (setq-local company-backends
	      (append '((company-math-symbols-latex
			 company-math-symbols-unicode
			 company-latex-commands))
		      company-backends)))
(use-package vertico)
(vertico-mode 0)
(use-package ranger)
(ranger-override-dired-mode t)
(use-package projectile)
(projectile-mode 1)
(define-key projectile-mode-map (kbd "C-c p") 'projectile-command-map)

(use-package ivy
  :diminish
  :bind (("C-s" . swiper)
	 :map ivy-minibuffer-map
	 ("TAB" . ivy-alt-done)
	 ("C-l" . ivy-alt-done)
	 ("C-j" . ivy-next-line)
	 ("C-k" . ivy-previous-line)
	 :map ivy-switch-buffer-map
	 ("C-k" . ivy-previous-line)
	 ("C-l" . ivy-done)
	 ("C-d" . ivy-switch-buffer-kill)
	 :map ivy-reverse-i-search-map
	 ("C-k". ivy-previous-line)
	 ("C-d". ivy-previous-i-search-kill))
  :init (ivy-mode 1))
(setq ivy-use-selectable-prompt t)
(global-set-key (kbd "<escape>") 'keyboard-escape-quit)
(use-package doom-modeline
  :init
  (doom-modeline-mode 1))
(use-package nerd-icons
  :custom
  (nerd-icons-font-family "Symbols Nerd Font Mono"))
;; Linux/macOS/BSDs
(when (member system-type '(gnu gnu/linux gnu/kfreebsd darwin))
  (unless (find-font (font-spec :name "Symbols Nerd Font Mono"))
    (nerd-icons-install-fonts t)))

;; Windows
(when (string-equal system-type 'windows-nt)
  (unless (find-font (font-spec :name "Symbols Nerd Font Mono"))
    (nerd-icons-install-fonts "c:/Users/OY-local/Desktop/")))
(use-package gnuplot)

;; indent-tabs-mode is still actived
;; solution needed
(defun my-add-hook-c-mode () (setq-local indent-tabs-mode nil))
(electric-pair-mode 1)
(menu-bar-mode 0)
(setq inhibit-startup-message t)
(setq visible-bell t)
(setq doc-view-resolution 300)
(scroll-bar-mode 0)
(tool-bar-mode 0)
(tooltip-mode -1)
(set-fringe-mode 10)
(line-number-mode 1)
(setq display-line-numbers-type 'relative)
(global-display-line-numbers-mode 1)
(add-hook 'pdf-view-mode-hook (lambda () (display-line-numbers-mode -1)))

(use-package pdf-tools
  :config
  (pdf-tools-install)
  (setq auto-mode-alist
	(append '(("\\.pdf\\'" . pdf-view-mode))
		(assq-delete-all "\\.pdf\\'" auto-mode-alist)))
  (with-eval-after-load 'pdf-view
    (define-key pdf-view-mode-map (kbd "C-s") 'isearch-forward)
    (define-key pdf-view-mode-map (kbd "C-r") 'isearch-backward)))

(use-package doom-themes
  :custom
  (doom-themes-enable-bold t)
  (doom-themes-enable-italic t)
  :config
  (load-theme 'doom-dracula t))

(set-face-attribute 'default nil :height 150)
(global-set-key (kbd "C-+") 'text-scale-increase)
(global-set-key (kbd "C--") 'text-scale-decrease)

(global-set-key (kbd "C-c s") 'evil-avy-goto-char-2)
(setq evil-want-C-u-scroll t)
(setq evil-undo-system 'undo-redo)
(use-package evil
  :config
  (evil-mode 1))
(use-package gptel
  :init
  (setq gptel-highlight-mode t)
  :config
  (setq gptel-default-mode 'org-mode)
  (gptel-make-anthropic "Claude" :stream t :key gptel-api-key)
  (gptel-make-openai "ChatGPT" :stream t :key gptel-api-key))
(global-set-key (kbd "C-c g") #'gptel-send)
(global-set-key (kbd "C-c m") #'gptel-menu)

(defun my/copy-password (host user)
  "Look up a password via auth-source, copy it, and clear it after 15 seconds."
  (interactive "sHost: \nsUser: ")
  (let* ((match (car (auth-source-search :host host :user user :require '(:secret))))
	 (secret-func (plist-get match :secret))
	 (password (if (functionp secret-func) (funcall secret-func) secret-func)))
    (if password
	(progn
	  (kill-new password)
	  (message "Password copied! Clipboard will clear in 15 seconds.")
	  ;; Clear the clipboard after 15 seconds
	  (run-with-timer 15 nil
			  (lambda (expected-pass)
			    ;; Only clear if the user hasn't copied something else since
			    (when (string= (current-kill 0 t) expected-pass)
			      (kill-new "")
			      (message "Clipboard cleared for security.")))
			  password))
      (error "No password found for %s (%s)" host user))))


;; add evil snipe
(org-babel-do-load-languages 'org-babel-load-languages '((latex . t)
							 (python . t)))

(setq python-shell-interpreter-args "-m IPython")

(if (eq system-type 'windows-nt)
    (dolist (item '("d:/hunspell/bin" "c:/msys64/mingw64/bin" "c:/msys64/usr/bin"))
      (add-to-list 'exec-path item)))

(setq ispell-program-name (locate-file "hunspell"
				       exec-path exec-suffixes 'file-executable-p))
(setq ispell-local-dictionary-alist '(
				      (nil
				       "[[:alpha:]]"
				       "[^[:alpha:]]"
				       "[']"
				       t
				       ("-d" "en_US" "-p" "D:\\hunspell\\share\\hunspell\\personal.en")
				       nil
				       iso-8859-1)

				      ("american"
				       "[[:alpha:]]"
				       "[^[:alpha:]]"
				       "[']"
				       t
				       ("-d" "en_US" "-p" "D:\\hunspell\\share\\hunspell\\personal.en")
				       nil
				       iso-8859-1)
				      ("deutsch"
				       "[[:alpha:]ÄÖÜéäöüß]"
				       "[^[:alpha:]ÄÖÜéäöüß]"
				       "[']"
				       t
				       ("-d" "de_DE_frami" "-p"
					"D:\\hunspell\\share\\hunspell\\personal.de")
				       nil
				       iso-8859-1)
				      ))

(require 'ispell)

(add-to-list 'load-path "d:\\EmacsPackages")
(setq geiser-guile-binary "d:/msys64/usr/bin/guile.exe")
(use-package winum
  :init
  :config
  (winum-mode 1)
  (with-eval-after-load 'evil
    (define-key evil-window-map (kbd "1") 'winum-select-window-1)
    (define-key evil-window-map (kbd "2") 'winum-select-window-2)
    (define-key evil-window-map (kbd "3") 'winum-select-window-3)
    (define-key evil-window-map (kbd "4") 'winum-select-window-4)
    (define-key evil-window-map (kbd "5") 'winum-select-window-5)
    (define-key evil-window-map (kbd "6") 'winum-select-window-6)
    (define-key evil-window-map (kbd "7") 'winum-select-window-7)
    (define-key evil-window-map (kbd "8") 'winum-select-window-8)
    (define-key evil-window-map (kbd "9") 'winum-select-window-9)))

(use-package olivetti
  :config
  (add-hook 'olivetti-mode-on-hook (lambda () (olivetti-set-width 100))))
(global-set-key (kbd "C-c o") #'olivetti-mode)

(use-package org-present)
(global-set-key (kbd "C-c i") #'org-present)
(global-set-key (kbd "C-<") #'org-present-prev)
(global-set-key (kbd "C->") #'org-present-next)

;; does not work, delete c-eldoc in the future, keep here only for reference
;; (require 'c-eldoc)
;; (add-hook 'c-mode-hook 'c-turn-on-eldoc-mode)
;; (add-hook 'c++-mode-hook 'c-turn-on-eldoc-mode)

(global-visual-line-mode 1)
(setq gdb-many-windows t)
(setq gdb-show-main t)

(defun kill-other-buffers ()
  "Kill all other buffers."
  (interactive)
  (mapc 'kill-buffer (delq (current-buffer) (buffer-list))))

;; (use-package all-the-icons
;;   :if (display-graphic-p))
;; (use-package nerd-icons)

;; org mode
(global-set-key (kbd "C-c a") 'org-agenda)
(global-set-key (kbd "C-c c") 'org-capture)
(setq org-capture-templates
      '(("o" "Onetime" entry (file+headline "~/org/agenda.org" "Onetime")
	 "* TODO %?\n %i\n %a")
	("r" "Recurrent" entry (file+headline "~/org/agenda.org" "Recurrent")
	 "* TODO %?\n %i\n %a")))
(setq org-agenda-exporter-settings
	'((ps-print-color-p 'black-white)))
(setq org-image-actual-width 1000)

(defun my/org-latex-preview-scale-from-font ()
  "Set LaTeX preview scale based on current buffer font size and text scale."
  (let* ((base-height (face-attribute 'default :height nil 'default))
	 (text-scale (if (bound-and-true-p text-scale-mode)
			 text-scale-mode-amount
		       0))
	 ;; `text-scale-mode-amount` is in steps of 10%.
	 (effective-height (* base-height (expt 1.1 text-scale)))
	 (scale (* 1.0 (/ (float effective-height) 100.0))))
    (setq-local org-format-latex-options
		(plist-put org-format-latex-options :scale scale))))

(defun my/org-latex-preview-advice (&rest _)
  (my/org-latex-preview-scale-from-font))

(advice-add 'org-latex-preview :before #'my/org-latex-preview-advice)

(setq make-backup-files nil)

;; tags
(setq path-to-ctags "c:/cygwin64/bin/ctags.exe")

(defun create-tags (dir-name)
  "Create tags file."
  (interactive "DDirectory: ")
  (shell-command
   (format "%s -f TAGS -e -R %s" path-to-ctags (directory-file-name dir-name))))
;; copy TAGS file to root directory after creation and execute visit-tags-table

;; Windows
(when (string-equal system-type 'windows-nt)
  (let ((gpg-dir "C:/Program Files/GnuPG/bin"))
    (setq epg-gpg-program (concat gpg-dir "/gpg.exe"))
    (setq exec-path
	  (cons gpg-dir (delete gpg-dir exec-path)))
    (setenv "PATH" (concat gpg-dir ";" (getenv "PATH")))))
