
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |respo-markdown.calcit/ |reel.calcit/ |respo-feather.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'RegexHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait RegexHost
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
          :schema $ quote Trait
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (reel on-control!)
            let
                store $ reel :store
                states store.:states
                router store.:router
                slides store.:slides
                page store.:page
              div
                {} $ :class-name $ str-spaced css/global css/preset css/fullscreen css/row
                comp-sidebar router
                match router
                  :slides $ comp-slides slides page
                  :headlines $ comp-headlines slides page
                  :edit-slide $ comp-edit-slide $ app.util/editor-state (>> states :edit)
                    {} $ :draft $ .unwrap-or (get slides page) |
                  :home $ comp-draft $ app.util/editor-state (>> states :draft)
                    {} $ :content $ join-string slides (str &newline |---- &newline)
                  _ $ comp-unknown-router router
                if dev?
                  Some $ comp-typed-reel (>> states :reel) reel ({}) on-control!
                  , None
                if dev?
                  Some $ comp-inspect |Store store $ {} (:bottom 0) (:left 100)
                  , None
          :examples $ []
          :schema $ quote $ Fn (reel.typed/State app.schema/Op app.schema/Store)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :features :io :js-ffi :state
        'comp-draft $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-draft (editor)
            let
                cursor $ :cursor editor
                state $ :data editor
                content $ .unwrap $ get state :content
              [] (effect-focus)
                div
                  {} $ :class-name $ str-spaced css/flex css/column css/font-code
                  space-y 8
                  div
                    {} (:class-name css/row-parted)
                      :style $ {} $ :padding "|4px 16px"
                    span $ {}
                    button
                      {} (:class-name css/button)
                        :on-click $ fn (e d!)
                          hint-fn $ Fn respo.schema/RespoEvent
                            Fn app.schema/Op $ -> Unit
                            -> Unit
                            :features :js-ffi
                          d! $ app-schema/Op :render-slides $ split-regex content pattern-divider
                          d! $ app-schema/Op :states cursor None
                          , &unit
                      <> "|Split text"
                  textarea $ {}
                    :class-name $ str-spaced css/flex css/textarea css/font-code
                    :style $ {} (:height |80%) (:margin "|8px 16px") (:padding "|16px 16px 160px 16px") (:font-size 20)
                      :border $ str "|1px solid " $ hsl 0 0 80
                    :value content
                    :placeholder |Slides
                    :on-input $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn app.schema/Op $ -> Unit
                        -> Unit
                        :features :js-ffi
                      d! $ app-schema/Op :states cursor $ Some
                        assoc state :content $ decode-map-as (:value e) 'String
                      , &unit
                    :on-keydown $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn app.schema/Op $ -> Unit
                        -> Unit
                        :features :js-ffi
                      let
                          event $ keyboard-event-host $ :event e
                          key $ event :key
                          meta? $ event :meta-key?
                          shift? $ event :shift-key?
                        if
                          or
                            and
                              or (= |e key) (= |E key)
                              , shift? meta?
                            and (= |Enter key) meta?
                          do
                            d! $ app-schema/Op :render-slides $ split-regex content pattern-divider
                            d! $ app-schema/Op :states cursor None
                      , &unit
          :examples $ []
          :schema $ quote $ Fn app.util/EditorState (-> respo.schema/Component) (:features :js-ffi)
        'comp-sidebar $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-sidebar (router)
            div
              {} $ :class-name $ str-spaced css/column style-sidebar
              render-entry :slides :airplay router
              render-entry :headlines :info router
              render-entry :home :code router
              render-entry :edit-slide :edit-2 router
          :examples $ []
          :schema $ quote $ Fn Tag (-> respo.schema/Component)
        'comp-unknown-router $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-unknown-router (router)
            div
              {} $ :class-name css/expand
              <> $ str |Unknown: router
          :examples $ []
          :schema $ quote $ Fn Tag (-> respo.schema/Component)
        'effect-focus $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defeffect effect-focus () (action el at-place?)
            when (= :mount action)
              let
                  maybe-target $ js-nullish->option $ .query-selector el |textarea
                when (.some? maybe-target)
                  .focus! $ .unwrap maybe-target
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Effect) (:features :js-ffi)
        'make-regex $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn make-regex (pattern)
            js-cast (calcit.js/new js/RegExp pattern) 'app.comp.container/RegexHost
          :examples $ []
          :schema $ quote $ Fn String (-> RegexHost) (:features :js-ffi)
        'pattern-divider $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def pattern-divider (make-regex |\n-{3,}\n)
          :examples $ []
          :schema $ quote RegexHost
        'render-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-entry (router-name icon current-page)
            span
              {}
                :style $ merge $ {} (:cursor :pointer) (:margin "|16px 0")
                :on-click $ fn (e d!)
                  hint-fn $ Fn respo.schema/RespoEvent
                    Fn app.schema/Op $ -> Unit
                    -> Unit
                    :features :js-ffi
                  d! $ app-schema/Op :router router-name
                  , &unit
              comp-i icon 18 $ if (= current-page router-name) |black |#ccc
          :examples $ []
          :schema $ quote $ Fn Tag Tag Tag (-> respo.schema/Element)
        'split-regex $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn split-regex (text pattern)
            decode-map-as
              calcit.js/to-calcit-data (.!split text pattern) true
              List String
          :examples $ []
          :schema $ quote $ Fn String RegexHost
            -> $ List String
            :features :js-ffi
        'style-sidebar $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-sidebar
            {} $ |& $ {} (:min-width 48)
              :background-color $ hsl 0 0 94
              :align-items :center
              :padding 16
              :flex-shrink 0
              :font-size 24
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require
            respo-ui.core :refer $ hsl
            respo-ui.css :as css
            respo-ui.core :as ui
            respo.css :refer $ defstyle
            respo.core :refer $ defcomp >> <> div button textarea span defeffect
            respo.comp.space :refer $ space-y
            reel.comp.reel :refer $ comp-typed-reel
            respo-md.comp.md :refer $ comp-md
            app.config :refer $ dev?
            respo.comp.inspect :refer $ comp-inspect
            feather.core :refer $ comp-i
            app.comp.slides :refer $ comp-slides
            app.comp.headlines :refer $ comp-headlines
            app.comp.edit-slide :refer $ comp-edit-slide
            app.schema :as app-schema
            js-ffi.browser :refer $ keyboard-event-host
    'app.comp.edit-slide $ %{} 'FileEntry
      :defs $ {}
        'comp-edit-slide $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-edit-slide (editor)
            let
                cursor $ :cursor editor
                state $ :data editor
                draft $ .unwrap $ get state :draft
              [] (effect-focus)
                div
                  {} $ :class-name $ str-spaced css/expand css/column
                  space-y 8
                  div
                    {} (:class-name css/row-parted)
                      :style $ {} $ :padding "|4px 16px"
                    span $ {}
                    button $ {} (:class-name css/button) (:inner-text |Submit)
                      :on-click $ fn (e d!)
                        hint-fn $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op $ -> Unit
                          -> Unit
                          :features :js-ffi
                        d! $ app-schema/Op :edit-slide draft
                        d! $ app-schema/Op :states cursor None
                        d! $ app-schema/Op :router :slides
                        , &unit
                  textarea $ {}
                    :class-name $ str-spaced css/expand css/textarea css/font-code
                    :style $ {} (:font-size 24) (:margin "|8px 16px") (:padding "|16px 16px 160px 16px") (:line-height 1.6)
                      :border $ str "|1px solid " $ hsl 0 0 80
                    :value draft
                    :on-input $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn app.schema/Op $ -> Unit
                        -> Unit
                        :features :js-ffi
                      d! $ app-schema/Op :states cursor $ Some
                        assoc state :draft $ decode-map-as (:value e) 'String
                      , &unit
                    :placeholder "|(empty page are going to be removed...)"
                    :on-keydown $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn app.schema/Op $ -> Unit
                        -> Unit
                        :features :js-ffi
                      let
                          event $ keyboard-event-host $ :event e
                          meta? $ event :meta-key?
                          key $ event :key
                        when
                          and meta? $ or (= |e key) (= |E key)
                          d! $ app-schema/Op :edit-slide draft
                          d! $ app-schema/Op :states cursor None
                          d! $ app-schema/Op :router :slides
                      , &unit
          :examples $ []
          :schema $ quote $ Fn app.util/EditorState (-> respo.schema/Component) (:features :js-ffi)
        'effect-focus $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defeffect effect-focus () (action el at-place?)
            match action
              :mount $ let
                  maybe-target $ js-nullish->option $ .query-selector el |textarea
                when (.some? maybe-target)
                  .focus! $ .unwrap maybe-target
              _ &unit
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Effect) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.edit-slide
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo-ui.css :as css
            respo.core :refer $ defcomp >> <> div button textarea span defeffect
            respo.comp.space :refer $ space-y
            respo-md.comp.md :refer $ comp-md
            app.config :refer $ dev?
            respo.comp.inspect :refer $ comp-inspect
            feather.core :refer $ comp-i
            app.comp.slides :refer $ comp-slides
            app.comp.headlines :refer $ comp-headlines
            js-ffi.browser :refer $ keyboard-event-host
            app.schema :as app-schema
    'app.comp.headlines $ %{} 'FileEntry
      :defs $ {}
        'comp-headlines $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-headlines (slides page)
            div
              {}
                :class-name $ str-spaced |headlines-page css/flex
                :style $ {} (:overflow :auto) (:padding-bottom 200)
              list->
                {} $ :style $ {} (:padding 16) (:font-size 20)
                -> slides $ map-indexed $ fn (idx slide)
                  []
                    let
                        hash-md5 $ js-cast md5 $ Fn String (-> String) (:features :js-ffi)
                      hash-md5 slide
                    let
                        headline $ grab-headline slide
                        indent $ get-indent $ .unwrap-or headline |
                        selected? $ = page idx
                      div
                        {} (:class-name css/row-middle)
                          :style $ {} (:cursor :pointer)
                            :opacity $ - 1 $ * 0.2 (pow indent 1.4)
                            :border-bottom $ if selected?
                              str "|1px solid " $ hsl 200 80 60
                              , |
                            :margin-bottom $ if selected? |-1px |
                          :on-click $ fn (e d!)
                            hint-fn $ Fn respo.schema/RespoEvent
                              Fn app.schema/Op $ -> Unit
                              -> Unit
                              :features :js-ffi
                            d! $ app-schema/Op :page idx
                            , &unit
                        div $ {} $ :style
                          {} $ :width $ * 20
                            dec $ pow 2 indent
                        span $ {}
                          :class-name $ str-spaced css/font-code style-head-text
                          :inner-text $ inc idx
                          :style $ if selected?
                            {} $ :color :blue
                            {}
                        space-x 16
                        if (.some? headline)
                          comp-md-block (.unwrap headline) ({})
                          comp-undefined-headline
          :examples $ []
          :schema $ quote $ Fn (List String) Number (-> respo.schema/Component) (:features :js-ffi :state)
        'comp-undefined-headline $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-undefined-headline ()
            span $ {} (:inner-text |undefined)
              :style $ {} $ :color :red
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component)
        'count-leading-hashes $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn count-leading-hashes (text acc)
            if (starts-with? text |#)
              count-leading-hashes (strip-prefix text |#) (inc acc)
              , acc
          :examples $ []
          :schema $ quote $ Fn String Number (-> Number)
        'get-indent $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-indent (text)
            let
                depth $ count-leading-hashes text 0
              if (> depth 0) (dec depth) 0
          :examples $ []
          :schema $ quote $ Fn String (-> Number)
        'style-head-text $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-head-text
            {} $ |& $ {}
              :color $ hsl 0 0 90
              :display :inline-block
              :min-width 40
              :text-align :right
          :examples $ []
          :schema $ quote String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.headlines
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo-ui.css :as css
            respo.css :refer $ defstyle
            respo.core :refer $ defcomp >> list-> <> div button textarea span
            respo.comp.space :refer $ space-x
            respo-md.comp.md :refer $ comp-md-block comp-md
            app.config :refer $ dev?
            respo.comp.inspect :refer $ comp-inspect
            |highlight.js/lib/index :as hljs
            |escape-html :as escape-html
            app.util :refer $ grab-headline
            |md5 :default md5
            app.schema :as app-schema
    'app.comp.slides $ %{} 'FileEntry
      :defs $ {}
        'DateHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait DateHost
            .get-hours $ Fn app.comp.slides/DateHost $ -> Number
            .get-minutes $ Fn app.comp.slides/DateHost $ -> Number
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:get-hours |getHours) (:get-minutes |getMinutes)
          :schema $ quote Trait
        'HighlightResultHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait HighlightResultHost (:value 'String)
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
          :schema $ quote Trait
        'HljsHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait HljsHost
            .highlight $ Fn app.comp.slides/HljsHost String JsObject $ -> app.comp.slides/HighlightResultHost
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
          :schema $ quote Trait
        'comp-control $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-control (content)
            [] (reading-effect content)
              div
                {} $ :style $ merge ui/row-middle
                  {} (:position :absolute) (:left 16) (:bottom 16) (:padding "|8px 16px") (:border-radius |8px)
                    :border $ str "|1px solid " $ hsl 0 0 90
                    :background-color $ hsl 0 0 100
                comp-icon :volume-2
                  {} (:font-size 18) (:line-height 1) (:cursor :pointer)
                    :color $ hsl 200 90 80
                  fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/Op (-> Unit) (:features :io :state)
                      -> Unit
                      :features :io :js-ffi :state
                    match (get-env |azure-key)
                      (:some key)
                        do
                          let
                              speak! $ js-cast synthesizeAzureSpeech $ Fn String String
                                Fn (-> Unit) (:features :io)
                                -> Unit
                                :features :io :js-ffi
                            speak! (turn-readable content) key $ fn ()
                              hint-fn $ Fn (-> Unit) (:features :io)
                              println |done
                              , &unit
                          , &unit
                      (:none)
                        do (eprintln "|Azure speech key is not configured.") &unit
                    , &unit
                space-x 24
                comp-icon :maximize
                  {} (:font-size 18) (:line-height 1) (:cursor :pointer)
                    :color $ hsl 200 90 80
                  fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/Op (-> Unit) (:features :io :state)
                      -> Unit
                      :features :io :js-ffi :state
                    match (browser/document-body)
                      (:some body) (browser/element-request-fullscreen! body)
                      (:none) &unit
                    , &unit
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Component) (:features :io :js-ffi)
        'comp-empty-slide $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-empty-slide (page)
            div
              {} $ :style $ {} (:color :red) (:padding |20px) (:font-size 20)
              <> $ str "|undefined page: " page
          :examples $ []
          :schema $ quote $ Fn Number (-> respo.schema/Component)
        'comp-pager $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-pager (page slides right bottom)
            div
              {} (:class-name style-pager)
                :style $ {} (:right right) (:bottom bottom)
              span $ {}
                :inner-text $ let
                    now $ js-cast (calcit.js/new js/Date) 'app.comp.slides/DateHost
                  str
                    format-clock-part $ .get-hours now
                    , |: $ format-clock-part $ .get-minutes now
                :style $ {} (:font-size 20) (:cursor :pointer)
                  :color $ hsl 200 70 80
                :on-click $ fn (e d!)
                  hint-fn $ Fn respo.schema/RespoEvent
                    Fn app.schema/Op $ -> Unit
                    -> Unit
                    :features :js-ffi
                  d! $ app-schema/Op :add-slide page
                  , &unit
                :title "|New page"
              space-x 20
              span
                {}
                  :style $ {} $ :cursor :pointer
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/Op $ -> Unit
                      -> Unit
                      :features :js-ffi
                    d! $ app-schema/Op :page 0
                    , &unit
                <> $ str page
              <> |/
              span $ {}
                :style $ {} $ :cursor :pointer
                :on-click $ fn (e d!)
                  hint-fn $ Fn respo.schema/RespoEvent
                    Fn app.schema/Op $ -> Unit
                    -> Unit
                    :features :js-ffi
                  d! $ app-schema/Op :page $ dec (.len slides)
                  , &unit
              <> $ str $ dec (.len slides)
          :examples $ []
          :schema $ quote $ Fn Number (List String) Number Number (-> respo.schema/Component) (:features :js-ffi)
        'comp-prompter $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-prompter (page slides right bottom)
            let
                next-page $ inc page
                maybe-slide $ get slides next-page
                maybe-first-line $ if (.some? maybe-slide)
                  grab-headline $ .unwrap maybe-slide
                  , None
              div
                {} $ :style $ {} (:position :absolute) (:right right) (:bottom bottom)
                if (.some? maybe-first-line)
                  span
                    {} $ :style $ {}
                      :color $ hsl 0 0 70
                      :font-size 24
                    comp-md (.unwrap maybe-first-line) ({})
                  <> "|No preview" $ {}
                    :color $ hsl 0 0 90
                    :font-style :italic
          :examples $ []
          :schema $ quote $ Fn Number (List String) Number Number (-> respo.schema/Component) (:features :state)
        'comp-slides $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-slides (slides page)
            let
                content $ .unwrap-or (get slides page) |
              div
                {} (:class-name css/flex)
                  :style $ {}
                    :background-color $ hsl 0 0 100
                    :position :relative
                if (blank? content) (comp-empty-slide page)
                  comp-md-block content $ {}
                    :class-name $ str-spaced |slide-area style-md-area
                    :highlight $ fn (code lang)
                      hint-fn $ Fn String String (-> String) (:features :io :js-ffi)
                      let
                          code-lang-option $ get supported-langs lang
                        if-let (code-lang code-lang-option)
                          .-value $ .highlight (js-cast hljs 'app.comp.slides/HljsHost) code $ js-object (:language code-lang)
                          do (js/console.log |not-highlighting: lang code-lang-option) (escape-code code)
                comp-pager page slides 16 8
                comp-prompter page slides 16 48
                if readable?
                  Some $ comp-control content
                  , None
          :examples $ []
          :schema $ quote $ Fn (List String) Number (-> respo.schema/Component) (:features :io :js-ffi :state)
        'escape-code $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn escape-code (text)
            let
                escape! $ js-cast escape-html $ Fn String (-> String) (:features :js-ffi)
              escape! text
          :examples $ []
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'format-clock-part $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn format-clock-part (n)
            let
                text $ str n
              if (< n 10) (str |0 text) text
          :examples $ []
          :schema $ quote $ Fn Number (-> String)
        'reading-effect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defeffect reading-effect (content) (action el at?)
            when (= action :update)
              match (get-env |azure-key)
                (:some key)
                  do
                    let
                        speak! $ js-cast synthesizeAzureSpeech $ Fn String String
                          Fn (-> Unit) (:features :io)
                          -> Unit
                          :features :io :js-ffi
                      speak! (turn-readable content) key $ fn ()
                        hint-fn $ Fn (-> Unit) (:features :io)
                        println |done
                        , &unit
                    , &unit
                (:none)
                  do (eprintln "|Azure speech key is not configured.") &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Effect) (:features :io :js-ffi)
        'style-md-area $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-md-area
            {}
              |& $ {} (:overflow :auto) (:position :absolute) (:top 0) (:left 0) (:width |100%) (:height |100%) (:padding 40) (:font-size 40)
                :color $ hsl 0 0 30
                :padding-bottom 160
              "|& code" $ {} $ :font-size |inherit
          :examples $ []
          :schema $ quote String
        'style-pager $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstyle style-pager
            {} $ |& $ {} (:position :absolute) (:font-family ui/font-code) (:font-size 24)
              :color $ hsl 0 0 1 $ Some 0.6
          :examples $ []
          :schema $ quote String
        'supported-langs $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def supported-langs
            {} (|clojure |clojure) (|bash |bash) (|clj |clojure) (|javascript |javascript) (|js |javascript) (|ts |typescript) (|json |json)
          :examples $ []
          :schema $ quote $ Map String String
        'turn-readable $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn turn-readable (content)
            -> (scan-blocks content)
              mapcat $ fn (piece)
                match piece
                  (:text lines)
                    let
                        joined $ join-string lines |
                      if
                        or (starts-with? joined |![]) (starts-with? joined "|> ")
                        []
                        [] lines
                  _ $ []
              map $ fn (lines)
                -> lines
                  map $ fn (line)
                    let
                        s1 $ decode-map-as
                          .!replace line (calcit.js/new js/RegExp |^#+ |g) |
                          , 'String
                        s2 $ decode-map-as
                          .!replace s1 (calcit.js/new js/RegExp |^\*) &newline
                          , 'String
                      decode-map-as
                        .!replace s2 (calcit.js/new js/RegExp |https?://\S+ |g) "|见链接."
                        , 'String
                  join-string "| , "
              join-string &newline
          :examples $ []
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.slides
          :require
            respo-ui.core :refer $ hsl
            respo.css :refer $ defstyle
            respo-ui.core :as ui
            respo-ui.css :as css
            respo.core :refer $ defcomp defeffect >> <> div button textarea span
            respo.comp.space :refer $ space-x
            respo-md.comp.md :refer $ comp-md-block comp-md
            app.config :refer $ dev? readable?
            respo.comp.inspect :refer $ comp-inspect
            |highlight.js :default hljs
            |escape-html :default escape-html
            app.util :refer $ grab-headline
            feather.core :refer $ comp-icon
            |../entry/play-audio.mjs :refer $ synthesizeAzureSpeech
            respo-md.util.core :refer $ scan-blocks
            app.schema :as app-schema
            js-ffi.browser :as browser
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :examples $ []
          :schema $ quote Bool
        'initial-content $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def initial-content (get-env |content)
          :examples $ []
          :schema $ quote $ Option String
        'readable? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def readable?
            = |on $ .unwrap-or (get-env |readable) |
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            {} (:title "|Sedum Slide") (:icon |http://cdn.tiye.me/logo/sedum-icon.png) (:storage-key |sedum-slide)
          :examples $ []
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel (typed/new-reel schema/store)
          :examples $ []
          :schema $ quote $ Ref (typed/State schema/Op schema/Store)
        '*storage-failed? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *storage-failed? false
          :examples $ []
          :schema $ quote $ Ref Bool
        'HighlightHost $ %{} 'CodeEntry (:doc |)
          :code $ quote $ deftrait HighlightHost
            .register-language! $ Fn app.main/HighlightHost String JsObject $ -> Unit
          :examples $ []
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :register-language! |registerLanguage
          :schema $ quote Trait
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (message)
            when config/dev? $ println |Dispatch: message
            reset! *reel $ next-reel message
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/ResolvedOp (-> Unit) (:features :io :js-ffi :state)
        'handle-direction! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn handle-direction! (event)
            let
                keyboard $ keyboard-event-host event
                store $ @*reel :store
                router store.:router
                key $ keyboard :key
                meta? $ keyboard :meta-key?
                shift? $ keyboard :shift-key?
              when (= :slides router)
                match key
                  |ArrowRight $ do
                    dispatch! $ schema/Op :slide-down
                    scroll-top!
                  |ArrowLeft $ do
                    dispatch! $ schema/Op :slide-up
                    scroll-top!
                  _ &unit
              when
                and
                  or (= |e key) (= |E key)
                  , meta?
                match router
                  :edit-slide $ println |do...
                  :slides $ if shift?
                    dispatch! $ schema/Op :router :home
                    dispatch! $ schema/Op :router :edit-slide
                  :headlines $ dispatch! $ schema/Op :router :slides
                  _ $ println |TODO
              when
                and (= |i key) meta?
                dispatch! $ schema/Op :router :headlines
              , &unit
          :examples $ []
          :schema $ quote $ Fn js-ffi.browser/EventHost (-> Unit) (:features :io :js-ffi :state)
        'load-content! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn load-content! (url)
            match
              calcit.js/js-await $ fetch-response url
              (:ok response)
                if (response :ok?)
                  match
                    calcit.js/js-await $ response-text response
                    (:ok file)
                      do
                        dispatch! $ schema/Op :render-slides $ split-regex file pattern-divider
                        dispatch! $ schema/Op :router :slides
                        , &unit
                    (:err error)
                      do (eprintln |failed-to-read-slide-response: error) &unit
                  do
                    eprintln |slide-response-status: $ response :status
                    , &unit
              (:err error)
                do (eprintln |failed-to-fetch-slides: error) &unit
          :examples $ []
          :schema $ quote $ Fn String (-> Unit) (:features :io :js-ffi :state) (:async)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev?
              do (calcit.js/load-console-formatter!) |dev
              , |release
            register-language! |clojure clojure-lang
            register-language! |bash bash-lang
            register-language! |javascript javascript-lang
            register-language! |ts typescript-lang
            register-language! |json json-lang
            render-app!
            add-watch! *reel :changes $ fn (r p) (render-app!)
            listen-devtools! |a on-control!
            add-event-listener! |beforeunload $ fn (_event)
              (fn () (persist-storage!))
            repeat! 60 $ fn () $ persist-storage!
            match
              storage-get $ .unwrap $ get config/site :storage-key
              (:none) &unit
              (:some raw) (restore-storage! raw)
            add-event-listener! |keydown $ fn (e) (handle-direction! e)
            when (.some? config/initial-content)
              calcit.js/js-await $ load-content! $ .unwrap config/initial-content
            println "|App started."
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state) (:async)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def mount-target
            narrow-element $ .unwrap $ query-selector |.app
          :examples $ []
          :schema $ quote respo.dom/DomElement
        'next-reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn next-reel (message)
            match message
              (reel.typed/Control control) (typed/apply-control updater @*reel control)
              (app.schema/Op op)
                typed/record-op updater @*reel op (generate-id!) (shared/now-ms)
          :examples $ []
          :schema $ quote $ Fn schema/ResolvedOp
            -> $ typed/State schema/Op schema/Store
            :features :io :js-ffi :state
        'on-control! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-control! (control) (dispatch! control)
          :examples $ []
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :js-ffi :state)
        'persist-storage! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn persist-storage! ()
            when-not @*storage-failed? $ storage-set!
              .unwrap $ get config/site :storage-key
              format-cirru-edn $ @*reel :store
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'register-language! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn register-language! (name language)
            .register-language! (js-cast hljs 'app.main/HighlightHost) name language
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn String JsObject (-> Unit) (:features :js-ffi)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (remove-watch! *reel :changes) (clear-cache!)
                add-watch! *reel :changes $ fn (reel prev) (render-app!)
                reset! *reel $ typed/refresh updater @*reel schema/store
                let
                    hud-ok! $ js-cast hud! $ Fn String String (-> Unit) (:features :io :js-ffi)
                  hud-ok! |ok~ |Ok
              let
                  hud-err! $ js-cast hud! $ Fn String (JsNullish JsObject) (-> Unit) (:features :io :js-ffi)
                hud-err! |error build-errors
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render-with! mount-target
              fn () $ comp-container @*reel on-control!
              , dispatch!
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'repeat! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn repeat! (duration cb)
            set-timeout!
              fn () (cb) (repeat! duration cb)
              * 1000 duration
            , &unit
          :examples $ []
          :schema $ quote $ Fn Number
            Fn $ -> Unit
            -> Unit
        'restore-storage! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn restore-storage! (raw)
            match (try-parse-cirru-edn-as raw schema/Store)
              (:ok store)
                do
                  reset! *reel $ typed/record-op updater @*reel (schema/Op :hydrate-storage store) (generate-id!) (shared/now-ms)
                  reset! *storage-failed? false
                  , &unit
              (:err _message)
                do (reset! *storage-failed? true)
                  let
                      hud-err! $ js-cast hud! $ Fn String String (-> Unit) (:features :io :js-ffi)
                    hud-err! |error "|存档加载失败，已暂停自动保存以保留原数据。"
                  , &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn String (-> Unit) (:features :io :js-ffi :state)
        'scroll-top! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn scroll-top! ()
            let
                maybe-target $ query-selector |.slide-area
              when (.some? maybe-target)
                calcit.js/set!
                  .-scroll-top $ .unwrap maybe-target
                  , 0
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi)
        'ssr? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def ssr?
            .some? $ query-selector |meta.respo-ssr
          :examples $ []
          :schema $ quote Bool
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.main
          :require
            respo.core :refer $ render-with! clear-cache! realize-ssr! *changes-logger
            app.updater :refer $ updater
            reel.util :refer $ listen-devtools!
            app.config :as config
            |highlight.js :default hljs
            |highlight.js/lib/languages/clojure :default clojure-lang
            |highlight.js/lib/languages/bash :default bash-lang
            |highlight.js/lib/languages/javascript :default javascript-lang
            |highlight.js/lib/languages/typescript :default typescript-lang
            |highlight.js/lib/languages/json :default json-lang
            |./calcit.build-errors :default build-errors
            |bottom-tip :default hud!
            js-ffi.browser :refer $ add-event-listener! storage-get storage-set! query-selector set-timeout! keyboard-event-host
            js-ffi.shared :refer $ fetch-response response-text
            app.comp.container :refer $ comp-container pattern-divider split-regex
            reel.typed :as typed
            js-ffi.shared :as shared
            app.schema :as schema
            respo.ffi.browser :refer $ narrow-element
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'Op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey)
              Option $ Map Tag String
            :router Tag
            :render-slides $ List String
            :slide-up
            :page Number
            :slide-down
            :hydrate-storage app.schema/Store
            :edit-slide String
            :add-slide Number
          :examples $ []
          :schema $ quote EnumDef
        'ResolvedOp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion ResolvedOp app.schema/Op reel.typed/Control
          :examples $ []
          :schema $ quote UnionDef
        'StateValue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion StateValue Bool Number String Tag (Option StateValue) (List respo.schema/CoordKey) (Map respo.schema/CoordKey StateValue)
          :examples $ []
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Store
            :states $ Map respo.schema/CoordKey app.schema/StateValue
            :router Tag
            :slides $ List String
            :page Number
          :examples $ []
          :schema $ quote StructDef
        'decode-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-store (value)
            decode-map-as
              match (try-struct->map value)
                (:some m) m
                (:none) value
              , 'app.schema/Store
          :examples $ []
          :schema $ quote $ Fn Input (-> Store) (:generics Input) (:open :decode)
        'store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def store
            Store :states ({}) :router :home :slides ([]) :page 0
          :examples $ []
          :schema $ quote Store
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {}
        'update-state-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn update-state-map (states cursor new-data)
            match (.first cursor)
              (:none) (.assoc states :data new-data)
              (:some key)
                let
                    child $ match (.get states key)
                      (:some existing)
                        match existing
                          (Map m) m
                          _ $ {}
                      (:none) ({})
                  .assoc states key $ update-state-map child (.rest cursor) new-data
          :examples $ []
          :schema $ quote $ Fn (Map respo.schema/CoordKey app.schema/StateValue) (List respo.schema/CoordKey) app.schema/StateValue
            -> $ Map respo.schema/CoordKey app.schema/StateValue
        'updater $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (store op op-id op-time)
            let
                page store.:page
                slides store.:slides
              match op
                (:states cursor state-data)
                  match state-data
                    (:some data)
                      assoc store :states $ update-state-map (store :states) cursor data
                    (:none)
                      assoc store :states $ update-state-map (store :states) cursor None
                (:router router) (assoc store :router router)
                (:render-slides data)
                  let
                      next-slides data
                    -> store (assoc :slides next-slides) (assoc :router :slides)
                (:slide-up)
                  assoc store :page $ if (> page 0) (dec page) page
                (:page next-page) (assoc store :page next-page)
                (:slide-down)
                  assoc store :page $ if
                    < (inc page) (.len slides)
                    inc page
                    , page
                (:hydrate-storage data) data
                (:edit-slide data)
                  let
                      text data
                    if
                      and (blank? text)
                        < (inc page) (.len slides)
                      assoc store :slides $ dissoc slides page
                      assoc store :slides $ assoc slides page text
                (:add-slide data)
                  let
                      after-page data
                    -> store
                      assoc :slides $ concat
                        slice slides 0 $ :: :some $ inc after-page
                        [] "|(New page)"
                        slice slides (inc after-page) (:: :none)
                      assoc :page $ inc after-page
                      assoc :router :edit-slide
                _ store
          :examples $ []
          :schema $ quote $ Fn app.schema/Store app.schema/Op String Number (-> app.schema/Store)
          :tests $ [] $ %{} 'TestEntry (:name |state-paths-and-nil)
            :code $ quote $ let
                states $ {} (:keep |present) (:panel None)
                base $ assoc app-schema/store :states states
                data $ {} $ :text |draft
                root $ updater base
                  app-schema/Op :states ([]) (Some data)
                  , |test 0
                panel $ updater base
                  app-schema/Op :states ([] :panel) (Some data)
                  , |test 0
                nested $ updater base
                  app-schema/Op :states ([] :panel 7) (Some data)
                  , |test 0
                clear-root $ updater base
                  app-schema/Op :states ([]) None
                  , |test 0
                clear-panel $ updater base
                  app-schema/Op :states ([] :panel) None
                  , |test 0
                clear-nested $ updater base
                  app-schema/Op :states ([] :panel 7) None
                  , |test 0
              assert= (:states root)
                {} (:keep |present) (:panel None) (:data data)
              assert= (:states panel)
                {} (:keep |present)
                  :panel $ {} $ :data data
              assert= (:states nested)
                {} (:keep |present)
                  :panel $ {} $ 7
                    {} $ :data data
              assert= (:states clear-root)
                {} (:keep |present) (:panel None) (:data None)
              assert= (:states clear-panel)
                {} (:keep |present)
                  :panel $ {} $ :data None
              assert= (:states clear-nested)
                {} (:keep |present)
                  :panel $ {} $ 7
                    {} $ :data None
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require (respo.cursor :as cursor)
            app.config :refer $ dev?
            app.schema :as app-schema
    'app.util $ %{} 'FileEntry
      :defs $ {}
        'EditorState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct EditorState
            :cursor $ List respo.schema/CoordKey
            :data $ Map Tag String
          :examples $ []
          :schema $ quote StructDef
        'editor-state $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn editor-state (branch fallback)
            let
                states $ decode-map-as branch $ Map respo.schema/CoordKey Dynamic
                cursor $ decode-map-as
                  .unwrap $ &map:get states :cursor
                  List respo.schema/CoordKey
                data $ match (&map:get states :data)
                  (:none) fallback
                  (:some raw)
                    if (nil? raw) fallback $ decode-map-as raw $ Map Tag String
              EditorState :cursor cursor :data data
          :examples $ []
          :schema $ quote $ Fn Branch (Map Tag String) (-> EditorState) (:generics Branch) (:open :decode)
        'grab-headline $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn grab-headline (slide)
            -> (split slide &newline)
              filter $ fn (line)
                not $ blank? line
              first
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Option String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.util
