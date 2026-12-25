;; init.el --- Initialization file for Emacs -*- lexical-binding: t -*-

;;; Commentary:
;;; Emacs Startup File

;;; --- キーバインド設定における個人的方針 ---
;;; * モード問わず利用するものは、C-;からのコンビネーションで設定する

;;; code:

;;; ======================================================================================

(leaf *init*
  :config

  (leaf *一般設定=========================================================================
    :config

    (leaf *言語設定-----------------------------------------------------------------------
      :doc "Emacsが扱う文字コードの設定"
      :doc "set-language-environmentは、macで漢字が中華フォントで表示されるのを防ぐ役割も兼ねる"
      :config
      (set-language-environment "Japanese")
      (prefer-coding-system  'utf-8-unix))

    (leaf *日本語入力設定-----------------------------------------------------------------
      :config
      (leaf mozc
        :ensure t
        :require t
        :doc "mozcとの接続設定（GUIかつLinuxの時）"
        :when window-system
        :when (eq system-type 'gnu/linux)
        :bind (("C-SPC"   . toggle-input-method))
        :custom (default-input-method . "japanese-mozc"))
      )

    (leaf *Windowsでの文字化け対策--------------------------------------------------------
      :doc "外部プロセスとのやりとりや外部コマンド実行で文字化けを防ぐ"
      :doc "「windowsネイティブのemacs（wslではない）で外部プロセス連携がうまく行かないときに出てきた話だったはず」とのコメントもらいました"
      :when (memq system-type '(cygwin windows-nt ms-dos))
      :config
      (setq-default default-process-coding-system '(utf-8-unix . japanese-cp932-dos)))

    (leaf *ビープ音を無効化する-----------------------------------------------------------
      :doc "visible-bell設定入れようかとも思ったけど、macだと画像出る様になってて鬱陶しかったので無効に"
      :doc "(この設定だと、visible-bellも無効になる（警告音/画面フラッシュも全部無効）)"
      :custom (ring-bell-function . 'ignore))

    (leaf *yes-or-noをy-or-nに変更--------------------------------------------------------
      :custom (use-short-answers . t))

    (leaf *C-x C-c誤操作防止-----------------------------------------------------------------
      :doc "C-x C-c でEmacsを終了する前に確認を求める"
      :custom (confirm-kill-emacs . 'yes-or-no-p))

    (leaf *拡張子の大文字小文字を無視------------------------------------------------------
      :doc "auto-mode-alistのマッチングで.PDFと.pdfを同一視する"
      :custom (auto-mode-case-fold . t))

    (leaf *バッファ境界の表示--------------------------------------------------------------
      :doc "fringeにバッファの先頭・末尾を矢印で表示"
      :custom (indicate-buffer-boundaries . 'left))

    (leaf *バックアップファイルをよしなに設定---------------------------------------------
      :url "http://yohshiy.blog.fc2.com/blog-entry-319.html"
      :doc "バックアップファイルにどんな種類があるかについては↑がわかりやすい"
      :doc "ここでは、以下の設定にしている"
      :doc "* バックアップファイル (foo.txt~) → 作る。var/backup/に配置する（no-littering-theme-backups）"
      :doc "* 自動保存ファイル (#foo.txt#) → 作る(正常終了すれば消えるファイル)。var/auto-save/に配置する（no-littering-theme-backups）"
      :doc "* 自動保存リストファイル → var/auto-save/sessions/に配置する（no-littering）"
      :doc "* ロックファイル (.#foo.txt)→作らない"
      :custom
      ;; バックアップファイル設定
      (make-backup-files . t)
      ;; 自動保存ファイル設定
      (auto-save-default . t)
      ;; ロックファイル設定
      (create-lockfiles . nil))

    (leaf *ファイルをデフォルトで読み取り専用で開く---------------------------------------
      :doc "view-modeで開く。編集したい場合はeまたはC-x C-qで切り替え"
      :doc "qでバッファを閉じる"
      :doc "gitのコミットメッセージバッファ (COMMIT_EDITMSG等) は除外"
      :hook (find-file-hook . (lambda ()
                                (unless (string-match-p
                                         "COMMIT_EDITMSG\\|MERGE_MSG\\|TAG_EDITMSG"
                                         (or (buffer-file-name) ""))
                                  (view-mode 1)))))

    (leaf *勝手にできるファイルを散らかさない---------------------------------------------
      :doc "勝手に作られる設定ファイルやキャッシュを良い感じにまとめてくれる"
      :config
      (leaf no-littering
        :url "https://github.com/emacscollective/no-littering"
        :ensure t
        :require t
        :custom
        (no-littering-etc-directory . "~/.config/emacs/etc/")
        (no-littering-var-directory . "~/.config/emacs/var/")
        :config
        ;; バックアップ・自動保存ファイルをvar/配下に配置
        (no-littering-theme-backups)
        (make-directory (no-littering-expand-var-file-name "auto-save/") t)
        (make-directory (no-littering-expand-var-file-name "backup/") t)
        ;; auto-save-listもvar/配下に配置
        (setq auto-save-list-file-prefix (no-littering-expand-var-file-name "auto-save-list/.saves-"))
        ;; カスタムテーマディレクトリをetc/配下に配置
        (setq custom-theme-directory (no-littering-expand-etc-file-name "themes/"))
        (make-directory custom-theme-directory t)))

    (leaf *自動revert設定-----------------------------------------------------------------
      :doc "他でファイル変更があった際の再読み込み"
      :custom (auto-revert-interval . 1)
      :global-minor-mode global-auto-revert-mode)

    (leaf *ファイル削除をゴミ箱移動に-----------------------------------------------------
      :custom (delete-by-moving-to-trash . t))

    (leaf *カレントディレクトリの変更-----------------------------------------------------
      :config (cd "~/"))

    (leaf *MacでGUI起動時に環境変数読んでくれない問題 ------------------------------------
      :doc "MacでGUIな時に環境変数読むよ"
      :when window-system
      :when (eq system-type 'darwin)
      :config
      (leaf exec-path-from-shell
        :ensure t
        :defun (exec-path-from-shell-initialize)
        :custom
        ((exec-path-from-shell-check-startup-files . nil)
         (exec-path-from-shell-arguments . nil)
         (exec-path-from-shell-variables
          . '(
              "PATH"
              "SHELL"
              )))
        :config
        (exec-path-from-shell-initialize)))

    (leaf *direnvを使える様にする -------------------------------------------------------
      :config
      (leaf envrc
        :doc "emacs-direnvの後継"
        :url "https://github.com/purcell/envrc"
        :ensure t
        :preface
        ;; project-compile 等が内部で呼ぶ compile は compilation バッファを作成してから
        ;; プロセスを起動するが、envrc は非同期で環境変数を適用するため compilation-mode-hook
        ;; では起動タイミングに間に合わない。
        ;; .envrc が存在する場合はコマンドを direnv exec でラップして、
        ;; プロセス起動時点で確実に .envrc の環境変数が有効になるようにする
        (defun my/compile-with-direnv (orig-fn command &rest args)
          (let ((envrc-dir (locate-dominating-file default-directory ".envrc")))
            (apply orig-fn
                   (if (and envrc-dir (executable-find "direnv"))
                       (format "direnv exec %s sh -c %s"
                               (shell-quote-argument (expand-file-name envrc-dir))
                               (shell-quote-argument command))
                     command)
                   args)))
        :hook
        (after-init-hook . envrc-global-mode)
        :config
        (advice-add 'compile :around #'my/compile-with-direnv))
      )

    ) ; end of 一般設定 ==================================================================

  (leaf *GUI表示系設定====================================================================
    :if (window-system)
    ;; フォントサイズ確認
    ;; ----------------------------------------
    ;; abcdefghijklmnopgrstuvwxyz
    ;; ABCDEFGHIJKLMNOPQRSTUVWXYZ
    ;; 01234567890 !@#$%^&*_=+~
    ;; ()[]{}<>\|/
    ;; 零一二三四五六七八九
    ;;
    ;; Nerdフォント確認
    ;; ----------------------------------------
    ;;    
    ;; 絵文字確認
    ;; ----------------------------------------
    ;; 🥺🍣🍖
    ;;
    ;; 罫線確認（等幅になっていればOK）
    ;; ----------------------------------------
    ;; |abc|def|
    ;; |---|---|
    ;; |123|456|
    ;; ┌──┬──┐
    ;; │ab│cd│
    ;; └──┴──┘
    :config

    (leaf *罫線文字を半角幅として扱う-----------------------------------------------------
      :doc "Box Drawing文字(U+2500-257F)がGUIで全角幅になる問題を修正"
      :doc "これがないとMarkdownやorg-modeの表がガタガタになる"
      :config
      (dolist (char (number-sequence #x2500 #x257F))
        (aset char-width-table char 1)))

    (leaf *曖昧幅文字を全角として扱う-------------------------------------------------------
      :doc "vterm上でClaude Codeなどの特殊Unicode文字がガタガタになる問題を修正"
      :doc "半角にしても改善しない場合は nil に戻す"
      :custom (cjk-ambiguous-chars-are-wide . t))

    (leaf *絵文字のサイズを設定-----------------------------------------------------------
      :doc "Noto Emoji（モノクロ版）を使用。サイズ調整が効くので幅・高さが崩れにくい"
      :config
      ;; 絵文字範囲にNoto Emojiを設定（フォールバックとしてApple Color Emoji/Segoe UI Emoji）
      (let ((emoji-font (cond
                         ((member "Noto Emoji" (font-family-list)) "Noto Emoji")
                         ((eq system-type 'darwin) "Apple Color Emoji")
                         ((eq system-type 'windows-nt) "Segoe UI Emoji")
                         (t nil))))
        (when emoji-font
          ;; 絵文字 (Emoji範囲)
          (set-fontset-font t '(#x1F300 . #x1FFFD)
                            (font-spec :family emoji-font :size 18) nil 'prepend)
          ;; Miscellaneous Symbols
          (set-fontset-font t '(#x2600 . #x26FF)
                            (font-spec :family emoji-font :size 18) nil 'prepend)
          ;; Dingbats
          (set-fontset-font t '(#x2700 . #x27BF)
                            (font-spec :family emoji-font :size 18) nil 'prepend)
          ;; Emoticons
          (set-fontset-font t '(#x1F600 . #x1F64F)
                            (font-spec :family emoji-font :size 18) nil 'prepend)
          ;; Miscellaneous Symbols and Pictographs
          (set-fontset-font t '(#x1F300 . #x1F5FF)
                            (font-spec :family emoji-font :size 18) nil 'prepend))))

    (leaf *Claude Codeの記号を等幅フォントで表示----------------------------------------
      :doc "⏺(U+23FA)等のメディア制御記号・brailleスピナー・回転スピナー(◐◑◒◓)や星記号(✽✧✨等)は"
      :doc "PlemolJPに無いか絵文字フォントに化けて可変幅になり、vtermで縦横にガタつく。"
      :doc "等幅で網羅するJuliaMono(nix導入)に明示マッピングし、列幅も1に固定する。"
      :doc "効かない場合はこのleafごとコメントアウトで元に戻る"
      :preface
      ;; Claudeのスピナーが使う個別コードポイント(回転円◐◑◒◓・星/アスタリスク記号)。
      ;; 星記号は絵文字フォントマッピング(U+2700-27BF)を上書きするため個別にprependする。
      (defconst my/claude-spinner-chars
        '(#x25D0 #x25D1 #x25D2 #x25D3   ; ◐◑◒◓ 回転円
          #x2217                         ; ∗
          #x2727 #x2728 #x272C #x2731 #x273D) ; ✧✨✬✱✽
        "Claude Codeのスピナーで使われる可変幅化しやすい記号のコードポイント。")
      :config
      (when (member "JuliaMono" (font-family-list))
        (let ((jm (font-spec :family "JuliaMono" :size 18)))
          ;; 範囲指定: メディア制御記号(⏩⏸⏹⏺ U+23E9-23FA)とbrailleスピナー(U+2800-28FF)
          (dolist (range '((#x23E9 . #x23FA) (#x2800 . #x28FF)))
            (set-fontset-font t range jm nil 'prepend))
          ;; 個別指定: スピナー記号
          (dolist (cp my/claude-spinner-chars)
            (set-fontset-font t cp jm nil 'prepend))))
      ;; cjk-ambiguous-chars-are-wide の影響を受けないよう列幅を1に固定
      (dolist (char (append (number-sequence #x23E9 #x23FA)
                            my/claude-spinner-chars))
        (aset char-width-table char 1)))

    (leaf *カーソルを自分好みに-----------------------------------------------------------
      :url "https://qiita.com/tadsan/items/f23d6db8efc0fcdcd225"
      :doc "↑の説明がめっちゃわかりやすい"
      :config (add-to-list 'default-frame-alist '(cursor-type . bar)))

    (leaf *WSLgのタスクバーアイコンをEmacsにする-----------------------------------------
      :doc "Lucid(X11)ビルドは白黒のWM_HINTSアイコンしか付けず、_NET_WM_ICONが無いので"
      :doc "WSLgのタスクバーではペンギンになる。同梱PNGをmagickでARGBに変換して自前で設定する"
      :when (eq system-type 'gnu/linux)
      :preface
      (defun my/x-set-net-wm-icon (&optional frame)
        "Emacs同梱のPNGアイコンをFRAMEの_NET_WM_ICONに設定する。"
        (let* ((frame (or frame (selected-frame)))
               (root (file-name-directory (directory-file-name invocation-directory)))
               (png (expand-file-name "share/icons/hicolor/48x48/apps/emacs.png" root))
               (magick (executable-find "magick")))
          (when (and (eq (framep frame) 'x) magick (file-exists-p png))
            (let ((raw (with-temp-buffer
                         (set-buffer-multibyte nil)
                         (call-process magick nil t nil png "-depth" "8" "rgba:-")
                         (buffer-string)))
                  pixels)
              ;; RGBAバイト列 → ARGBの32bit値
              (dotimes (i (/ (length raw) 4))
                (let ((o (* i 4)))
                  (push (logior (ash (aref raw (+ o 3)) 24)
                                (ash (aref raw o) 16)
                                (ash (aref raw (+ o 1)) 8)
                                (aref raw (+ o 2)))
                        pixels)))
              ;; 先頭に幅・高さ。WMが見る外側ウィンドウ(OUTER-P)に設定する
              (x-change-window-property "_NET_WM_ICON" (append '(48 48) (nreverse pixels))
                                        frame "CARDINAL" 32 t)))))
      :config
      (my/x-set-net-wm-icon)
      (add-hook 'after-make-frame-functions #'my/x-set-net-wm-icon))

    ) ; end of GUI表示系設定==============================================================

  (leaf *一般表示系設定===================================================================
    :config

    (leaf *カラーテーマ設定---------------------------------------------------------------
      :doc "サンリオ / リトルツインスターズ inspired テーマ"
      :doc "ダーク: sanrio-night / ライト: sanrio-day"
      :doc "テーマファイル: etc/themes/sanrio-{night,day}-theme.el"
      :config
      ;; custom-theme-directory は no-littering で etc/themes/ に設定済み
      (load-theme 'sanrio-night t))

    (leaf *カラーコードに色をつける-------------------------------------------------------
      :config
      (leaf colorful-mode
        :url "https://github.com/DevelopmentCool2449/colorful-mode"
        :ensure t
        :custom ((colorful-use-prefix . t)
                 (colorful-prefix-string . "󰏘 "))))

    (leaf *NerdFontsアイコンを利用する----------------------------------------------------
      :config
      (leaf nerd-icons
        :url "https://github.com/rainstormstudio/nerd-icons.el"
        :ensure t
        :config (leaf *SymbolsNerdFontMonoが入ってなければHackGenのNerdFontを使う*
                  :doc "HackGenのNerdFontだとアイコンが総じて半角になるので、Symbols Nerd Font Monoを優先"
                  :unless (member "Symbols Nerd Font Mono" (font-family-list))
                  :custom (nerd-icons-font-family . "HackGen Console NF")
                  )
        ))

    (leaf *かっこの表示をわかりやすく-----------------------------------------------------
      :doc "かっこの対応を異なる色付けで表示する"
      :config
      (leaf rainbow-delimiters
        :url "https://github.com/Fanael/rainbow-delimiters"
        :ensure t
        :hook (prog-mode-hook . rainbow-delimiters-mode)))

    (leaf *カーソルを見失わない-----------------------------------------------------------
      :doc "カーソルがジャンプするとピコーンと光る。C-lで便利"
      :config
      (leaf beacon
        :url "https://github.com/Malabarba/beacon"
        :ensure t
        :custom (beacon-color . "pink")
        :config
        (beacon-mode 1)))

    (leaf *tree-sitter使うよ--------------------------------------------------------------
      :config
      (leaf treesit
        :doc "Emacs 29+ ビルトインのtree-sitter統合"
        :custom
        ;;; 指定した *-ts-mode に major-mode-remap-alist 経由で切り替える (Emacs 31+)
        ;;; 例: java-mode → java-ts-mode, python-mode → python-ts-mode
        (treesit-enabled-modes . '(java-ts-mode python-ts-mode))
        ;;; 必要な文法が無ければ、モードを開いた時に確認してからインストールする (Emacs 31+)
        ;;; 文法の取得元は各 *-ts-mode が自分に合うバージョンで登録してくれる
        (treesit-auto-install-grammar . 'ask)
        :config
        ;;; ハイライトレベルの設定Max(4)
        (setq treesit-font-lock-level 4)
        ;;; Emacs標準のts-modeが登録しない文法だけ自前で追加する
        ;;; (:customで上書きすると、先に読み込まれたts-modeの登録を消してしまうのでadd-to-listにする)
        (add-to-list 'treesit-language-source-alist
                     '(nix "https://github.com/nix-community/tree-sitter-nix"))
        ;;; macOSでNix GCCを使うとシステムヘッダが見つからないため、文法のビルド時はシステムのclangを使う
        ;;; ビルド時のコンパイラは exec-path から "cc"/"c++" を探して決まるので、/usr/bin を優先させる
        ;;; (手動の treesit-install-language-grammar も、モード起動時の自動インストールもここを通る)
        (when (eq system-type 'darwin)
          (defun my/treesit-use-system-cc (orig-fn &rest args)
            "macOSで文法をビルドする時に/usr/binのcc/c++を使わせる。"
            (let ((exec-path (cons "/usr/bin" exec-path)))
              (apply orig-fn args)))
          (advice-add 'treesit-install-language-grammar :around #'my/treesit-use-system-cc))
        ))

    (leaf *ウィンドウ操作を便利に --------------------------------------------------------
      :config
      (leaf posframe
        :doc "ace-window-posframe-modeで必要（ace-windowの依存には含まれない）"
        :url "https://github.com/tumashu/posframe"
        :ensure t)
      (leaf ace-window
        :url "https://github.com/abo-abo/ace-window"
        :ensure t
        :config
        (when (display-graphic-p)
          (ace-window-posframe-mode t))
        ;; treemacsがaw-ignored-buffersにtreemacs-modeを追加するのを取り消す
        ;; treemacs-compatibilityがace-window読み込み後に追加するので、
        ;; ace-window実行前に毎回削除する
        (defun my/ace-window-include-treemacs (&rest _)
          "Remove treemacs-mode from aw-ignored-buffers."
          (setq aw-ignored-buffers (delq 'treemacs-mode aw-ignored-buffers)))
        (advice-add 'ace-window :before #'my/ace-window-include-treemacs))
      (leaf *ace-window-keybinds
        :bind (("C-; w w" . ace-window)))

      (leaf *winner-mode
        :doc "ウィンドウレイアウトのundo/redo"
        :global-minor-mode winner-mode
        :custom
        (winner-boring-buffers . '("*Completions*" "*Help*" "*Apropos*"
                                   "*compilation*" "*xref*"))
        :bind (("C-; w u" . winner-undo)
               ("C-; w U" . winner-redo))))

    ) ; end of 一般表示系設定=============================================================

  (leaf *モードライン設定=================================================================
    :config

    (leaf *モードラインを作るぞ！---------------------------------------------------
      :doc "doom-modelineを導入して、自分好みのモードラインを作るぞ"
      :config
      (leaf doom-modeline
        :ensure t
        :hook (after-init-hook . doom-modeline-mode)
        :custom-face
        ;; 下線が引かれるのを消す
        (mode-line . '((t (:underline nil))))
        (mode-line-inactive . '((t (:underline nil))))
        :config
        (column-number-mode t) ;; 列番号表示(doom-modelineの設定ではないけど、ここであわせて設定)
        :custom
        (doom-modeline-height . 20)             ;; モードラインの高さを設定します（ピクセル単位）
        (doom-modeline-minor-modes . nil)       ;; モードラインにマイナーモードを表示するかどうか
        (doom-modeline-vcs-max-length . 12)     ;; バージョン管理システム（VCS）のブランチ名の最大長
        (doom-modeline-indent-info . t)         ;; 現在のインデント情報を表示するかどうか。
        (doom-modeline-total-line-number . t)   ;; 総行数を表示する (例: L:100/250)
        (doom-modeline-position-column-line-format . '("C:%c L:%l")) ;; 列番号＆行番号の表示フォーマット (総行数は行の後ろに追加される)
        ))

    (leaf *ニャンするぞ-------------------------------------------------------------------
      :config
      (leaf nyan-mode
        :url "https://github.com/TeMPOraL/nyan-mode"
        :ensure t
        :init (nyan-mode t)
        :custom ((nyan-animate-nyancat . t)
                 (nyan-cat-face-number . 4))))

    ) ; end of モードライン設定===========================================================


  (leaf *ファイル編集設定=================================================================
    :config

    (leaf *フォーマット系諸々-------------------------------------------------------------
      :custom
      (truncate-lines          . t)     ; 行を折り返さない
      (require-final-newline   . nil)   ; ファイルの末尾に改行を挿入しない
      (tab-width               . 2)     ; タブ幅
      (indent-tabs-mode        . nil)   ; タブをスペースで
      (show-trailing-whitespace . t)    ; 末尾スペースを可視化
      )

    (leaf *プロジェクトの.editorconfigに従う-----------------------------------------------
      :doc "Emacs 30からビルトイン。インデント幅や改行コードなどをプロジェクト側の設定に合わせる"
      :global-minor-mode editorconfig-mode)

    (leaf *リージョン選択中に入力すると、選択範囲を消して入力-----------------------------
      :global-minor-mode delete-selection-mode)

    (leaf *以前開いたファイルを再度開いたときに元のカーソル位置を復元してくれる-----------
      :global-minor-mode save-place-mode)

    (leaf *undoやredoを便利に-------------------------------------------------------------
      :doc "undo-treeやundo-fuと悩んだけどvundoを利用してみる"
      :config
      (leaf vundo
        :url "https://github.com/casouri/vundo"
        :doc " 操作方法:                                                                      "
        :doc "                                                                                "
        :doc " f   : 前の状態に進む                                                           "
        :doc " b   : 前の状態に戻る                                                           "
        :doc "                                                                                "
        :doc " n   : 分岐点で下のノードに移動                                                 "
        :doc " p   : 上のノードに移動                                                         "
        :doc "                                                                                "
        :doc " a   : 前の分岐点に戻る                                                         "
        :doc " w   : 次の分岐点に進む                                                         "
        :doc " e   : 現在のブランチの末端（最後のノード）に進む                               "
        :doc " l   : 最後に保存されたノードに移動                                             "
        :doc " r   : 次に保存されたノードに移動                                               "
        :doc "                                                                                "
        :doc " m   : 現在のノードを差分表示用にマークする                                     "
        :doc " u   : マークされたノードのマークを解除                                         "
        :doc " d   : マークされたノード（または親ノード）と現在のノードの間で差分を表示する   "
        :doc "                                                                                "
        :doc " q   : 終了する（または C-g で終了）                                            "
        :doc "                                                                                "
        :doc " C-c C-s（または save-buffer に割り当てられたショートカットキー）:              "
        :doc "       現在の undo 状態でバッファを保存する                                     "
        :ensure t
        :custom
        ((vundo-compact-display . t))) ; ツリーをコンパクトに表示
)

    (leaf *操作にハイライトを-------------------------------------------------------------
      :doc "yankやundoした際に編集箇所をわかりやすい様にハイライトを入れる"
      :config
      (leaf volatile-highlights
        :url "https://github.com/k-talo/volatile-highlights.el"
        :ensure t
        :config
        (volatile-highlights-mode t))
      )

    (leaf *括弧やS式の構造化編集-----------------------------------------------------------
      :doc "puniで構造を壊さない編集を実現する"
      :doc "構造を壊して強制削除したい場合は C-c DEL (puni-force-delete)"
      :doc "  - リージョン選択中: リージョン全体を強制削除"
      :doc "  - リージョンなし: 後方1文字を強制削除"
      :doc "  - kill-ringには入らないので注意"
      :config
      (leaf puni
        :url "https://github.com/AmaiKinono/puni"
        :doc "=== デフォルトキーマップ（puni-mode有効時に自動設定）==="
        :doc "C-d       : puni-forward-delete-char   (構造を壊さず1文字削除)"
        :doc "DEL       : puni-backward-delete-char  (構造を壊さず後方1文字削除)"
        :doc "M-d       : puni-forward-kill-word     (構造を壊さず単語kill)"
        :doc "M-DEL     : puni-backward-kill-word    (構造を壊さず後方単語kill)"
        :doc "C-k       : puni-kill-line             (構造を壊さず行kill)"
        :doc "C-S-k     : puni-backward-kill-line    (構造を壊さず後方行kill)"
        :doc "C-w       : puni-kill-active-region    (構造を壊さずリージョンkill)"
        :doc "C-c DEL   : puni-force-delete          (強制削除：構造を無視して削除)"
        :doc "C-M-f     : puni-forward-sexp          (次のS式へ移動)"
        :doc "C-M-b     : puni-backward-sexp         (前のS式へ移動)"
        :doc "C-M-a     : puni-beginning-of-sexp     (S式の先頭へ)"
        :doc "C-M-e     : puni-end-of-sexp           (S式の末尾へ)"
        :doc "M-(       : puni-syntactic-forward-punct  (次の括弧へ)"
        :doc "M-)       : puni-syntactic-backward-punct (前の括弧へ)"
        :ensure t
        :global-minor-mode puni-global-mode
        ;; ミニバッファではpuniを無効にする（vertico-directoryのDEL等をpuniに奪われないように）
        :hook (minibuffer-setup-hook . puni-disable-puni-mode))

    ) ; end of 括弧やS式の構造化編集

    ) ; end of ファイル編集設定===========================================================


  (leaf *transientメニュー設定=============================================================
    :doc "すべてのメニュー定義を一箇所にまとめる（hydraから移行）"
    :doc "transientはEmacs 28+ビルトイン。magitと同じ見た目と操作感"
    :doc "どのメニューも q または C-g で閉じる"
    :doc "ウィンドウサイズ/Puni/DAPは連続操作できるよう、実行後もメニューを開いたままにしている"
    :config
    (leaf transient
      :require t
      :config
      ;; ウィンドウサイズ変更（連続操作）
      (transient-define-prefix my/transient-window-resize ()
        "ウィンドウサイズ変更"
        :transient-suffix 'transient--do-stay
        [["ウィンドウサイズ"
          ("h" "←" shrink-window-horizontally)
          ("l" "→" enlarge-window-horizontally)
          ("k" "↑" shrink-window)
          ("j" "↓" enlarge-window)]
         [""
          ("=" "均等" balance-windows)
          ("q" "終了" transient-quit-one)]])

      ;; 開発UI (ツリー表示、LSP、Git、Term、表示設定)
      ;; 画面を開くものは実行後にメニューを閉じ、表示の切り替えだけは開いたままにする
      (transient-define-prefix my/transient-dev-ui ()
        "開発UI"
        [["Tree"
          ("t" "treemacs" treemacs)]
         ["LSP"
          ("s" "symbols" lsp-treemacs-symbols)
          ("E" "errors" lsp-treemacs-errors-list)
          ("r" "refs" lsp-treemacs-references)
          ("i" "impl" lsp-treemacs-implementations)
          ("c" "call" lsp-treemacs-call-hierarchy)
          ("y" "type" lsp-treemacs-type-hierarchy)]
         ["Git"
          ("g" "magit" my/magit)
          ("f" "forge-pull" forge-pull)]
         ["Term"
          ("v" "vterm" vterm-toggle)
          ("e" "eat" my/eat-toggle)]
         ["Display (切り替え)"
          ("G" "git-gutter" git-gutter-mode :transient t)
          ("l" "line-num" display-line-numbers-mode :transient t)
          ("C" "colorful" colorful-mode :transient t)
          ("R" "rainbow" rainbow-delimiters-mode :transient t)
          ("F" "flymake" flymake-mode :transient t)]]
        [("q" "終了" transient-quit-one)])

      ;; 開発ツール (Webプレビュー)
      (transient-define-prefix my/transient-dev-tool ()
        "開発ツール"
        ["Web Preview (localhost:8080)  停止: M-x list-processes → d"
         ("s" "サーバ起動 (httpd-serve-directory)" httpd-serve-directory)
         ("b" "ブラウザで開く (browse-url)"
          (lambda () (interactive) (browse-url "http://localhost:8080/")))
         ("q" "終了" transient-quit-one)])

      ;; 編集
      (transient-define-prefix my/transient-edit ()
        "編集"
        ["Edit"
         ("w" "行末空白削除 (delete-trailing-whitespace)" delete-trailing-whitespace)
         ("t" "タブ→スペース (untabify)" untabify)
         ("u" "undo履歴 (vundo)" vundo)
         ("q" "終了" transient-quit-one)])

      ;; Puni (S式操作・連続操作)
      (transient-define-prefix my/transient-puni ()
        "Puni (S式操作)"
        :transient-suffix 'transient--do-stay
        [["選択"
          ("m" "S式選択" puni-mark-sexp-at-point)
          ("l" "括弧内選択" puni-mark-list-around-point)
          ("M" "括弧含め選択" puni-mark-sexp-around-point)
          ("e" "範囲拡張" puni-expand-region)]
         ["括弧で囲む"
          ("(" "()" puni-wrap-round)
          ("[" "[]" puni-wrap-square)
          ("{" "{}" puni-wrap-curly)
          ("<" "<>" puni-wrap-angle)]
         ["括弧制御"
          ("p" "括弧削除" puni-splice)
          ("s" "slurp" puni-slurp-forward)
          ("b" "barf" puni-barf-forward)
          ("q" "終了" transient-quit-one)]])

      ;; プロジェクト (project.el)
      (transient-define-prefix my/transient-project ()
        "プロジェクト"
        [["基本操作"
          ("p" "プロジェクト切り替え" project-switch-project)
          ("f" "ファイル検索" project-find-file)
          ("b" "バッファ切り替え" consult-project-buffer)
          ("D" "dired" project-dired)
          ("k" "バッファ全削除" project-kill-buffers)
          ("i" "存在しないプロジェクトを削除" project-forget-zombie-projects)]
         ["検索系"
          ("s" "ripgrep検索" consult-ripgrep)
          ("r" "置換" project-query-replace-regexp)]
         ["テスト/ビルド"
          ("t" "テスト⇔実装切り替え" find-sibling-file)
          ("c" "コンパイル" project-compile)]
         ["その他"
          ("v" "バージョン管理(magit)" magit-project-status)
          ("!" "シェルコマンド" project-shell-command)
          ("g" "ghqリフレッシュ" my/project-refresh-ghq-projects)
          ("q" "終了" transient-quit-one)]])

      ;; DAP (デバッグ・連続操作)
      (transient-define-prefix my/transient-dap ()
        "DAP (デバッグ)"
        :transient-suffix 'transient--do-stay
        [["実行"
          ("d" "debug" dap-debug)
          ("b" "breakpoint" dap-breakpoint-toggle)
          ("c" "continue" dap-continue)]
         ["ステップ"
          ("n" "next" dap-next)
          ("i" "step-in" dap-step-in)
          ("o" "step-out" dap-step-out)]
         [""
          ("r" "repl" dap-ui-repl)
          ("q" "切断して終了" dap-disconnect :transient nil)]]))

    ;; キーバインド
    (leaf *transient-keybinds
      :bind (("C-; w r" . my/transient-window-resize)
             ("C-; d u" . my/transient-dev-ui)
             ("C-; d t" . my/transient-dev-tool)
             ("C-; e"   . my/transient-edit)
             ("C-; p"   . my/transient-puni)
             ("C-; P"   . my/transient-project)
             ("C-; d d" . my/transient-dap)))

    ) ; end of transientメニュー設定========================================================


  (leaf *各種便利機能=====================================================================
    :config

    (leaf *キーバインド表示---------------------------------------------------------------
      :config
      (leaf which-key
        :doc "Emacs 30からビルトイン"
        :global-minor-mode which-key-mode
        :config
        ;; C-;リーダーキー用
        (which-key-add-key-based-replacements
          "C-; a"   "AI"
          "C-; a c" "Claude Code IDE"
          "C-; e"   "Edit"
          "C-; d"   "Dev"
          "C-; d u" "Dev UI"
          "C-; d d" "DAP"
          "C-; d t" "Tool"
          "C-; j"   "Jump"
          "C-; o"   "Org"
          "C-; o C" "Org Clock"
          "C-; o c" "org-capture"
          "C-; o c b" "capture business"
          "C-; o c p" "capture private"
          "C-; o c B" "capture book"
          "C-; p"   "Puni"
          "C-; P"   "Project"
          "C-; f"   "File Manager"
          "C-; f f" "Dirvish (dwim)"
          "C-; f d" "Dirvish (全画面)"
          "C-; s"   "Search/Navigation"
          "C-; w"   "Window"
          "C-; w r" "window resize"
          "C-; w u" "winner undo"
          "C-; w U" "winner redo")))

    (leaf *最近使ったファイル-------------------------------------------------------------
      :doc "標準機能(recentf)として具備されている"
      :doc "recentf-open-files使っても良いけど、consult-bufferに表示もされる"
      :global-minor-mode recentf-mode
      :custom
      (recentf-max-saved-items . 20000)
      (recentf-max-menu-items  . 20000)
      (recentf-auto-cleanup    . 'never)
      ;; 要素は正規表現（globではない）。パスは展開済みの絶対パスと照合される
      (recentf-exclude
       . `(,(regexp-quote (expand-file-name package-user-dir))
           ,(regexp-quote (expand-file-name "var/" user-emacs-directory))
           ,(regexp-quote (expand-file-name "etc/" user-emacs-directory))
           "\\.png\\'"
           "\\.jpe?g\\'"
           "\\.org_archive\\'"
           "COMMIT_EDITMSG\\'")))

    (leaf *diredでバッファが増殖しないようにする------------------------------------------
      :doc "ディレクトリ移動時に新しいバッファを作らず、既存のバッファを再利用する"
      :doc "Emacs 28以降は組み込みの変数で対応可能（dired-singleは廃止された）"
      :config
      (leaf dired
        :custom
        (dired-kill-when-opening-new-dired-buffer . t)))

    (leaf *dirvish-diredの代替として使う--------------------------------------------------
      :doc "dirvish-override-dired-modeでdiredを呼ぶと自動的にdirvishが起動する"
      :config
      (leaf dirvish
        :ensure t
        :init (dirvish-override-dired-mode)
        :config
        (defface dirvish-vc-ignored-state
          '((t :foreground "#555555"))
          "Face for ignored vc state in dirvish.")
        :custom
        (dirvish-attributes . '(nerd-icons vc-state file-size git-msg))
        (dirvish-vc-state-face-alist . '((up-to-date       . nil)
                                         (edited           . dirvish-vc-edited-state)
                                         (added            . dirvish-vc-added-state)
                                         (removed          . dirvish-vc-removed-state)
                                         (missing          . dirvish-vc-missing-state)
                                         (needs-merge      . dirvish-vc-needs-merge-face)
                                         (conflict         . dirvish-vc-conflict-state)
                                         (unlocked-changes . dirvish-vc-locked-state)
                                         (needs-update     . dirvish-vc-needs-update-state)
                                         (ignored          . dirvish-vc-ignored-state)
                                         (unregistered     . dirvish-vc-unregistered-face)))
        :bind (("C-; f f" . dirvish-dwim)   ; 分割中はその場/単独ならフルフレーム
               ("C-; f d" . dirvish)        ; 常にフルフレームのリッチ表示
               ("C-; f s" . dirvish-side))))

    (leaf *ミニバッファで補完UI-----------------------------------------------------------
      :doc "Emacs28から標準添付されるfido-vertical-modeがあったりする"
      :doc "が、Tabでしゅっとしてくれなかったり、そもそも情報少ないのでverticoを用いる"
      :config
      (leaf vertico
        :url "https://github.com/minad/vertico"
        :ensure t
        :config
        ;; https://qiita.com/nobuyuki86/items/4150d5ec433e62757951 より
        (defvar +vertico-current-arrow t)
        (cl-defmethod vertico--format-candidate :around
          (cand prefix suffix index start &context ((and +vertico-current-arrow
                                                         (not (bound-and-true-p vertico-flat-mode)))
                                                    (eql t)))
          (setq cand (cl-call-next-method cand prefix suffix index start))
          (let ((arrow " "))
            (if (bound-and-true-p vertico-grid-mode)
                (if (= vertico--index index)
                    (concat arrow " " cand)
                  (concat #("_" 0 1 (display " ")) cand))
              (if (= vertico--index index)
                  (concat " " arrow " " cand)
                (concat "    " cand)))))
        :custom
        (vertico-count . 15)   ; 表示数
        (vertico-resize . nil) ; 固定サイズで表示
        (vertico-cycle . t)    ; 循環スクロール
        :hook
        (after-init-hook . vertico-mode)
        (after-init-hook . savehist-mode) ; 順番を保存
        )
      (leaf vertico-directory
        :doc "verticoに同梱の拡張。ファイル選択中にDEL(C-h)/M-DELでパスを1階層ずつ削除できる"
        :doc "~/ や / を入力した時に、それより前の入力を消して表示を整える(tidy)"
        :after vertico
        :bind (:vertico-map
               ("RET"   . vertico-directory-enter)
               ("DEL"   . vertico-directory-delete-char)
               ("M-DEL" . vertico-directory-delete-word))
        :hook (rfn-eshadow-update-overlay-hook . vertico-directory-tidy)))

    (leaf *色々な局面で便利な補完を実行---------------------------------------------------
      :doc "consult.elを今まで適当にコピペ設定で使っていたが、ちゃんと設定していく"
      :doc "と、書いたけど、機能の多さに面食らっているので、一気にやらずに育てていくのが良いと思った"
      :config
      (leaf consult
        :url "https://github.com/minad/consult"
        :ensure t
        :bind (;; 標準コマンドの置き換え
               ("C-s" . consult-line)                       ; isearch-forward → バッファ内検索
               ("C-x b" . consult-buffer)                   ; switch-to-buffer → バッファ切替
               ("C-x 4 b" . consult-buffer-other-window)    ; 別ウィンドウでバッファ切替
               ("C-x 5 b" . consult-buffer-other-frame)     ; 別フレームでバッファ切替
               ("C-x p b" . consult-project-buffer)         ; プロジェクト内バッファ切替
               ("C-x r b" . consult-bookmark)               ; bookmark-jump → ブックマーク
               ([remap yank-pop] . consult-yank-pop)        ; M-y: kill-ringをプレビュー選択
               ([remap goto-line] . consult-goto-line)))    ; M-g g: 行番号プレビュー
      (leaf *consult-keybinds
        :bind (;; ナビゲーション
               ("C-; s i" . consult-imenu)              ; 関数・見出し等へジャンプ
               ("C-; s o" . consult-outline)            ; アウトラインへジャンプ
               ("C-; s m" . consult-mark)               ; マーク履歴へジャンプ
               ("C-; s k" . consult-global-mark)        ; グローバルマーク履歴へジャンプ
               ;; 検索
               ("C-; s g" . consult-ripgrep)            ; grepでファイル内容検索
               ("C-; s d" . consult-fd)                 ; fdでファイル名検索
               ;; カスタム
               ("C-; s f" . consult-flymake)            ; flymakeエラー一覧
               ("C-; s y" . consult-yank-from-kill-ring)))) ; killringから選んでyank

    (leaf *補完パネルに追加情報を表示-----------------------------------------------------
      :config
      ;; 右側に色々と情報を追加
      (leaf marginalia
        :url "https://github.com/minad/marginalia"
        :ensure t
        :custom (marginalia-align . 'right)
        :hook (after-init-hook . marginalia-mode))
      ;; nerdアイコンを付与
      (leaf nerd-icons-completion
        :url "https://github.com/rainstormstudio/nerd-icons-completion"
        :ensure t
        :after marginalia
        :config
        (nerd-icons-completion-mode)
        :hook
        (marginalia-mode-hook . nerd-icons-completion-marginalia-setup)
        )
      )

    (leaf *fuzzyにfindさせる--------------------------------------------------------------
      :doc "設定しているorderless-literalは、hogeを「*hoge*」としてfindしてくれる"
      :doc "completion-ignore-caseで大文字小文字を常に無視"
      :doc "basicはorderlessでマッチしない場面（一部のcapfなど）のフォールバック"
      :doc "ファイル補完はpartial-completionで ~/.c/em → ~/.config/emacs のように展開できる"
      :config
      (leaf orderless
        :url "https://github.com/oantolin/orderless"
        :ensure t
        :custom
        ((completion-styles . '(orderless basic))
         (completion-category-defaults . nil)
         ;; lsp-capf: lsp-modeの補完候補もorderlessで絞り込む（lsp-mode標準はサーバ側の絞り込みのみ）
         ;; overridesはlsp-modeがcompletion-category-defaultsに入れる設定より優先される
         (completion-category-overrides . '((file (styles partial-completion))
                                            (lsp-capf (styles orderless basic))))
         (completion-ignore-case . t)
         (orderless-matching-styles
          . '(orderless-literal)))))

    (leaf *特定ディレクトリ配下をプロジェクトとして扱う-----------------------------------
      :doc "Emacs標準のproject.elを使う（projectileから移行）"
      :doc "consult・treemacs・doom-modeline・magitなど、周辺パッケージもproject.elに対応している"
      :doc "標準のキーバインドは C-x p（プロジェクト用プレフィックス）。メニューは C-; P"
      :config
      (leaf project
        :custom
        ;; プロジェクトを切り替えたら、メニューを出さずにすぐdiredを開く
        (project-switch-commands . 'project-dired)
        :preface
        (defun my/project-refresh-ghq-projects ()
          "既知のプロジェクトを、ghqで管理しているリポジトリだけにする。"
          (interactive)
          (require 'project)
          (let ((inhibit-message t))
            ;; いったん全て忘れてから、ghqのリポジトリを登録し直す
            (dolist (root (project-known-project-roots))
              (project-forget-project root))
            (dolist (repo (split-string (shell-command-to-string "ghq list -p") "\n" t))
              (when-let* ((pr (project-current nil repo)))
                (project-remember-project pr))))
          (message "Refreshed: %d ghq projects" (length (project-known-project-roots)))))

      (leaf *テストと実装の切り替え
        :doc "標準のfind-sibling-file (Emacs 29+) で、projectileのテスト⇔実装切り替えを代替する"
        :doc "ルールは「対応するファイル名の正規表現」。存在するファイルだけが候補になる"
        :custom
        (find-sibling-rules
         . '(;; Java (Maven/Gradle): src/main/java/.../Foo.java ⇔ src/test/java/.../FooTest.java
             ("src/main/java/\\(.+\\)\\.java\\'" "src/test/java/\\1Test.java")
             ("src/test/java/\\(.+\\)Test\\.java\\'" "src/main/java/\\1.java")
             ;; JS/TS: foo.ts ⇔ foo.test.ts / foo.spec.ts（同じディレクトリ）
             ("\\([^/]+\\)\\.\\(?:test\\|spec\\)\\.\\([jt]sx?\\)\\'" "\\1.\\2")
             ("\\([^/]+\\)\\.\\([jt]sx?\\)\\'" "\\1.test.\\2" "\\1.spec.\\2")
             ;; Python: foo.py ⇔ test_foo.py（同じディレクトリ）
             ("test_\\([^/]+\\)\\.py\\'" "\\1.py")
             ("\\([^/]+\\)\\.py\\'" "test_\\1.py")))))

    (leaf *ツリービュー設定---------------------------------------------------------------
      :doc "NeoTreeとかもあるけど、他のプラグインと統合しやすそうなTreemacsを選択"
      :config
      (leaf treemacs
        :url "https://github.com/Alexander-Miller/treemacs"
        :ensure t
        :custom
        (treemacs-no-png-images . t)                    ; nerd-iconsを使うのでpng不要
        :init
        ;; GUIのみテキストサイズを小さく
        (when (display-graphic-p)
          (setq treemacs-text-scale -1))
        :config
        (treemacs-follow-mode t)                        ; 追従させる
        (treemacs-project-follow-mode t)                ; 現在のプロジェクト(project.el)に追従
        (treemacs-filewatch-mode t)                     ; 外部でファイルが増えたり減ったり名前変わっても反映
        (treemacs-fringe-indicator-mode 'always)        ; 選択されてるインジケーターを常に表示
        (treemacs-hide-gitignored-files-mode nil)       ; gitignore指定されていても表示
        :hook
        (treemacs-mode-hook . (lambda() (display-line-numbers-mode 0)))
        )
      (leaf treemacs-nerd-icons
        :url "https://github.com/rainstormstudio/treemacs-nerd-icons"
        :ensure t
        :after treemacs
        :require t
        :config (treemacs-load-theme "nerd-icons"))
      )

    (leaf *編集中にぺろんと補完するやつ---------------------------------------------------
      :doc "companyにお世話になっていたけど、令和はcorfu+capeらしいので試す"
      :doc "Emacs 31からTTYでもchild frameが使えるので、CUIでもそのまま動作する（corfu-terminalは不要になった）"
      :config
      (leaf corfu
        :url "https://github.com/minad/corfu"
        :ensure t
        :hook (emacs-startup-hook . global-corfu-mode)
        :custom ((corfu-auto . t)            ; 入力時に自動的に補完候補を表示
                 (corfu-auto-delay . 0.2)    ; 自動補完の遅延時間
                 (corfu-auto-prefix . 2)     ; 自動補完が有効になる入力文字数
                 (corfu-cycle . t)           ; 候補リストを循環
                 (corfu-quit-no-match . t)   ; 候補がない場合に補完を終了
                 (corfu-preselect . 'first)  ; 最初の候補を事前選択
                 (corfu-scroll-margin . 2))  ; 候補スクロール開始位置が候補ウィンドウの下から何行目か
        :bind (:corfu-map
               ([tab] . corfu-insert)      ; Tab キーで補完を確定
               ("RET" . nil)               ; Enter キーで補完を無効化（デフォルトの動作に戻す）
               ("C-[" . corfu-quit)        ; C-[で補完キャンセル
               )
        :config
        ;; nerd-iconの利用
        (leaf nerd-icons-corfu
          :url "https://github.com/LuigiPiucco/nerd-icons-corfu"
          :ensure t
          :after (nerd-icons corfu)
          :config
          (add-to-list 'corfu-margin-formatters #'nerd-icons-corfu-formatter)
          ;; 無理やりスペースの幅を調整する(20241202.2355の元コードから。Ambiguous-width characters絡みの問題と理解している)
          ;; 元コードを上書きしたいので、customは使わない
          (setq nerd-icons-corfu--space  "  ")))
      ;; 続いてcape
      (leaf cape
        :doc "Emacsの標準補完機能であるcapfsと統合する。"
        :doc "よってもってつまりはlsp-modeとか各種言語のメジャーモードとかでそれそのまま使えてしまう という理解"
        :url "https://github.com/minad/cape"
        :ensure t
        :after corfu
        :hook
        ;; モード別のcapfはバッファローカルに追加する（add-to-listだとグローバル値を汚す）
        ;; prog-mode: キーワードと略語
        (prog-mode-hook . (lambda ()
                            (add-hook 'completion-at-point-functions #'cape-keyword nil t)
                            (add-hook 'completion-at-point-functions #'cape-abbrev nil t)))
        ;; emacs-lisp: Elispシンボルとブロック
        (emacs-lisp-mode-hook . (lambda ()
                                  (add-hook 'completion-at-point-functions #'cape-elisp-symbol nil t)
                                  (add-hook 'completion-at-point-functions #'cape-elisp-block nil t)))
        ;; org-mode: TeXコマンド
        (org-mode-hook . (lambda ()
                           (add-hook 'completion-at-point-functions #'cape-tex nil t)))
        :config
        ;; グローバル: どのモードでも有用なバックエンド
        (add-to-list 'completion-at-point-functions #'cape-emoji)     ; 絵文字
        (add-to-list 'completion-at-point-functions #'cape-history)   ; 履歴
        (add-to-list 'completion-at-point-functions #'cape-file)      ; ファイル名
        (add-to-list 'completion-at-point-functions #'cape-dabbrev)   ; バッファ内単語
        ;; 以下は特定用途向け。必要時に有効化する
        ;; (add-to-list 'completion-at-point-functions #'cape-dict)      ; 辞書ファイル（遅い）
        ;; (add-to-list 'completion-at-point-functions #'cape-line)      ; 行全体補完
        ;; (add-to-list 'completion-at-point-functions #'cape-rfc1345)   ; RFC1345 Unicode
        ;; (add-to-list 'completion-at-point-functions #'cape-sgml)      ; SGMLエンティティ
        ;; lsp-java起動したら、lsp-modeかlsp-javaかわからんけどcompany使おうとしているログ出てきたので潰す
        (with-eval-after-load 'lsp-mode (setq lsp-completion-provider :none))
        ))

    (leaf *アクション決めて対象選択ではなく、対象からアクションを実行する-----------------
      :config
      (leaf embark
        :url "https://github.com/oantolin/embark"
        :ensure t
        :bind (("C-." . embark-act))
               ;; ("C-," . embark-dwim) ; embark-act → RET でデフォルトアクション実行と同じ
               ;; embark-export は C-. → E で使えるので専用キー不要
               ;; キーの続き一覧は、プレフィックスの後に ? か F1（例: C-; ?）でembark形式の一覧が出る
               ;; （C-hはバックスペースに置き換えているので、プレフィックスの後のC-hはヘルプにならない）
        :preface
        (defun my/embark-prefix-help-command ()
          "? や F1 でも、embarkのプレフィックスヘルプを出す。
`embark-prefix-help-command' は最後のキーが `help-char'(C-h) の時しか
そのキーを取り除かないため、? で呼ぶと何も出ない。
最後のキーが `help-char' か `help-event-list' のキーなら取り除き、
残りのプレフィックスのキー一覧を `embark-bindings-in-keymap' で出す。"
          (interactive)
          (let* ((keys (this-command-keys-vector))
                 (last-key (and (> (length keys) 0) (aref keys (1- (length keys)))))
                 (prefix (if (or (eql last-key help-char) (memq last-key help-event-list))
                             (seq-take keys (1- (length keys)))
                           keys))
                 (keymap (key-binding prefix 'accept-default)))
            (when (keymapp keymap)
              (minibuffer-with-setup-hook
                  (lambda ()
                    (let ((pt (- (minibuffer-prompt-end) 2)))
                      (overlay-put (make-overlay pt pt) 'before-string
                                   (format " under %s" (key-description prefix)))))
                (embark-bindings-in-keymap keymap)))))
        :custom
        (prefix-help-command . #'my/embark-prefix-help-command) ;; Embarkを用いたキーバインドヘルプ改善
        ;; アクション一覧の表示は embark 標準の embark-mixed-indicator に任せる
        ;; （which-keyの内部関数に頼る自前インジケータは、Emacsの更新で壊れやすいのでやめた）
        ;; すぐにキーを押せば一覧は出ず、少し待つと一覧がポップアップする
        (embark-mixed-indicator-delay . 0.5))
      ;; embark-consultの導入
      (leaf embark-consult
        :ensure t
        :hook
        (embark-collect-mode-hook . consult-preview-at-point-mode))
      )

    (leaf *ediff設定----------------------------------------------------------------------
      :doc "ediffを1フレーム内で左右分割表示にする（デフォルトの複数フレーム表示を避ける）"
      :custom (ediff-window-setup-function . 'ediff-setup-windows-plain))

    (leaf *構文チェック-------------------------------------------------------------------
      :doc "flymakeかflycheckか悩んだけど、flymakeでいくことにした。どちらでも良さそうではある"
      :config
      (leaf flymake
        :hook
        ((prog-mode-hook . flymake-mode)) ; プログラミングモードで自動有効化
        :custom
        ((flymake-no-changes-timeout . 3.0)   ; 編集後のチェック開始までの待ち時間
         (flymake-start-on-save-buffer . t)   ; 保存時にもチェックを実行
         (flymake-start-on-flymake-mode . t)) ; flymake-mode 有効化時にすぐチェック
)
      )

    (leaf *git使うための諸々--------------------------------------------------------------
      :config
      (leaf magit
        :doc "git扱う時の定番"
        :doc "magit-statusで?キーを押すとコマンド一覧が出るので「迷ったらまず?」を覚えておくとよい とのこと"
        :url "https://github.com/magit/magit"
        :ensure t
        ;; 以下パフォーマンス改善の設定。see->https://misohena.jp/blog/2022-11-13-improve-magit-commiting-performance-on-windows.html
        :custom (magit-auto-revert-mode . nil)
        :preface
        (defun my/magit ()
          "magitを開く。vtermの場合はシェルのカレントディレクトリで開く"
          (interactive)
          (if (and (eq major-mode 'vterm-mode) (bound-and-true-p vterm--process))
              ;; vterm: シェルのカレントディレクトリを取得してmagitを開く
              (let* ((pid (process-id vterm--process))
                     (dir (cond
                           ;; Linux: /procからcwdを取得 (未検証)
                           ((eq system-type 'gnu/linux)
                            (file-truename (format "/proc/%d/cwd" pid)))
                           ;; macOS: lsofでcwd取得し、awkでPIDフィルタリング
                           ((eq system-type 'darwin)
                            (string-trim
                             (shell-command-to-string
                              (format "lsof -d cwd 2>/dev/null | awk -v pid=%d '$2 == pid {print $NF}'" pid)))))))
                (magit-status dir))
            ;; vterm以外: 通常のmagit-status
            (magit-status)))
)
      (leaf forge
        :doc "GitHubのプルリクエストやissueの操作。Gitlabとかも対応しているぽい"
        :url "https://github.com/magit/forge"
        :ensure t
        :after magit)
      (leaf git-gutter
        :doc "gitの差分表示"
        :url ""
        :ensure t
        :global-minor-mode global-git-gutter-mode))

    (leaf *Claude Code統合----------------------------------------------------------------
      :doc "EmacsからClaude Codeを使えるようにする"
      :config
      (leaf claude-code-ide
        :url "https://github.com/manzaltu/claude-code-ide.el"
        :doc "Claude Code IDE integration for Emacs with MCP"
        :vc (:url "https://github.com/manzaltu/claude-code-ide.el")
        :commands (claude-code-ide claude-code-ide-menu claude-code-ide-send-region claude-code-ide-fix-error)
        :config
        (claude-code-ide-emacs-tools-setup)
        ;; envrc はバッファローカルに process-environment を設定するが、vterm は
        ;; 新規バッファでプロセスを起動するため direnv の環境変数が引き継がれない。
        ;; inheritenv で起動元バッファの環境を新規バッファに伝播させる。
        (leaf inheritenv
          :ensure t
          :config
          (inheritenv-add-advice 'claude-code-ide--create-terminal-session)))
      (leaf *claude-code-keybinds
        :doc ":commandsによる遅延ロードだと:config内が実行されないため、キーバインドは別ブロックで定義"
        :bind (("C-; a c i" . claude-code-ide)
               ("C-; a c m" . claude-code-ide-menu)
               ("C-; a c s" . claude-code-ide-send-region)
               ("C-; a c f" . claude-code-ide-fix-error))))

    (leaf *ジャンプ操作を便利に -----------------------------------------------------------
      :config
      (leaf avy
        :url "https://github.com/abo-abo/avy"
        :ensure t
        :custom (avy-timeout-seconds . 0.5))
      ;; avyジャンプ
      (leaf *avy-keybinds
        :bind (("C-; j w" . avy-goto-word-1)  ; 単語ジャンプ
               ("C-; j f" . avy-goto-char)    ; 文字検索
               ("C-; j j" . avy-goto-line)))) ; 行ジャンプ

    (leaf *バッファとウィンドウを閉じる---------------------------------------------------
      :doc "標準関数だがC-;リーダーに追加"
      :config
      (leaf *kill-buffer-and-window-keybinds
        :bind (("C-; w q" . kill-buffer-and-window))))

    ) ; end of 各種便利機能===============================================================

  (leaf *メジャーモード設定===============================================================
    :config

    (leaf *Emacsでterminalを使うぞ--------------------------------------------------------
      :config
      (defun my/terminal-mode-setup ()
        "ターミナルバッファ共通の表示設定を無効化する"
        (display-line-numbers-mode 0)
        (setq show-trailing-whitespace nil)
        (volatile-highlights-mode -1)
        (puni-disable-puni-mode))

      (leaf vterm
        :doc "wsl上だと日本語が入力できなかったり出力おかしかったりするけど、でも最低限使えるので良いかなと"
        :url "https://github.com/akermu/emacs-libvterm"
        :ensure t
        :custom
        (vterm-max-scrollback . 100000)
        (vterm-buffer-name-string . "vterm: %s")
        ;; C-hをバックスペースとしてターミナルに送信
        :bind (:vterm-mode-map
               ("C-h" . vterm-send-C-h))
        :hook
        (vterm-mode-hook . my/terminal-mode-setup))
      (leaf vterm-toggle
        :ensure t)

      (leaf eat
        :doc "純Elispなターミナルエミュレータ。ネイティブモジュール不要でvtermより軽量"
        :url "https://codeberg.org/akib/emacs-eat"
        :ensure t
        ;; 初回または eat パッケージ更新後に M-x eat-compile-terminfo を実行してターミナル定義をインストールする
        ;; （未実行だと「can't find terminal definition for eat-truecolor」エラーが出る）
        :preface
        (defun my/eat-toggle ()
          "eat を画面下部の分割ウィンドウでトグルする。vterm-toggle と同様の挙動"
          (interactive)
          (if-let* ((win (get-buffer-window "*eat*")))
              (delete-window win)
            (let ((eat-buf (or (get-buffer "*eat*")
                               ;; eat 内部の pop-to-buffer-same-window を封じてバッファだけ作る
                               (progn
                                 (cl-letf (((symbol-function 'pop-to-buffer-same-window) #'ignore))
                                   (eat))
                                 (get-buffer "*eat*")))))
              (select-window
               (display-buffer-in-side-window
                eat-buf
                '((side . bottom) (slot . 0) (window-height . 0.3)))))))
        :hook
        (eat-mode-hook . my/terminal-mode-setup)
        :config
        ;; macOSでは同梱terminfo（Linuxビルド）が壊れており、backspaceが
        ;; 前方スペース挿入になる（eat issue #45）。未コンパイルなら自動で
        ;; tic再コンパイルする。terminfoディレクトリはバージョン付きパス配下
        ;; なので、パッケージ更新時はマーカーが消えて自動再コンパイルされる。
        (defun my/eat-ensure-terminfo ()
          "macOSでeatのterminfoが未コンパイルなら自動コンパイルする。"
          (when (eq system-type 'darwin)
            (let ((marker (expand-file-name ".compiled-on-darwin"
                                            eat-term-terminfo-directory)))
              (unless (file-exists-p marker)
                (if (not (executable-find "tic"))
                    (message "eat: ticが見つからずterminfoを自動コンパイルできません")
                  (eat-compile-terminfo)
                  (make-directory eat-term-terminfo-directory 'parents)
                  (write-region "" nil marker nil 'silent))))))
        (my/eat-ensure-terminfo))
      )


    (leaf *今度こそorg-modeと仲良くなる---------------------------------------------------
      :config
      ;; 新規orgファイル作成時にヘッダを自動挿入
      (leaf *org-auto-insert
        :doc "auto-insert-modeを使って新規orgファイルにヘッダテンプレートを挿入"
        :doc "--- OPTIONS設定 ---"
        :doc "toc:t     → 目次を生成する"
        :doc "num:t     → 見出しに番号を付ける"
        :doc "^:nil     → _ や ^ を上付き・下付き文字として解釈しない（ファイル名等が崩れるのを防ぐ）"
        :doc "--- PROPERTY設定 ---"
        :doc ":exports both    → org-babelでコードと結果の両方をエクスポート"
        :doc ":eval no-export  → エクスポート時はコードを実行しない（安全性のため）"
        :doc "--- STARTUP設定 ---"
        :doc "showall   → ファイルを開いた時にすべて展開"
        :doc "indent    → 見出しレベルに応じてインデント表示"
        :config
        (auto-insert-mode t)
        (setq auto-insert-query nil)  ; 挿入確認を省略
        (define-auto-insert
          '("\\.org\\'" . "Org-mode file")
          '(nil
            "#+TITLE: " (file-name-base (buffer-file-name)) "\n"
            "#+DATE: " (format-time-string "[%Y-%m-%d %a %H:%M]") "\n"
            "#+LANGUAGE: ja\n"
            "#+OPTIONS: toc:t num:t ^:nil\n"
            "#+PROPERTY: header-args :exports both :eval no-export\n"
            "#+STARTUP: showall indent\n"
            "\n")))

      (leaf org
        :doc "org-mode設定"
        :url "https://git.savannah.gnu.org/cgit/emacs/org-mode.git/"
        :ensure t
        :preface
        (defun business-journal ()
          "お仕事用Journalエントリ"
          (interactive)
          (setq org-journal-dir "~/note/business/journal")
          (org-journal-new-entry t))
        (defun private-journal ()
          "プライベート用Journalエントリ"
          (interactive)
          (setq org-journal-dir "~/note/private/journal")
          (org-journal-new-entry t))
        :preface
        (defvar my/org-journal-target "~/note/business/journal"
          "org-captureが格納対象とするjournalディレクトリ。")
        (defun my/org-journal-find-location ()
          "org-captureから`my/org-journal-target'の今日のエントリにキャプチャする"
          (setq org-journal-dir my/org-journal-target)
          (org-journal-new-entry t)
          (goto-char (point-max)))
        (defun my/org-capture-business ()
          "business journalに対してorg-captureする"
          (interactive)
          (let ((my/org-journal-target "~/note/business/journal"))
            (org-capture)))
        (defun my/org-capture-private ()
          "private journalに対してorg-captureする"
          (interactive)
          (let ((my/org-journal-target "~/note/private/journal"))
            (org-capture)))
        :preface
        (defvar my/book-dir "~/note/private/memo/book/"
          "読書記録を1冊1ファイルで保存するディレクトリ。")
        (defvar my/book-capture-templates
          '(("b" "BOOK" plain (function my/book-capture-new-file) "%?"))
          "BOOKキャプチャ専用のテンプレート。business/private用のorg-capture-templatesには混ぜない。")
        ;; org-capture-templatesをletで動的束縛するより前に、コンパイラへ特殊変数だと伝えておく
        ;; (org本体のdefcustomより先にバイトコンパイルされると"lexical var"エラーになるため)
        (defvar org-capture-templates)
        (defun my/book--sanitize-filename (title)
          "ファイル名に使えないスラッシュ・コロンを置換する"
          (replace-regexp-in-string "[/:]" "_" title))
        (defun my/book-capture-new-file ()
          "org-captureから新しい本の記録ファイルを作成し、読書記録/読書メモのひな形を挿入してクロックインする"
          (let ((title (read-string "本のタイトル: ")))
            (unless (file-directory-p my/book-dir)
              (make-directory my/book-dir t))
            ;; auto-insertには頼らず、このファイルの共通ヘッダは自前で挿入する
            (let ((find-file-hook (remq 'auto-insert find-file-hook)))
              (find-file (expand-file-name (concat (my/book--sanitize-filename title) ".org") my/book-dir)))
            ;; 新規ファイルが何らかの理由でread-onlyになっていた場合に備えて明示的に解除する
            (setq buffer-read-only nil)
            (goto-char (point-max))
            ;; 共通ヘッダ(他のorgファイルと同内容)+本の記録用設定を1回だけ追加する
            (when (= (buffer-size) 0)
              (insert "#+TITLE: " title "\n"
                      "#+DATE: " (format-time-string "[%Y-%m-%d %a %H:%M]") "\n"
                      "#+LANGUAGE: ja\n"
                      "#+OPTIONS: toc:t num:t ^:nil\n"
                      "#+PROPERTY: header-args :exports both :eval no-export\n"
                      "#+STARTUP: showall indent\n"
                      "#+CATEGORY: book\n\n"))
            (goto-char (point-max))
            ;; 読書記録は普段のTODO確認でノイズにならないよう一律優先度Z(最低)にする
            (insert (format "* %s\n** 読書記録\n*** TODO [#Z] 読書：%s：初回\n** 読書メモ\n*** 初回\n"
                             title title))
            (save-excursion
              (re-search-backward "^\\*\\*\\* TODO")
              (org-clock-in))
            (goto-char (point-max))))
        (defun my/org-capture-book ()
          "business/privateのメニューには出さず、BOOKキャプチャを直接起動する"
          (interactive)
          (let ((org-capture-templates my/book-capture-templates))
            (org-capture nil "b")))
        :custom (;; 状態を変えた日時をLOGBOOKに記録する(! → タイムスタンプ、@ → タイムスタンプ+コメント)
                 ;; WAITING(w@/!) → 入るときは理由を書き、出るときはタイムスタンプだけ
                 ;; claude-slack-botも同じ形で記録する(journal_todos.pyのchange_state)
                 (org-todo-keywords . '((sequence "TODO(t!)" "DOING(d!)" "WAITING(w@/!)" "|" "DONE(D!)" "CANCELED(C@)")))
                 (org-log-done . 'time)       ; DONEでCLOSEDタイムスタンプを挿入
                 (org-log-into-drawer . t)    ; ログをLOGBOOKドロワーにまとめる
                 (org-hide-emphasis-markers . t) ; =~*/_ などの装飾記号を非表示
                 (org-todo-keyword-faces . '(("TODO"     . warning)
                                             ("DOING"    . success)
                                             ("WAITING"  . font-lock-constant-face)
                                             ("DONE"     . org-done)
                                             ("CANCELED" . shadow)))
                 (org-agenda-log-mode-items . '(closed clock state)) ; agendaのlog mode(l)に状態の変化も出す
                 (org-agenda-files . '("~/note/business/journal"
                                       "~/note/private/journal"
                                       "~/note/private/memo/book"))
                 (org-capture-templates
                  . '(("t" "TODO" plain (function my/org-journal-find-location)
                       "** TODO [#B] %?\nDEADLINE: %^t\n:PROPERTIES:\n:ADDED: %U\n:Effort: %^{Effort}\n:END:")
                      ("m" "MEMO" plain (function my/org-journal-find-location)
                       "** MEMO %?\n:PROPERTIES:\n:ADDED: %U\n:END:")
                      ("M" "MTG" plain (function my/org-journal-find-location)
                       "** MTG %?\n:PROPERTIES:\n:ADDED: %U\n:ATTENDEES: %^{出席者}\n:START_TIME: %^T\n:END_TIME: %^T\n:END:\n   - ")
                      ("w" "WORK" plain (function my/org-journal-find-location)
                       "** WORK %^{作業内容}\n:PROPERTIES:\n:ADDED: %U\n:Effort: %^{Effort}\n:END:\n   %T"))))
        :preface
        ;; org-babelの言語設定を一度だけ遅延ロード
        (defvar my/org-babel-loaded nil)
        (defun my/org-babel-load-languages ()
          (unless my/org-babel-loaded
            (org-babel-do-load-languages
             'org-babel-load-languages
             '((shell    . t)
               (plantuml . t)
               (dot      . t)
               (gnuplot  . t)
               (latex    . t)
               (C        . t)
               (java     . t)
               (clojure  . t)
               (python   . t)
               (js       . t)
               (css      . t)
               (sql      . t)))
            (setq my/org-babel-loaded t)))
        :hook (org-mode-hook . my/org-babel-load-languages)
        :config
        ;; org-journalを利用する
        (leaf org-journal
          :doc "ジャーナル"
          :doc "org-journal-dirは、org設定のprefaceで実施"
          :url "https://github.com/bastibe/org-journal"
          :doc "--- ヘッダテンプレートの設定内容 ---"
          :doc "show2levels → 日付(L1)と見出し(L2)まで表示、本文は畳む"
          :doc "その他の設定は *org-auto-insert を参照"
          :ensure t
          :custom
          (org-journal-file-type . 'monthly)
          (org-journal-date-format . "%Y-%m-%d, %A")
          (org-journal-time-format . "")
          (org-journal-file-format . "journal-%Y%m.org")
          ;; 新規ジャーナルファイル作成時のヘッダテンプレート
          (org-journal-file-header . "#+TITLE: Journal %Y-%m\n#+LANGUAGE: ja\n#+OPTIONS: toc:t num:t ^:nil\n#+PROPERTY: header-args :exports both :eval no-export\n#+STARTUP: show2levels indent\n\n"))
        (leaf org-appear
          :doc "カーソルが乗ったときだけ装飾記号(=~*/_ など)を表示"
          :url "https://github.com/awth13/org-appear"
          :ensure t
          :hook (org-mode-hook . org-appear-mode))
        )
      (leaf *org-keybinds
        :bind (("C-; o l" . org-store-link)
               ("C-; o L" . org-insert-link)
               ("C-; o i" . org-insert-structure-template)
               ("C-; o s" . org-edit-special)
               ("C-; o o" . org-open-at-point)
               ("C-; o a" . org-agenda)
               ("C-; o c b" . my/org-capture-business)
               ("C-; o c p" . my/org-capture-private)
               ("C-; o c B" . my/org-capture-book)
               ("C-; o b" . business-journal)
               ("C-; o p" . private-journal)
               ("C-; o C i" . org-clock-in)
               ("C-; o C o" . org-clock-out)
               ("C-; o C d" . org-clock-display)
               ("C-; o C c" . org-clock-cancel)
               ("C-; o C r" . org-clock-report)))
      )

    (leaf *Markdownを扱うよ----------------------------------------------------------------
      :config
      (leaf markdown-mode
        :url "https://github.com/jrblevin/markdown-mode"
        :ensure t
        :mode ("\\.md\\'" "\\.markdown\\'")))

    (leaf *mermaid図をmarkdown-view-modeで表示--------------------------------------------------
      :doc "markdown-view-modeでmermaid記法のコードブロックをSVG画像として表示する。mmdc(mermaid-cli)が必要。"
      :config
      (defvar-local my/mermaid-temp-files nil
        "このバッファのmermaidレンダリングで生成した一時ファイルのリスト。")

      (defun my/mermaid-cleanup-temp-files ()
        "mermaid用一時ファイルを削除する。"
        (dolist (file my/mermaid-temp-files)
          (when (file-exists-p file)
            (delete-file file)))
        (setq my/mermaid-temp-files nil))

      (defun my/markdown-render-mermaid-blocks ()
        "バッファ内のmermaidコードブロックをSVG画像としてオーバーレイ表示する。
mmdc が見つからない場合はスキップ。"
        (interactive)
        (when (executable-find "mmdc")
          (save-excursion
            (goto-char (point-min))
            (while (re-search-forward "^```mermaid\n\\(\\(?:.*\n\\)*?\\)```" nil t)
              (let* ((code (match-string 1))
                     (beg  (match-beginning 0))
                     (end  (match-end 0))
                     (in-file  (make-temp-file "emacs-mermaid-" nil ".mmd"))
                     ;; librsvgはmmdcが出力する<foreignObject>(HTMLラベル)を描画できず
                     ;; 文字が消えるため、ChromiumがラスタライズするPNGで出力する。
                     (out-file (concat (file-name-sans-extension in-file) ".png")))
                (write-region code nil in-file nil 'silent)
                (push in-file my/mermaid-temp-files)
                (when (= 0 (call-process "mmdc" nil "*mermaid-errors*" nil
                                          "-i" in-file "-o" out-file))
                  (when (file-exists-p out-file)
                    (push out-file my/mermaid-temp-files)
                    (let ((ov (make-overlay beg end)))
                      (overlay-put ov 'display
                                   (create-image out-file 'png nil
                                                 :max-width (- (window-body-width nil t) 40)))
                      (overlay-put ov 'mermaid-overlay t))))))))
        (add-hook 'kill-buffer-hook #'my/mermaid-cleanup-temp-files nil t))

      (add-hook 'markdown-view-mode-hook #'my/markdown-render-mermaid-blocks))

    (leaf *テーブルをピクセル単位で整列-----------------------------------------------------
      :doc "日本語や絵文字を含むテーブルでも綺麗に揃える"
      :config
      (leaf valign
        :url "https://github.com/casouri/valign"
        :ensure t
        :hook ((org-mode-hook . valign-mode)
               (markdown-mode-hook . valign-mode))))

    (leaf *lspモード----------------------------------------------------------------------
      :doc "eglot使いたいなと思いつつ、lsp-javaがlsp-mode前提ぽいのでlsp-modeで作っていく"
      :config
      (leaf lsp-mode
        :doc "LSPクライアント本体"
        :url "https://github.com/emacs-lsp/lsp-mode"
        :ensure t
        :custom ((lsp-keymap-prefix . "C-c l")
                 ;; 大規模プロジェクト向けパフォーマンスチューニング
                 (lsp-idle-delay . 0.5)            ; 編集からサーバへの通知間隔(秒)
                 (lsp-response-timeout . 30)        ; レスポンスタイムアウト(秒)
                 (lsp-file-watch-threshold . 5000)) ; ファイル監視の上限数
        :init
        ;; LSPの大きなJSONレスポンスを効率よく読むため1MBに拡張(デフォルト4KB)
        (setq read-process-output-max (* 1024 1024))
        :hook (lsp-mode-hook . lsp-enable-which-key-integration)
        :config
        ;; --- emacs-lsp-booster ---
        ;; https://github.com/blahgeek/emacs-lsp-booster
        ;; LSPサーバとの間に小さなプログラムを挟み、JSONをEmacsが速く読める形に変換してもらう
        ;; emacs-lsp-booster が PATH に無ければ何もしない（nixpkgs#emacs-lsp-booster で導入）
        ;; lsp-use-plists が有効であることが前提（early-init.el の LSP_USE_PLISTS を参照）
        (defun my/lsp-booster--advice-json-parse (old-fn &rest args)
          "boosterが返すバイトコードを読み、だめなら通常のJSONとして読む。"
          (or (when (equal (following-char) ?#)
                (let ((bytecode (read (current-buffer))))
                  (when (byte-code-function-p bytecode)
                    (funcall bytecode))))
              (apply old-fn args)))
        (defun my/lsp-booster--advice-final-command (old-fn cmd &optional test?)
          "LSPサーバの起動コマンドの前に emacs-lsp-booster を付ける。"
          (let ((orig-result (funcall old-fn cmd test?)))
            (if (and (not test?)                             ; lsp-server-present? の判定時は付けない
                     (not (file-remote-p default-directory)) ; リモートは対象外
                     lsp-use-plists
                     (not (functionp 'json-rpc-connection))  ; ネイティブjson-rpcがあれば不要
                     (executable-find "emacs-lsp-booster"))
                (progn
                  ;; exec-pathから解決したフルパスを渡す（PATHに無いサーバでも起動できるように）
                  (when-let* ((command-from-exec-path (executable-find (car orig-result))))
                    (setcar orig-result command-from-exec-path))
                  (cons "emacs-lsp-booster" orig-result))
              orig-result)))
        (advice-add 'json-parse-buffer :around #'my/lsp-booster--advice-json-parse)
        (advice-add 'lsp-resolve-final-command :around #'my/lsp-booster--advice-final-command))
      (leaf lsp-ui
        :doc "ハイレベルなUIを提供してくれるらしい。が、まだちゃんとわかってない"
        :doc "https://qiita.com/Ladicle/items/feb5f9dce9adf89652cf#emacs26の機能をフル活用したモダンなui----lsp-ui を参考にすると良いかもしれない"
        :url "https://github.com/emacs-lsp/lsp-ui"
        :ensure t
        :hook ((lsp-mode-hook . lsp-ui-mode)))
      (leaf lsp-treemacs
        :doc "treemacsを使ってシンボル一覧を出したり階層出したり色々やる"
        :url "https://github.com/emacs-lsp/lsp-treemacs"
        :ensure t
        :after lsp-mode
        :commands (lsp-treemacs-errors-list lsp-treemacs-symbols)
        :hook (lsp-mode-hook . (lambda () (lsp-treemacs-sync-mode 1)))
)

      (leaf *web開発の諸々 ----------------------------------------------------------------
        :config
        (leaf web-mode
          :doc "HTMLとかその他諸々"
          :doc "Vueファイル用LSPサーバ: vue-language-server / volar (別途インストール要)"
          :doc "  Nix: nix profile install nixpkgs#vue-language-server"
          :doc "  npm: npm install -g @vue/language-server"
          :url "https://web-mode.org"
          :ensure t
          :mode ("\\.html\\'"
                 "\\.htm\\'"
                 "\\.jsp\\'"
                 "\\.djhtml\\'"
                 "\\.vue\\'")
          :hook (web-mode-hook . (lambda ()
                                   (when (and buffer-file-name
                                              (string= (file-name-extension buffer-file-name) "vue"))
                                     (lsp-deferred))))
          :config
          ;; volar (vue-language-server) をVueファイルに対応付ける
          (with-eval-after-load 'lsp-mode
            (add-to-list 'lsp-language-id-configuration '("\\.vue\\'" . "vue"))))
        (leaf css-ts-mode
          :doc "cssを色付け"
          :mode ("\\.css\\'"))
        (leaf simple-httpd
          :doc "シンプルなHTTPサーバ"
          :url "https://github.com/skeeto/emacs-web-server"
          :ensure t
          :commands (httpd-start httpd-stop httpd-serve-directory)))

      (leaf *JSやTS開発の諸々 --------------------------------------------------------------
        :doc "LSPサーバ: typescript-language-server (別途インストール要)"
        :doc "  Nix: nix profile install nixpkgs#nodePackages.typescript-language-server"
        :doc "  npm: npm install -g typescript-language-server typescript"
        :config
        (leaf typescript-ts-mode
          :doc "TypeScriptのビルトインモード"
          :mode (("\\.ts\\'" . typescript-ts-mode)
                 ("\\.tsx\\'" . tsx-ts-mode))
          :hook ((typescript-ts-mode-hook . lsp-deferred)
                 (tsx-ts-mode-hook . lsp-deferred)))
        (leaf js-ts-mode
          :doc "JavaScriptのビルトインモード"
          :mode (("\\.js\\'" . js-ts-mode)
                 ("\\.mjs\\'" . js-ts-mode)
                 ("\\.jsx\\'" . jsx-ts-mode))
          :hook ((js-ts-mode-hook . lsp-deferred)
                 (jsx-ts-mode-hook . lsp-deferred)))
        (leaf json-ts-mode
          :mode ("\\.json\\'"))
        )

      (leaf *yaml ---------------------------------------------------------------------------
        :config
        (leaf yaml-ts-mode
          :mode "\\.yml\\'" "\\.yaml\\'"))

      (leaf *Java開発の諸々 ----------------------------------------------------------------
        :config
        (leaf lsp-java
          :doc "JavaなLSP"
          :doc "LSPサーバ: Eclipse JDT LS (jdtls) は lsp-java が初回起動時に自動ダウンロード"
          :doc "JDKが別途必要: nix profile install nixpkgs#jdk"
          :url "https://github.com/emacs-lsp/lsp-java"
          :ensure t
          :custom
          ;; jdtls の JVM ヒープを増やす(デフォルト 1G は大規模プロジェクトで不足)
          ;; G1GC は大ヒープでの停止時間が短く LSP サーバ向き
          (lsp-java-vmargs . '("-XX:+UseG1GC"
                               "-XX:+UseStringDeduplication"
                               "-Dsun.zip.disableMemoryMapping=true"
                               "-Xmx4G"
                               "-Xms512m"))
          ;; java-mode → java-ts-mode のリマップは treesit-enabled-modes で設定済み
          :hook (java-ts-mode-hook . lsp-deferred))
        (leaf dap-mode
          :doc "デバッグ機能 (Debug Adapter Protocol)"
          :url "https://github.com/emacs-lsp/dap-mode"
          :ensure t
          :after lsp-java
          :config
          (leaf dap-java :require t)
          ;; UIを有効化
          (dap-auto-configure-mode 1)))
      ) ; end of *lspモード

    (leaf *Groovy / Gradle ---------------------------------------------------------------
      :config
      (leaf groovy-mode
        :doc "Groovy / Gradle ファイルのシンタックスハイライト"
        :url "https://github.com/Groovy-Emacs-Modes/groovy-emacs-modes"
        :ensure t
        :mode ("\\.groovy\\'" "\\.gradle\\'")))

    (leaf *Python開発の諸々 --------------------------------------------------------------
      :config
      (leaf python-ts-mode
        :doc "python-mode → python-ts-mode のリマップは treesit-enabled-modes で設定済み"
        ;;:hook (python-ts-mode-hook . lsp-deferred)
        ))

    (leaf *Nixをやるぞ--------------------------------------------------------------------
      :config
      (leaf nix-ts-mode
        :ensure t
        :mode "\\.nix\\'"
        ;;        :hook (nix-ts-mode-hook . lsp-deferred)
        ))

    (leaf *nvimの設定をEmacsでやることもあるよね（Lua弄ることもあるよね）-----------------
      :doc "Emacs 30+ビルトインのlua-ts-modeを使う（文法の取得元はlua-ts-modeが登録してくれる）"
      :config
      (leaf lua-ts-mode
        :mode "\\.lua\\'"))

    (leaf *shell(bash) -------------------------------------------------------------------
      :doc "bash-ts-mode (Emacs 29+ ビルトイン) を .sh ファイルに適用"
      :config
      (leaf bash-ts-mode
        :mode "\\.sh\\'"))

    (leaf *cやc++を扱うぞ ----------------------------------------------------------------
      :doc "LSPサーバ: clangd (別途インストール要)"
      :doc "  Nix: nix profile install nixpkgs#clang-tools"
      :config
      (leaf c-ts-mode
        :mode ("\\.c\\'" "\\.sqc\\'")
        :hook (c-ts-mode-hook . lsp-deferred))
      (leaf c-or-c++-ts-mode
        :mode ("\\.h\\'"))
      (leaf c++-ts-mode
        :mode ("\\.cpp\\'")
        :hook (c++-ts-mode-hook . lsp-deferred))
      (leaf makefile-mode
        :mode ("\\.make\\'")))

    (leaf *CSVを扱うぞ--------------------------------------------------------------------
      :config
      (leaf csv-mode
        :ensure t
        :mode "\\.csv\\'"))

    ) ; end of 特定言語やメジャーモード設定===============================================
  ) ; end of *init*

(provide 'init)

;;; init.el ends here
