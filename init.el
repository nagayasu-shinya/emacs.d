;; init.el --- 個人用 init.el -*- coding: utf-8; lexical-binding: t -*-
;;; Commentary:
;; 個人用の init.el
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
  ;; 'error' シグナルを捕捉した場合の処理
  (error
   ;; 捕捉したエラーの詳細(err)が、目的のエラーと一致するかチェック
   (if (equal err '(void-variable GITCRYPT))
       ;; 一致した場合: メッセージを表示して、エラーを無視（スルー）する
       (message "Skipping private-init.el due to git-crypt being locked.")
     ;; 一致しなかった場合: 捕捉したエラーを再度発生させ、Emacsの起動を停止する
     (signal (car err) (cdr err)))))

;; =============================================================================
;; 基本設定 (UIと基本動作)
;; =============================================================================
(setq initial-scratch-message nil     ; scratch buffer のメッセージを空にする
      visible-bell t                  ; Beep をビジュアルに設定
      frame-title-format "%f"         ; タイトルバーにファイルのフルパスを表示
      bidi-display-reordering nil     ; 双方向テキスト処理を無効化し高速化
      read-process-output-max (* 1024 1024) ; 1MB
      confirm-kill-emacs 'y-or-n-p)   ; 終了時に確認する

;; ミニバッファの重複履歴をまとめる.
(setq history-delete-duplicates t)

;; モードライン
(column-number-mode t)
(size-indication-mode t)
(display-time-mode t)
(display-battery-mode t)
(setq display-time-day-and-date t
      display-time-24hr-format t)

;; C-h を <DEL> にする
(define-key key-translation-map (kbd "C-h") (kbd "<DEL>"))

;; Ctrl + マウスホイールでフォントサイズ変更
(global-set-key (kbd "<C-wheel-up>") 'text-scale-increase)
(global-set-key (kbd "<C-wheel-down>") 'text-scale-decrease)

;; 折り返しトグルコマンド
(global-set-key (kbd "C-c l") 'toggle-truncate-lines)

;; 行末の空白を可視化
(setq-default show-trailing-whitespace t)

;; インデント設定 (多くのモードで共有)
(setq-default c-basic-offset 4
              tab-width 4
              indent-tabs-mode nil) ; タブの代わりにスペースを使う

;; ScratchバッファをLispではなくプレーンテキストにする.
(setq initial-major-mode 'fundamental-mode)

;; =============================================================================
;; テーマとフォント, 見た目の設定.
;; =============================================================================
(use-package hc-zenburn-theme
  :demand t
  :config
  (load-theme 'hc-zenburn t))

;; Bizin Gothic Nerd fonts
(when (member "Bizin Gothic Discord NF" (font-family-list))
  (set-face-attribute 'default t :family "Bizin Gothic Discord NF"))

;; 透過度の設定
(set-frame-parameter nil 'alpha '(95 . 90))
(add-to-list 'default-frame-alist '(alpha . (95 . 90)))

(use-package doom-modeline
  :hook (after-init . doom-modeline-mode))

(use-package treemacs-nerd-icons
  :after treemacs
  :config (treemacs-load-theme "nerd-icons"))

;; 現在行をハイライト.
(use-package hl-line
  :ensure nil ; built-in
  :hook (after-init . global-hl-line-mode)
  :config
  (defface my-hl-line-face
    '((((class color) (background dark)) (:background "NavyBlue" t))
      (((class color) (background light)) (:background "LightGoldenrodYellow" t))
      (t (:bold t)))
    "hl-line's my face")
  (setq hl-line-face 'my-hl-line-face))

;; 対応する括弧をハイライト.
(use-package paren
  :ensure nil ; built-in
  :hook (prog-mode . show-paren-mode)
  :config
  (setq show-paren-delay 0
        show-paren-style 'expression))

;; =============================================================================
;; 開発環境設定.
;; =============================================================================

;; 現在の関数名をモードラインに表示
(use-package which-func
  :ensure nil ; built-in
  :hook (after-init . which-function-mode))

;; 構文チェック
(use-package flycheck
  :hook (prog-mode . global-flycheck-mode))

;; GDB設定
(setq gdb-many-windows t
      gdb-use-separate-io-buffer t)

;;
;; Magit.
;;
(use-package magit
  :bind ("C-x g" . magit-status)
  :config
  (setq magit-display-buffer-function
        #'magit-display-buffer-same-window-except-diff-v1)
  (setq magit-push-always-verify t)
  (setq magit-diff-refine-hunk t)
  )

(use-package forge
  :after magit)
;;
;; 各言語のモード設定.
;;

;; C/C++.
(use-package cc-mode
  :ensure nil
  :config
  (setq c-default-style "linux"))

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

;; =============================================================================
;; 各種便利機能.
;; =============================================================================
;; バッファ名の重複回避
(use-package uniquify
  :ensure nil ; built-in
  :config
  (setq uniquify-buffer-name-style 'post-forward-angle-brackets
        uniquify-ignore-buffers-re "*[^*]+*"))

;; ミニバッファ履歴を保存
(use-package savehist
  :ensure nil ; built-in
  :hook (after-init . savehist-mode))

;; カーソル位置を復元
(use-package saveplace
  :ensure nil ; built-in
  :hook (after-init . save-place-mode))

;; undohistではなくundo-treeを使う.
(use-package undo-tree
  :config
  (global-undo-tree-mode 1)
  ;; カレントディレクトリに履歴ファイルを生成してしまうことがあるのを抑制.
  (setq undo-tree-history-directory-alist `(("." . ,(expand-file-name "undo-tree-history" user-emacs-directory))))
  (global-set-key (kbd "C-/") 'undo-tree-undo)  ; undo
  (global-set-key (kbd "M-/") 'undo-tree-redo)) ; redo

;; MacでのPATH設定を引き継ぐ
(use-package exec-path-from-shell
  :if (eq system-type 'darwin)
  :config (exec-path-from-shell-initialize))

;; =============================================================================
;; ミニバッファ補完フレームワーク (Vertico Stack)
;; =============================================================================
(use-package vertico
  :init
  (vertico-mode)
  :custom
  (vertico-cycle t)   ; 候補の最後まで行ったら先頭に戻る
  (vertico-count 20)  ; 表示される候補の数を設定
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

(use-package marginalia
  :after vertico
  :init
  (marginalia-mode))

(use-package consult
  :after vertico
  :bind (("C-x C-b" . consult-buffer)
         ("C-x b" . consult-buffer)
         ;; 検索・ナビゲーション
         ("M-s h" . consult-history)
         ("M-s r" . consult-ripgrep)
         ("M-s c" . consult-line)
         ("C-x f" . consult-find)
         ("C-x r b" . consult-bookmark)
         ("M-g M-g" . consult-goto-line))
  :init
  (setq consult-completing-read-multiple-type nil)
  (setq consult-line-start-from-top nil)
  :config
  ;; ripgrep設定
  (when (executable-find "rg")
    (setq consult-ripgrep-args '("-n" "--no-heading" "--with-filename" "--line-number" "--color" "never")))
  ;; fd設定
  (when (executable-find "fd")
    (setq consult-find-args '("--no-ignore" "--follow" "--color" "never"))))

(use-package embark
  :bind (("C-." . embark-act))
  :init
  (setq prefix-arg-func-map (make-sparse-keymap)))

(use-package embark-consult
  :after (embark consult)
  :hook (embark-collect-mode . embark-consult-preview-mode))

;; =============================================================================
;; その他外部ツール.
;; =============================================================================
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
;; バックアップ・オートセーブファイル・ロックファイル設定
;; =============================================================================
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

;; =============================================================================
(provide 'init)
;;; init.el ends here
