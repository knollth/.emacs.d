;;; setup-project.el --- project.el (C-x p) -*- lexical-binding: t -*-

;; The C-x p p menu is built from `project-switch-commands'.  An entry
;; with no explicit key uses the key the command has in
;; `project-prefix-map', so a rebinding here changes both C-x p <key>
;; and the switch menu.

(with-eval-after-load 'project
  (keymap-set project-prefix-map "g" #'consult-git-grep)       ; was project-find-regexp
  (keymap-set project-prefix-map "b" #'consult-project-buffer) ; was project-switch-to-buffer
  (keymap-set project-prefix-map "m" #'magit-project-status)
  (setopt project-switch-commands
          '((project-find-file "Find file")
            (consult-git-grep "git grep")
            (consult-project-buffer "Buffer")
            (project-find-dir "Directory")
            (magit-project-status "Magit")
            (project-eshell "Eshell")
            (project-any-command "Other"))))

(provide 'setup-project)
;;; setup-project.el ends here
