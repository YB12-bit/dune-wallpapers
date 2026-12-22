#!/bin/sh
# Rebuilds the wallpapers from src/. Run from the folder above src.
mk(){ { echo "<!doctype html><html lang=en><meta charset=utf-8><title>$2</title><style>html,body{margin:0;height:100%;background:#000;overflow:hidden}canvas{display:block;width:100vw;height:100vh}</style><body><canvas></canvas><script>"
 echo 'const FRAG=`'"$(cat src/common.glsl)"; echo "#define SCENE $3"; cat "src/$4"; echo '`;'; [ $3 -gt 4 ] && cat src/figures.js; echo "const QUALITY=$5,MAXPX=$6,SCENE=$3;"; cat src/run.js; echo '</script></body></html>'; } > "$1"; }
mk 1-golden-hour.html "Golden Hour" 1 dunes3d.glsl .8 1.3e6
mk 2-two-moons.html "Two Moons" 2 dunes3d.glsl .8 1.3e6
mk 3-something-below.html "Something Below" 3 dunes3d.glsl .8 1.3e6
mk 4-paper-dunes.html "Paper Dunes" 4 layers.glsl 1 4e6
mk 5-the-walker.html "The Walker" 5 film.glsl 1 2e6
mk 6-the-worm.html "The Worm" 6 film.glsl 1 1.6e6
mk 7-the-crowd.html "The Crowd" 7 film.glsl 1 2e6
{ sed '/<!--PAGES-->/,$d' src/preview.html
 for n in 1 2 3 4 5 6 7; do echo "<script type=text/plain id=w$n>$(base64 -w0 $n-*.html)</script>"; done
 sed '1,/<!--PAGES-->/d' src/preview.html; } > preview.html
