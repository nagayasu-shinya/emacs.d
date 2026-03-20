;; init.el --- 個人用 init.el -*- coding: utf-8; lexical-binding: t -*-
;;; Commentary:
;; 個人用の init.el
;;
;; 前提コマンド (あると有効化される機能):
;; - rg, fd: consult の検索/ファイル探索
;; - clangd: C/C++ の Eglot
;; - basedpyright-langserver | pyright-langserver | pylsp: Python の Eglot
;; - shellcheck, hadolint, yamllint, actionlint, ruff,
;;   markdownlint-cli2, oelint-adv: Flycheck 連携
;; - cmigemo: 日本語インクリメンタル検索
;;
;; 任意の前提:
;; - Bizin Gothic Discord NF: デフォルトフォントに適用
;; - git-crypt で private-init.el を復号する場合は事前に unlock しておく
;;
;; メモ:
;; - コマンド未導入でも init は起動可能 (該当機能のみ自動で無効化)
;;
;; 参考サイト
;; - https://emacs.rubikitch.com/
;; - https://hangstuck.com/
;; - https://www.emacswiki.org/emacs/ElispAreaConventions
;; - https://raw.githubusercontent.com/github/gitignore/main/Global/Emacs.gitignore
;; - https://github.com/purcell/emacs.d/blob/master/init.el
;;
;; 参考書籍
;; - 改訂新板 Emacs 実践入門
;;
;; Copyright (C) 2016 NAGAYASU Shinya, all rights reserved.
;;
;;; Code:

;; =============================================================================
;; パッケージ管理.
;; =============================================================================
;; リポジトリを追加.
(setq package-archives
      '(("gnu" . "https://elpa.gnu.org/packages/")
        ("melpa" . "https://melpa.org/packages/")
        ("org" . "https://orgmode.org/elpa/")))

