// Theme classes live on the views themselves, including measurement clones.
// Shared rules only handle geometry, icon sizing and composite controls.
const webStyles = r'''
.nui-view, .nui-view * {box-sizing:border-box}
.nui-view {margin:0;min-width:0;min-height:0}
.nui-view[hidden] {display:none!important}
.nui-view svg {display:block;width:18px;height:18px;flex:none}
.nui-symbol svg {width:100%;height:100%}
.nui-label,.nui-selectable {display:flex;align-items:center;white-space:pre;overflow:hidden;line-height:1.45}
.nui-selectable {user-select:text;display:block;text-overflow:ellipsis}
.nui-disclosure[aria-expanded=true] svg {transform:rotate(90deg)}
.nui-navigation,.nui-radio label {display:flex;align-items:center;gap:6px}
.nui-radio,.nui-sidebar {display:flex;flex-direction:column;gap:4px;overflow:auto}
.nui-segments,.nui-tabs,.nui-pages,.nui-stepper,.nui-rating {display:flex}
.nui-view:is(.nui-segments,.nui-tabs,.nui-pages,.nui-stepper,.nui-rating) button {flex:1;min-width:0;overflow:hidden}
.nui-calendar > div:first-child {display:flex;align-items:center;justify-content:space-between;margin-bottom:12px}
.nui-calendar > div:last-child {display:grid;grid-template-columns:repeat(7,minmax(0,1fr));text-align:center;row-gap:2px}
.nui-calendar button {height:33px}
.nui-calendar button:disabled {visibility:hidden}
.nui-activity progress {width:100%;height:100%}

/* Standard browser widgets, with selection and layout cues for composites. */
button.nui-browser,.nui-browser:where(:not(.nui-container)) button {display:inline-flex;align-items:center;justify-content:center;gap:4px;white-space:nowrap}
.nui-browser:is(.nui-segments,.nui-tabs,.nui-pages,.nui-rating) button {padding-inline:3px}
.nui-browser:where(:not(.nui-container)) button:is([aria-pressed=true],[aria-current=true]),button.nui-browser[aria-pressed=true] {
  outline:2px solid Highlight;outline-offset:-3px;font-weight:bold}
.nui-browser:where(:not(.nui-container)) button:focus-visible,button.nui-browser:focus-visible {outline-offset:1px}
.nui-browser.nui-rating button[aria-pressed=false] svg {opacity:.3}

/* Optional styled appearance. */
.nui-styled {--accent:var(--nui-accent,#2768ed);color:inherit;font:inherit;accent-color:var(--accent)}
.nui-styled.nui-activity progress {display:none}
.nui-symbol:where(.nui-styled) {display:block; color:var(--accent)}
.nui-styled:is(button,input,select,textarea),.nui-styled:where(:not(.nui-container)) button {font:inherit; margin:0; color:inherit}
.nui-styled:where(:not(.nui-container)) button,.nui-styled:is(button,select),.nui-styled input[type=radio],.nui-styled:is(input[type=checkbox],input[type=color],input[type=range]) {cursor:pointer}
.nui-styled:is(button,input,select,textarea):focus-visible,.nui-styled:where(:not(.nui-container)) button:focus-visible {outline:3px solid #76a3ff;outline-offset:2px;z-index:1}
.nui-styled:where(:not(.nui-container)) button,button.nui-styled {display:inline-flex; align-items:center; justify-content:center;
  gap:7px; background:white; border:1px solid #d5dce7; border-radius:8px; padding:7px 13px;
  line-height:1.35; font-weight:500; white-space:nowrap; box-shadow:0 1px 2px #122d5210}
.nui-styled:where(:not(.nui-container)) button:hover,button.nui-styled:hover {background:#f0f5ff}
.nui-styled:where(:not(.nui-container)) button:active,button.nui-styled:active {filter:brightness(.93)}
.nui-styled:where(:not(.nui-container)) button:disabled {cursor:default; opacity:.5}
button.nui-filled:where(.nui-styled),button.nui-toggleButton:where(.nui-styled)[aria-pressed=true] {background:var(--accent);border-color:transparent;color:white}
button.nui-plain:where(.nui-styled) {color:var(--accent);border-color:transparent;box-shadow:none;background:none}
.nui-glass:where(.nui-styled) {background:#ffffffbe;backdrop-filter:blur(16px);box-shadow:inset 0 0 0 1px #dce5f2,0 2px 6px #16336909}
.nui-styled:is(input:not([type=checkbox],[type=range]),select,textarea) {background-color:white;
  border:1px solid #d6deea; border-radius:8px; padding:5px 9px; box-shadow:0 1px 2px #122d5208; line-height:1.35}
.nui-styled:is(input,textarea)::placeholder {color:#7a859a}
.nui-styled.nui-area {resize:none}
.nui-styled.nui-list {padding:5px}
.nui-list:where(.nui-styled) option {padding:8px 10px; border-radius:5px}
.nui-styled.nui-color {padding:2px}
.nui-color:where(.nui-styled)::-webkit-color-swatch-wrapper {padding:1px}
.nui-color:where(.nui-styled)::-webkit-color-swatch {border:0;border-radius:5px}
.nui-toggle:where(.nui-styled) {appearance:none; background:#b7c0d0; border-radius:20px; transition:background .16s; padding:3px; border:0}
.nui-toggle:where(.nui-styled):checked {background:var(--accent)}
.nui-toggle:where(.nui-styled):before {content:"";display:block;width:18px;height:18px;border-radius:100%;
  background:white;box-shadow:0 1px 4px #0f244652;transition:transform .16s}
.nui-toggle:where(.nui-styled):checked:before {transform:translateX(18px)}
.nui-radio:where(.nui-styled) {display:flex; flex-direction:column; gap:8px}
.nui-radio:where(.nui-styled) label {display:flex;align-items:center;gap:7px;cursor:pointer}
.nui-radio:where(.nui-styled) input {margin:0;width:16px;height:16px}
.nui-segments:where(.nui-styled),.nui-tabs:where(.nui-styled),.nui-pages:where(.nui-styled) {display:flex;align-items:stretch; background:#edf0f6; padding:3px;border-radius:9px;gap:2px}
.nui-styled:is(.nui-segments,.nui-tabs,.nui-pages) button {flex:1; padding:6px 12px;min-width:0;
  overflow:hidden; font-size:13px;font-weight:500; line-height:17px;color:#59667d;border:0;
  box-shadow:none;background:transparent;border-radius:6px}
.nui-styled:is(.nui-segments,.nui-tabs,.nui-pages) button:hover {color:var(--accent)}
.nui-styled:is(.nui-segments,.nui-tabs,.nui-pages) button[aria-pressed=true] {
  background:white;color:var(--accent);box-shadow:0 1px 3px #162c541f,0 0 0 1px #102f5505;font-weight:600}
.nui-styled.nui-pages {background:none; gap:4px;padding:0}
.nui-styled.nui-pages button {padding:6px 0; background:#f3f5f9}
.nui-styled.nui-pages button[aria-pressed=true] {color:white;background:var(--accent)}
.nui-navigation:where(.nui-styled) {display:flex;align-items:center;gap:16px;font-size:16px}
.nui-sidebar:where(.nui-styled) {display:flex;flex-direction:column;gap:5px;overflow:auto}
.nui-sidebar:where(.nui-styled) button {justify-content:flex-start;background:none;padding:12px 14px;gap:12px;box-shadow:none;
  border:none;color:#546177;font-size:14px;border-radius:10px}
.nui-sidebar:where(.nui-styled) button[aria-current=true] {color:var(--accent);background:#e5eeff;font-weight:600}
.nui-activity:where(.nui-styled) {display:block;border-radius:100%;border:3px solid #cfddfa}
.nui-activity:where(.nui-styled)[aria-busy=true] {border-top-color:var(--accent); animation:nui-spin .8s linear infinite}
@keyframes nui-spin {to {transform:rotate(1turn)}}
@media (prefers-reduced-motion:reduce) {.nui-activity:where(.nui-styled)[aria-busy=true] {animation:none}}
.nui-progress:where(.nui-styled) {appearance:none; background:#e9eef6;border:0;border-radius:10px;overflow:hidden}
.nui-progress:where(.nui-styled)::-webkit-progress-bar {background:#e9eef6}
.nui-progress:where(.nui-styled)::-webkit-progress-value {background:var(--accent);border-radius:10px}
.nui-progress:where(.nui-styled)::-moz-progress-bar {background:var(--accent);border-radius:10px}
.nui-stepper:where(.nui-styled) {display:flex}
.nui-stepper:where(.nui-styled) button {padding:0;flex:1;font-size:18px;border-radius:8px 0 0 8px}
.nui-stepper:where(.nui-styled) button + button {border-radius:0 8px 8px 0;border-left:0}
.nui-rating:where(.nui-styled) {display:flex}
.nui-rating:where(.nui-styled) button {padding:0;flex:1;border:0;box-shadow:none;background:none;color:#dae0eb}
.nui-rating:where(.nui-styled) button[aria-pressed=true] {color:#f5ae32}
.nui-rating:where(.nui-styled) button:hover {color:#e48c0a}
.nui-rating:where(.nui-styled) svg {width:21px;height:21px}
.nui-calendar:where(.nui-styled) span {color:#697993;font-size:12px;padding-bottom:7px}
.nui-calendar:where(.nui-styled) button {box-shadow:none;border:0;padding:0 5px;height:33px;min-width:32px}
.nui-calendar:where(.nui-styled) button[aria-pressed=true] {background:var(--accent);color:white}
''';
