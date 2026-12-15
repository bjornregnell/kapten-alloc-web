scala clean .
scala run bump-version.sc
sbt "clean;fastLinkJS"
scp target/js/main.js $LUCATID@fileadmin.cs.lth.se:pgk/kaptenalloc/.
scp index.html $LUCATID@fileadmin.cs.lth.se:pgk/kaptenalloc/.

# Also publish to GitHub Pages. Since 2026-12 fileadmin.cs.lth.se is only reachable from the LU
# network or via VPN, so students without VPN use https://lunduniversity.github.io/pgk/kaptenalloc/
# instead. index.html loads main.js with a RELATIVE path, so the same two files work in both places.
# This assumes a clone of github.com/lunduniversity/lunduniversity.github.io at WEB_LOCAL_GITHUB.
WEB_LOCAL_GITHUB=../../lunduniversity/lunduniversity.github.io
WEB_DEST=pgk/kaptenalloc
# Pull BEFORE copying: commits pushed from elsewhere would otherwise make the push below fail with
# "rejected (fetch first)". --ff-only never merges or rewrites; if the clone has diverged it stops,
# and the GitHub Pages update is skipped with a message instead of making a mess.
if (cd $WEB_LOCAL_GITHUB && git pull --ff-only)
then
  cp target/js/main.js index.html $WEB_LOCAL_GITHUB/$WEB_DEST/.
  # git commit fails (and the push is skipped) when nothing changed, which is fine.
  (cd $WEB_LOCAL_GITHUB && git add $WEB_DEST/main.js $WEB_DEST/index.html && git commit -m "update pgk/kaptenalloc" && git push)
else
  echo "!!! could not fast-forward $WEB_LOCAL_GITHUB: SKIPPING the GitHub Pages update"
fi
