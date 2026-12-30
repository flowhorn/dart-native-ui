// Rules are scoped to web views. Applications may override --nui-accent.
const webStyles = r'''
.nui-view, .nui-view * { box-sizing:border-box; }
.nui-view { --accent:var(--nui-accent,#2768ed); margin:0; min-width:0; min-height:0;
  color:inherit; font:inherit; accent-color:var(--accent); }
.nui-view[hidden] {display:none!important}
.nui-view svg {display:block; width:18px; height:18px; flex:none}
.nui-symbol svg {width:100%;height:100%}
.nui-symbol {display:block; color:var(--accent)}
.nui-label,.nui-selectable {display:flex; align-items:center; white-space:pre; overflow:hidden; line-height:1.45}
.nui-selectable {user-select:text;display:block;text-overflow:ellipsis}
.nui-view:is(button,input,select,textarea),.nui-view button {font:inherit; margin:0; color:inherit}
.nui-view button,.nui-view:is(button,select),.nui-view input[type=radio],.nui-view:is(input[type=checkbox],input[type=color],input[type=range]) {cursor:pointer}
.nui-view:is(button,input,select,textarea):focus-visible,.nui-view button:focus-visible {outline:3px solid #76a3ff;outline-offset:2px;z-index:1}
.nui-view button,button.nui-view {display:inline-flex; align-items:center; justify-content:center;
  gap:7px; background:white; border:1px solid #d5dce7; border-radius:8px; padding:7px 13px;
  line-height:1.35; font-weight:500; white-space:nowrap; box-shadow:0 1px 2px #122d5210}
.nui-view button:hover,button.nui-view:hover {background:#f0f5ff}
.nui-view button:active,button.nui-view:active {filter:brightness(.93)}
.nui-view button:disabled {cursor:default; opacity:.5}
button.nui-filled,button.nui-toggleButton[aria-pressed=true] {background:var(--accent);border-color:transparent;color:white}
button.nui-plain {color:var(--accent);border-color:transparent;box-shadow:none;background:none}
.nui-glass {background:#ffffffbe;backdrop-filter:blur(16px);box-shadow:inset 0 0 0 1px #dce5f2,0 2px 6px #16336909}
.nui-disclosure[aria-expanded=true] svg {transform:rotate(90deg)}
.nui-view:is(input:not([type=checkbox],[type=range]),select,textarea) {background-color:white;
  border:1px solid #d6deea; border-radius:8px; padding:5px 9px; box-shadow:0 1px 2px #122d5208; line-height:1.35}
.nui-view:is(input,textarea)::placeholder {color:#7a859a}
.nui-view.nui-area {resize:none}
.nui-view.nui-list {padding:5px}
.nui-list option {padding:8px 10px; border-radius:5px}
.nui-view.nui-color {padding:2px}
.nui-color::-webkit-color-swatch-wrapper {padding:1px}
.nui-color::-webkit-color-swatch {border:0;border-radius:5px}
.nui-toggle {appearance:none; background:#b7c0d0; border-radius:20px; transition:background .16s; padding:3px; border:0}
.nui-toggle:checked {background:var(--accent)}
.nui-toggle:before {content:"";display:block;width:18px;height:18px;border-radius:100%;
  background:white;box-shadow:0 1px 4px #0f244652;transition:transform .16s}
.nui-toggle:checked:before {transform:translateX(18px)}
.nui-radio {display:flex; flex-direction:column; gap:8px}
.nui-radio label {display:flex;align-items:center;gap:7px;cursor:pointer}
.nui-radio input {margin:0;width:16px;height:16px}
.nui-segments,.nui-tabs,.nui-pages {display:flex;align-items:stretch; background:#edf0f6; padding:3px;border-radius:9px;gap:2px}
.nui-view:is(.nui-segments,.nui-tabs,.nui-pages) button {flex:1; padding:6px 12px;min-width:0;
  overflow:hidden; font-size:13px;font-weight:500; line-height:17px;color:#59667d;border:0;
  box-shadow:none;background:transparent;border-radius:6px}
.nui-view:is(.nui-segments,.nui-tabs,.nui-pages) button:hover {color:var(--accent)}
.nui-view:is(.nui-segments,.nui-tabs,.nui-pages) button[aria-pressed=true] {
  background:white;color:var(--accent);box-shadow:0 1px 3px #162c541f,0 0 0 1px #102f5505;font-weight:600}
.nui-view.nui-pages {background:none; gap:4px;padding:0}
.nui-view.nui-pages button {padding:6px 0; background:#f3f5f9}
.nui-view.nui-pages button[aria-pressed=true] {color:white;background:var(--accent)}
.nui-navigation {display:flex;align-items:center;gap:16px;font-size:16px}
.nui-sidebar {display:flex;flex-direction:column;gap:5px;overflow:auto}
.nui-sidebar button {justify-content:flex-start;background:none;padding:12px 14px;gap:12px;box-shadow:none;
  border:none;color:#546177;font-size:14px;border-radius:10px}
.nui-sidebar button[aria-current=true] {color:var(--accent);background:#e5eeff;font-weight:600}
.nui-activity {display:block;border-radius:100%;border:3px solid #cfddfa}
.nui-activity[aria-busy=true] {border-top-color:var(--accent); animation:nui-spin .8s linear infinite}
@keyframes nui-spin {to {transform:rotate(1turn)}}
@media (prefers-reduced-motion:reduce) {.nui-activity[aria-busy=true] {animation:none}}
.nui-progress {appearance:none; background:#e9eef6;border:0;border-radius:10px;overflow:hidden}
.nui-progress::-webkit-progress-bar {background:#e9eef6}
.nui-progress::-webkit-progress-value {background:var(--accent);border-radius:10px}
.nui-progress::-moz-progress-bar {background:var(--accent);border-radius:10px}
.nui-stepper {display:flex}
.nui-stepper button {padding:0;flex:1;font-size:18px;border-radius:8px 0 0 8px}
.nui-stepper button + button {border-radius:0 8px 8px 0;border-left:0}
.nui-rating {display:flex}
.nui-rating button {padding:0;flex:1;border:0;box-shadow:none;background:none;color:#dae0eb}
.nui-rating button[aria-pressed=true] {color:#f5ae32}
.nui-rating button:hover {color:#e48c0a}
.nui-rating svg {width:21px;height:21px}
.nui-calendar > div:first-child {display:flex;align-items:center;justify-content:space-between;margin-bottom:12px}
.nui-calendar > div:last-child {display:grid;grid-template-columns:repeat(7,1fr);text-align:center;row-gap:2px}
.nui-calendar span {color:#697993;font-size:12px;padding-bottom:7px}
.nui-calendar button {box-shadow:none;border:0;padding:0 5px;height:33px;min-width:32px}
.nui-calendar button[aria-pressed=true] {background:var(--accent);color:white}
.nui-calendar button:disabled {visibility:hidden}
.nui-calendar > div:first-child button {font-size:21px;color:var(--accent)}
''';
