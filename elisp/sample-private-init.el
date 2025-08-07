;; sample-private-init.el --- 非公開 init.el のサンプル -*- coding: utf-8; lexical-binding: t -*-
;;; Commentary:
;;
;; 個人情報や認証情報など公開できない個人用の設定のサンプル.
;; git-crypt や git-secret で暗号する前提.
;;
;; 参考書籍
;; - 改訂新板 Emacs 実践入門
;;
;; Copyright (C) 2016 NAGAYASU Shinya, all rights reserved.

;;; Code:

;; DeepL 認証キー設定.
(defvar sample-private-deepl-auth-key "XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXX:XX")

;; そのほか公開したくない情報を書いておく.
;; プロキシ設定とか.

(provide 'sample-private-init)
;;; sample-private-init.el ends here
