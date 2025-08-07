;; early-init.el --- 起動高速化設定 -*- coding: utf-8; lexical-binding: t -*-
;;
;;; Commentary:
;; 起動高速化のための処理.
;;
;;; Code:

;; ==============================================================================
;; Emacs28 以上が前提.
;; ==============================================================================
(when (< emacs-major-version 28)
  (error "This configuration requires Emacs 28 or newer"))

;; ==============================================================================
;; 起動高速化設定.
;; ==============================================================================
;; 起動時だけGCを止める.
(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6)
(defun my-reset-gc-after-startup ()
   "Reset GC settings to normal values after startup."
  (setq gc-cons-threshold (* 128 1024 1024) ; 128MB
        gc-cons-percentage 0.1)
  (message "Emacs ready in %.2fs with %d GCs."
           (float-time (time-subtract (current-time) before-init-time))
           gcs-done))
(add-hook 'emacs-startup-hook #'my-reset-gc-after-startup)

;; ==============================================================================
;; 起動時のみ Magic File Name 処理を止める.
;; ==============================================================================
(defvar my--file-name-handler-alist file-name-handler-alist)
(setq file-name-handler-alist nil)
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq file-name-handler-alist my--file-name-handler-alist)))

;; ==============================================================================
;; ネイティブコンパイル設定.
;; ==============================================================================
(when (and (fboundp 'native-comp-available-p)
           (native-comp-available-p))
  (setq native-comp-async-report-warnings-errors 'silent ; コンパイル警告を非表示
        native-comp-deferred-compilation t           ; 遅延コンパイル有効
        native-comp-speed 2                          ; 最適化レベル
        package-native-compile t)                    ; パッケージのネイティブコンパイル
  (when (boundp 'native-comp-async-jobs-number)
    (setq native-comp-async-jobs-number
          (max 1 (/ (num-processors) 2)))))          ; コア数の半分まで使用する.

;; ==============================================================================
;; パッケージシステム最適化.
;; ==============================================================================
;; ここで無効にするので init.el にて (require 'package) する必要あり.
(setq package-enable-at-startup nil)

;; ==============================================================================
;; UI要素の最適化.
;; ==============================================================================
;; スタートアップ画面とメッセージを完全に無効化
(setq inhibit-startup-screen t
      inhibit-startup-message t
      inhibit-startup-echo-area-message (user-login-name) ; Welcome メッセージをユーザ名のみに.
      initial-scratch-message nil
      visible-bell t)

;; ツールバー、メニューバー、スクロールバーを無効化
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)
(push '(horizontal-scroll-bars) default-frame-alist)

;; フレームの初期設定.
(push '(width . 120) default-frame-alist)           ; 幅120文字
(push '(height . 40) default-frame-alist)           ; 高さ40行
(push '(internal-border-width . 0) default-frame-alist)

;; =============================================================================
;; レンダリング最適化
;; =============================================================================
(setq inhibit-compacting-font-caches t              ; フォントキャッシュの圧縮を無効化
      redisplay-skip-fontification-on-input t       ; 入力中のフォント化を一時停止
      fast-but-imprecise-scrolling t                ; 高速だが不正確なスクロール
      jit-lock-defer-time 0                         ; JITロックの遅延時間
      jit-lock-stealth-time 16                      ; JITロックのステルス時間
      auto-window-vscroll nil)                      ; 自動垂直スクロール無効化

;; =============================================================================
;; 入出力・プロセス最適化
;; =============================================================================
(setq read-process-output-max (* 16 1024 1024))

;; =============================================================================
(provide 'early-init)
;;; early-init.el ends here