;; use-package 初期化.
(require 'package)
(package-initialize)
(unless (package-installed-p 'use-package)
  (package-refresh-contents)
  (package-install 'use-package))

(eval-when-compile (require 'use-package))
(setq use-package-always-ensure t)

;; =============================================================================
;; 個人設定の読み込み.
;; =============================================================================
;; ~/.emacs.d/elisp ディレクトリを load-path に追加.
(add-to-list 'load-path (expand-file-name "elisp" user-emacs-directory))

;; custom.el をロード (M-x customize-save などで作成される)
(setq custom-file (expand-file-name "elisp/custom.el" user-emacs-directory))
(when (file-exists-p custom-file)
  (load custom-file))

;; 機密情報をロード. 存在しない場合や、復号できずにエラーになる場合は無視する.
;; git-cryptで復号できずに (void-variable GITCRYPT) エラーになる場合のみ無視する.
;; それ以外のエラー（ファイル内の構文ミスなど）は通常通りエラーとして報告する.
(condition-case err
    (require 'private-init nil t)
  (error
   (if (equal err '(void-variable GITCRYPT))
       (message "Skipping private-init.el due to git-crypt being locked.")
     (signal (car err) (cdr err)))))

;; =============================================================================
;; 基本設定.
;; =============================================================================
;; -----------------------------------------------------------------------------
;; 起動と基本挙動.
;; -----------------------------------------------------------------------------
(setq initial-scratch-message nil     ; scratch buffer のメッセージを空にする
      visible-bell t                  ; Beep をビジュアルに設定
      frame-title-format "%f"         ; タイトルバーにファイルのフルパスを表示
      bidi-display-reordering nil     ; 双方向テキスト処理を無効化し高速化
      confirm-kill-emacs 'y-or-n-p)   ; 終了時に確認する

;; -----------------------------------------------------------------------------
;; 表示とキーバインド.
;; -----------------------------------------------------------------------------
;; モードライン.
(column-number-mode t)
(size-indication-mode t)
(display-time-mode t)
(display-battery-mode t)
(setq display-time-day-and-date t
      display-time-24hr-format t)

;; C-h を <DEL> にする.
(define-key key-translation-map (kbd "C-h") (kbd "<DEL>"))

;; Ctrl + マウスホイールでフォントサイズ変更.
(global-set-key (kbd "<C-wheel-up>") 'text-scale-increase)
(global-set-key (kbd "<C-wheel-down>") 'text-scale-decrease)

;; 折り返しトグルコマンド.
(global-set-key (kbd "C-c l") 'toggle-truncate-lines)

;; -----------------------------------------------------------------------------
;; 編集スタイル.
;; -----------------------------------------------------------------------------
;; 行末空白の可視化はコード系バッファに限定する.
(add-hook 'prog-mode-hook (lambda () (setq show-trailing-whitespace t)))
(add-hook 'conf-mode-hook (lambda () (setq show-trailing-whitespace t)))

;; インデント設定.
(setq-default c-basic-offset 4
              tab-width 4
              indent-tabs-mode nil) ; タブの代わりにスペースを使う.

;; .editorconfig を反映
(use-package editorconfig
  :config
  (editorconfig-mode 1))

;; Scratch バッファを Lisp ではなくプレーンテキストにする.
(setq initial-major-mode 'fundamental-mode)

;; -----------------------------------------------------------------------------
;; 環境連携とバッファ管理.
;; -----------------------------------------------------------------------------
;; Mac での PATH 設定を引き継ぐ.
(use-package exec-path-from-shell
  :if (eq system-type 'darwin)
  :config (exec-path-from-shell-initialize))

;; バッファ名の重複回避
(use-package uniquify
  :ensure nil ; built-in
  :config
  (setq uniquify-buffer-name-style 'post-forward-angle-brackets
        uniquify-ignore-buffers-re "*[^*]+*"))

;; =============================================================================
;; 入力環境.
;; =============================================================================
;; -----------------------------------------------------------------------------
;; 入力メソッド.
;; -----------------------------------------------------------------------------
(use-package mozc
  :init
  (setq default-input-method "japanese-mozc")
  (prefer-coding-system 'utf-8))

;; Windows IME 設定.
(use-package w32-ime
  :if (eq system-type 'windows-nt)
  :hook ((w32-ime-on . (lambda () (set-cursor-color "coral4")))
         (w32-ime-off . (lambda () (set-cursor-color "white")))
         (minibuffer-setup . deactivate-input-method)
         (isearch-mode . (lambda ()
                           (deactivate-input-method)
                           (setq w32-ime-composition-window (minibuffer-window))))
         (isearch-mode-end . (lambda () (setq w32-ime-composition-window nil))))
  :config
  (setq default-input-method "W32-IME")
  (setq-default w32-ime-mode-line-state-indicator "[--]")
  (setq w32-ime-mode-line-state-indicator-list '("[--]" "[あ]" "[--]"))
  (w32-ime-initialize))

;; -----------------------------------------------------------------------------
;; 日本語検索.
;; -----------------------------------------------------------------------------
;; cmigemo設定
(use-package migemo
  :if (executable-find "cmigemo")
  :config
  (setq migemo-dictionary
        (cond ((eq system-type 'windows-nt) (concat (file-name-directory (executable-find "cmigemo")) "dict/utf-8/migemo-dict"))
              ((eq system-type 'gnu/linux)  "/usr/share/cmigemo/utf-8/migemo-dict")))
  (when (file-exists-p migemo-dictionary)
    (setq migemo-command "cmigemo"
          migemo-options '("-q" "-e")
          migemo-coding-system 'utf-8-unix)
    (migemo-init)))

;; =============================================================================
;; テーマとフォント, 見た目の設定.
;; =============================================================================
(use-package hc-zenburn-theme
  :demand t
  :config
  (load-theme 'hc-zenburn t))

;; Bizin Gothic Nerd fonts.
(when (member "Bizin Gothic Discord NF" (font-family-list))
  (set-face-attribute 'default nil :family "Bizin Gothic Discord NF"))

;; 透過度の設定.
(when (display-graphic-p)
  (set-frame-parameter nil 'alpha '(95 . 90))
  (add-to-list 'default-frame-alist '(alpha . (95 . 90))))

(use-package doom-modeline
  :custom
  (doom-modeline-minor-modes nil)
  (doom-modeline-buffer-file-name-style 'truncate-with-project)
  :hook (after-init . doom-modeline-mode))

(use-package treemacs-nerd-icons
  :after treemacs
  :config (treemacs-load-theme "nerd-icons"))

;; 現在行をハイライト.
(use-package hl-line
  :ensure nil ; built-in
  :hook (after-init . global-hl-line-mode)
  :config
  ;; hc-zenburn 環境で見えにくいため現在行の背景を明示する.
  (set-face-attribute 'hl-line nil :background "#4a4a4a" :extend t))

;; 対応する括弧をハイライト.
(use-package paren
  :ensure nil ; built-in
  :hook (prog-mode . show-paren-mode)
  :config
  (setq show-paren-delay 0
        show-paren-style 'expression))

;; =============================================================================
;; 履歴・状態保存.
;; =============================================================================
;; ミニバッファ履歴を保存
(use-package savehist
  :ensure nil ; built-in
  :custom
  (history-delete-duplicates t)
  :hook (after-init . savehist-mode))

;; 最近開いたファイル履歴
(use-package recentf
  :ensure nil ; built-in
  :hook (after-init . recentf-mode)
  :custom
  (recentf-max-saved-items 1000)
  (recentf-max-menu-items 500)
  (recentf-auto-cleanup 'never)
  (recentf-save-file (expand-file-name "recentf" user-emacs-directory))
  (recentf-exclude
   '("/tmp/"
     "/ssh:"
     "/sudo:"
     "/\.cache/"
     "/elpa/"
     "/eln-cache/")))

;; カーソル位置を復元
(use-package saveplace
  :ensure nil ; built-in
  :hook (after-init . save-place-mode))

;; バックアップ・オートセーブファイル・ロックファイル設定
;; オートセーブファイルの作成場所をシステムの Temp ディレクトリに変更する.
;; ファイル名は例えば下記のようになる.
;; /tmp/#!home!shinya!.emacs.d!init.el#
(setq auto-save-file-name-transforms
  `((".*" ,temporary-file-directory t)))

;; バックアップファイルの作成場所をシステムの Temp ディレクトリに変更する.
;; ファイル名は例えば下記のようになる.
;; /tmp/!home!shinya!hoge.txt~
(setq backup-directory-alist
  `((".*" . ,temporary-file-directory)))

;; 複数個バックアップするようにしておく.
(setq version-control     t  ; 実行の有無.
  kept-new-versions   5  ; 最新の保持数.
  kept-old-versions   1  ; 最古の保持数.
  delete-old-versions t  ; 範囲外を削除.
  create-lockfiles nil)  ; ロックファイルを作成しない

;; undohistではなくundo-treeを使う.
(use-package undo-tree
  :config
  (global-undo-tree-mode 1)
  ;; カレントディレクトリに履歴ファイルを生成してしまうことがあるのを抑制.
  (setq undo-tree-history-directory-alist `(("." . ,(expand-file-name "undo-tree-history" user-emacs-directory))))
  (global-set-key (kbd "C-/") 'undo-tree-undo)  ; undo
  (global-set-key (kbd "M-/") 'undo-tree-redo)) ; redo

;; =============================================================================
;; 補完・検索.
;; =============================================================================
;; -----------------------------------------------------------------------------
;; 補完UI.
;; -----------------------------------------------------------------------------
;; キーバインド候補を表示
(use-package which-key
  :hook (after-init . which-key-mode)
  :custom
  (which-key-idle-delay 0.6))

(use-package vertico
  :init
  (vertico-mode)
  :custom
  (vertico-cycle t)   ; 候補の最後まで行ったら先頭に戻る.
  (vertico-count 20)  ; 表示される候補の数を設定.
  :bind (:map vertico-map
              ("RET" . vertico-directory-enter)
              ("TAB" . vertico-insert)
              ("<tab>" . vertico-insert))
  :config
  (custom-set-faces
   '(vertico-current ((t (:background "#6f5f7f" :foreground "#f0f0f0" :weight bold))))))

(use-package orderless
  :init
  (setq completion-styles '(orderless basic)
        completion-category-overrides '((file (orderless partial-completion))
                                        (buffer (orderless substring))
                                        (variable (orderless flex))
                                        (command (orderless flex)))))

;; バッファ内補完UI
(use-package corfu
  :init
  (global-corfu-mode)
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.2)
  (corfu-auto-prefix 2)
  (corfu-cycle t))

(use-package marginalia
  :after vertico
  :init
  (marginalia-mode))

;; -----------------------------------------------------------------------------
;; プロジェクト操作と検索.
;; -----------------------------------------------------------------------------
;; project.el を中心にしたキーバインド.
(use-package project
  :ensure nil ; built-in
  :bind (("C-x p p" . project-switch-project)
         ("C-x p f" . project-find-file)
         ("C-x p b" . consult-project-buffer)
         ("C-x p k" . project-kill-buffers))
  :custom
  (project-switch-commands
   '((project-find-file "Find file" ?f)
     (consult-project-buffer "Switch to buffer" ?b)
     (project-dired "Dired" ?d)
     (project-eshell "Eshell" ?e)
     (magit-project-status "Magit" ?g)
     (project-kill-buffers "Kill buffers" ?k)))
  (project-list-file (expand-file-name "projects" user-emacs-directory)))

(use-package consult
  :after vertico
  :hook (emacs-startup . consult-recent-file) ; 起動画面に最近開いたファイル一覧を表示.
  :preface
  (defun my-consult-file-search ()
    "Use consult-fd when fd exists, otherwise fallback to consult-find."
    (interactive)
    (if (executable-find "fd")
        (consult-fd)
      (consult-find)))
  :bind (("C-x C-b" . consult-buffer)
         ("C-x b" . consult-buffer)
         ("C-c r" . consult-recent-file)
         ;; 検索・ナビゲーション
         ("M-s h" . consult-history)
         ("M-s r" . consult-ripgrep)
         ("M-s c" . consult-line)
         ("C-x f" . my-consult-file-search)
         ("C-x r b" . consult-bookmark)
         ("M-g M-g" . consult-goto-line))
  :init
  (setq consult-completing-read-multiple-type nil)
  (setq consult-line-start-from-top nil)
  :config
  ;; ripgrep設定
  (when (executable-find "rg")
    (setq consult-ripgrep-args
          "rg --null --line-buffered --color=never --max-columns=1000 --path-separator / --smart-case --no-heading --with-filename --line-number"))
  ;; fd設定
  (when (executable-find "fd")
    (setq consult-fd-args "fd --hidden --follow --color=never --exclude .git")))

(use-package embark
  :bind (("C-." . embark-act))
  :init
  (setq prefix-arg-func-map (make-sparse-keymap)))

(use-package embark-consult
  :after (embark consult)
  :hook (embark-collect-mode . embark-consult-preview-mode))

;; =============================================================================
;; 開発環境設定.
;; =============================================================================
;; -----------------------------------------------------------------------------
;; モードライン/デバッグ補助.
;; -----------------------------------------------------------------------------

;; 現在の関数名をモードラインに表示.
(use-package which-func
  :ensure nil ; built-in
  :hook (after-init . which-function-mode))

;; -----------------------------------------------------------------------------
;; 構文チェック.
;; -----------------------------------------------------------------------------
(use-package flycheck
  :hook ((after-init . global-flycheck-mode)
         (find-file . my-flycheck-oelint-adv-setup)
         (python-mode . my-flycheck-python-setup)
         (sh-mode . my-flycheck-shell-setup)
         (dockerfile-mode . my-flycheck-dockerfile-setup)
         (yaml-mode . my-flycheck-yaml-setup)
         (markdown-mode . my-flycheck-markdown-setup))
  :preface
  (defun my-yocto-file-p (file)
    "Return non-nil when FILE looks like a Yocto metadata file."
    (string-match-p
     (rx (or (seq ".bb" (optional "append") string-end)
             (seq ".inc" string-end)
             (seq "/conf/" (+ not-newline) ".conf" string-end)))
     file))
  (defun my-flycheck-oelint-adv-setup ()
    "Use oelint-adv checker for Yocto recipe/config files."
    (when (and buffer-file-name
               (my-yocto-file-p buffer-file-name)
               (executable-find "oelint-adv")
               (flycheck-valid-checker-p 'yocto-oelint-adv))
      (setq-local flycheck-checker 'yocto-oelint-adv)
      (flycheck-mode 1)))
  (defun my-flycheck-python-setup ()
    "Use ruff in python-mode when available."
    (when (executable-find "ruff")
      (setq-local flycheck-checker 'python-ruff)))
  (defun my-flycheck-shell-setup ()
    "Use shellcheck in sh-mode when available."
    (when (executable-find "shellcheck")
      (setq-local flycheck-checker 'sh-shellcheck)))
  (defun my-flycheck-dockerfile-setup ()
    "Use hadolint in dockerfile-mode when available."
    (when (executable-find "hadolint")
      (setq-local flycheck-checker 'dockerfile-hadolint)))
  (defun my-flycheck-yaml-setup ()
    "Use actionlint for GitHub Actions YAML, else yamllint."
    (if (and buffer-file-name
             (string-match-p "\\.github/workflows/.*\\.ya?ml\\'" buffer-file-name)
             (executable-find "actionlint"))
        (setq-local flycheck-checker 'yaml-actionlint)
      (when (executable-find "yamllint")
        (setq-local flycheck-checker 'yaml-yamllint))))
  (defun my-flycheck-markdown-setup ()
    "Use markdownlint-cli2 in markdown-mode when available."
    (when (executable-find "markdownlint-cli2")
      (setq-local flycheck-checker 'markdown-markdownlint-cli2)))
  :config
  (when (and (executable-find "oelint-adv")
             (not (flycheck-valid-checker-p 'yocto-oelint-adv)))
    (flycheck-define-checker yocto-oelint-adv
      "A Yocto/OpenEmbedded checker using oelint-adv."
      :command ("oelint-adv" "--quiet" "--relpaths" source)
      :error-patterns
      ((error line-start
              (file-name) ":" line ":" "error" ":"
              (id (one-or-more (not (any ":")))) ":" (message) line-end)
       (warning line-start
                (file-name) ":" line ":" "warning" ":"
                (id (one-or-more (not (any ":")))) ":" (message) line-end)
       (info line-start
             (file-name) ":" line ":" "info" ":"
             (id (one-or-more (not (any ":")))) ":" (message) line-end))
      :modes (fundamental-mode conf-mode sh-mode))
    (add-to-list 'flycheck-checkers 'yocto-oelint-adv))

  (setq flycheck-check-syntax-automatically '(save mode-enabled)
        flycheck-shellcheck-follow-sources t))

;; GDB設定
(setq gdb-many-windows t
      gdb-use-separate-io-buffer t)

;; -----------------------------------------------------------------------------
;; Git連携.
;; -----------------------------------------------------------------------------
(use-package magit
  :bind ("C-x g" . magit-status)
  :config
  (setq magit-display-buffer-function
        #'magit-display-buffer-same-window-except-diff-v1)
  (setq magit-push-always-verify t)
  (setq magit-diff-refine-hunk t)
  (setq magit-log-arguments
    '("--graph" "--decorate" "--parents" "--abbrev-commit"))
  )

(use-package forge
  :after magit)

(use-package browse-at-remote
  :after magit
  :bind ("C-c g b" . browse-at-remote))

;; -----------------------------------------------------------------------------
;; 言語サポート.
;; -----------------------------------------------------------------------------

;; C/C++.
(use-package cc-mode
  :ensure nil
  :config
  (setq c-default-style "linux"))

;; LSP, Eglot for C/C++, Python.
(use-package eglot
  :ensure nil ; built-in
  :hook ((c-mode . my-eglot-ensure-if-available)
         (c++-mode . my-eglot-ensure-if-available)
         (c-ts-mode . my-eglot-ensure-if-available)
         (c++-ts-mode . my-eglot-ensure-if-available)
         (python-mode . my-eglot-ensure-if-available)
         (python-ts-mode . my-eglot-ensure-if-available))
  :preface
  (defun my-eglot-ensure-if-available ()
    "Start Eglot only when an LSP server for current major mode exists."
    (pcase major-mode
      ((or 'c-mode 'c++-mode 'c-ts-mode 'c++-ts-mode)
       (when (executable-find "clangd")
         (eglot-ensure)))
      ((or 'python-mode 'python-ts-mode)
       (when (or (executable-find "basedpyright-langserver")
                 (executable-find "pyright-langserver")
                 (executable-find "pylsp"))
         (eglot-ensure)))))
  :config
  ;; LSP 通信バッファを十分に確保する.
  (setq read-process-output-max (* 16 1024 1024))
  (when (executable-find "basedpyright-langserver")
    (add-to-list 'eglot-server-programs
                 '((python-mode python-ts-mode) . ("basedpyright-langserver" "--stdio"))))
  (when (and (not (executable-find "basedpyright-langserver"))
             (executable-find "pyright-langserver"))
    (add-to-list 'eglot-server-programs
                 '((python-mode python-ts-mode) . ("pyright-langserver" "--stdio"))))
  ;; Flycheck を使うため Eglot の Flymake 連携は無効化.
  (add-to-list 'eglot-stay-out-of 'flymake)
  (setq eglot-autoshutdown t))

;; Markdown.
(use-package markdown-mode
  :mode (("README\\.md\\'" . gfm-mode)
         ("\\.md\\'" . markdown-mode)
         ("\\.markdown\\'" . markdown-mode))
  :config
  (setq markdown-preview-stylesheets
        '("https://cdnjs.cloudflare.com/ajax/libs/github-markdown-css/3.0.1/github-markdown.min.css")))

;; Devicetree.
(use-package dts-mode
  :mode (("\\.dts\\'" . dts-mode)
         ("\\.dtsi\\'" . dts-mode)))

;; Kconfig.
(use-package kconfig-mode
  :mode (("Kconfig.*\\'" . kconfig-mode)
         ("defconfig\\'" . kconfig-mode)
         ("\\.defconfig\\'" . kconfig-mode)))

;; Diff / Patch.
(use-package diff-mode
  :ensure nil ; built-in
  :mode (("\\.patch\\'" . diff-mode)
         ("\\.diff\\'" . diff-mode))
  :hook (diff-mode . highlight-changes-mode))

;; Docker.
(use-package dockerfile-mode
  :mode ("\\Dockerfile\\'" . dockerfile-mode))

;; Groovy (Jenkinsfile).
(use-package groovy-mode
  :mode (("Jenkinsfile\\'" . groovy-mode)
         ("\\.groovy\\'" . groovy-mode))
  :custom
  (groovy-indent-offset 2))

;; YAML (GitHub Actions).
(use-package yaml-mode
  :mode (("\\.ya?ml\\'" . yaml-mode)
         ("\\.github/workflows/.*\\.ya?ml\\'" . yaml-mode))
  :custom
  (yaml-indent-offset 2))

;; =============================================================================
(provide 'init)
;;; init.el ends here
