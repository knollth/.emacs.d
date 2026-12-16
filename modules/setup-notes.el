;;; -*- lexical-binding: t -*-

;; Layout:
;;   ~/org/notes/         denote + org-roam (all knowledge: math, eng, uni, ...)
;;     ~/org/notes/journal/     dailies: dump zone, triaged in the evening;
;;                              no :ID: -> never roam nodes (see denote-roam)
;;     ~/org/notes/assets/      babel outputs, pasted/snipped images
;;     ~/org/notes/attachments/ org-attach (C-c C-a): id-hashed per-note files
;;   ~/org/finances/      plain org files, scanned by nothing
;; Todos/deadlines live in Radicale (CalDAV), not in org.

;; Nothing loads at startup: packages are installed, options are set,
;; keys are bound to autoloaded commands.  The whole stack (org,
;; denote, org-roam, denote-roam) loads on first use.

;; ================ Paths (all derived from $ORG) ================

(defconst my/org-root
  (file-name-as-directory
   (expand-file-name (or (getenv "ORG") "~/org")))
  "Org root directory, taken from $ORG (falls back to ~/org).")

(defalias 'my/org (getenv "ORG"))

(defconst my/notes-dir       (file-name-concat my/org-root "notes/"))
(defconst my/journal-dir     (file-name-concat my/notes-dir "journal/"))
(defconst my/assets-dir      (file-name-concat my/notes-dir "assets/"))
(defconst my/attachments-dir (file-name-concat my/notes-dir "attachments/"))

(dolist (dir (list my/notes-dir
		   my/journal-dir
                   my/assets-dir
		   my/attachments-dir))
  (make-directory dir t))

;; ================ Keybindings (autoloaded, load on first press) ================

(keymap-global-set "C-c n j" #'denote-journal-new-or-existing-entry)
(keymap-global-set "C-c n i" #'denote-roam-insert-or-create-node)
(keymap-global-set "C-c n o" #'denote-roam-find-or-create-node)
(keymap-global-set "C-c n u" #'denote-roam-dired-unlinked)

; ---- Build with tectonic (C-c C-e l p) ----
; Add to your init file. Tectonic runs bibtex and reruns as needed by itself:
;   (setq org-latex-pdf-process '("tectonic -X compile --outdir=%o %f"))

;; ================ Helpers ================

(defun my/org-snip ()
  "Snip a screen region with slurp+grim and insert it as an image link.
When the tools are missing or fail (e.g. GNOME's compositor lacks
wlr-screencopy), fall back gracefully: use your desktop snip tool and
paste with \\[yank-media] (C-c n p) instead."
  (interactive)
  (unless (derived-mode-p 'org-mode)
    (user-error "Not in an org buffer"))
  (let ((path (file-name-concat
	       my/assets-dir
               (format-time-string "clipboard-%Y%m%dT%H%M%S.png"))))
    (if (and (executable-find "grim") (executable-find "slurp")
             (= 0 (call-process "sh" nil nil nil "-c"
                    (format "grim -g \"$(slurp)\" %s"
                            (shell-quote-argument path)))))
        (progn (insert (org-link-make-string (concat "file:" path)))
               (org-display-inline-images))
      (message "snip unavailable here - use your desktop snip tool, then C-c n p"))))


;; ================ Install (no loading) ================

(straight-use-package 'org)
(straight-use-package 'denote)
(straight-use-package 'denote-journal)
(straight-use-package 'org-roam)
(straight-use-package
 '(denote-roam :type git :host github :repo "knollth/denote-roam"))

;; ================ Options (set BEFORE anything loads) ================


(setopt org-directory my/org-root
        org-edit-src-content-indentation 1
        org-export-babel-evaluate nil
        org-image-actual-width nil
	
        denote-directory my/notes-dir
        denote-known-keywords '("emacs" "work" "idea" "math" "uni")
        denote-infer-keywords t
        denote-sort-keywords t
        denote-prompts '(title keywords)
        denote-journal-directory my/journal-dir
	
        org-roam-db-location (file-name-concat my/notes-dir "org-roam.db")
        denote-roam-directory my/notes-dir)

;; ================ First-use activation ================
(require 'org-roam)
(require 'denote)
(require 'denote-roam)

(denote-roam-mode 1)
(org-roam-db-autosync-mode 1)
(org-roam-db-sync)

(with-eval-after-load 'org
  (require 'ox-md)
  (setopt org-babel-load-languages '((emacs-lisp . t)
				     (shell . t)
				     (dot . t))
          org-confirm-babel-evaluate nil
          org-attach-id-dir my/attachments-dir
          org-yank-image-save-method my/assets-dir)

  (keymap-set org-mode-map "C-c n p" #'yank-media)

  (setopt org-latex-preview-mode-display-live t
          org-latex-preview-mode-update-delay 0.3
          org-latex-preview-process-precompile t
          org-latex-preview-numbered t
          org-latex-pdf-process '("tectonic -X compile --outdir=%o %f")
          org-latex-preview-appearance-options
	  '(:foreground default
			:background default
			:zoom 1.4
			:html-scale 1.0))
  (add-hook 'org-mode-hook #'org-latex-preview-mode))


(provide 'setup-notes)
;;; setup-notes.el ends here
