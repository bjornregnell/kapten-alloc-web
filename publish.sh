scala clean .
scala run bump-version.sc
sbt "clean;fastLinkJS"

# fileadmin.cs.lth.se is only reachable from the LU network or via VPN (since 2026-12). Off VPN,
# scp does not fail fast: it waits for the TCP timeout, often a minute or more per call. So probe
# the ssh port first, with a 5 s limit, and skip the fileadmin copy with a hint instead of hanging.
# A plain TCP probe tests the network only, not login, so it works with any ssh auth setup.
# ConnectTimeout on scp guards against a connection that dies after the probe.
if timeout 5 bash -c '</dev/tcp/fileadmin.cs.lth.se/22' 2>/dev/null
then
  scp -o ConnectTimeout=10 target/js/main.js index.html $LUCATID@fileadmin.cs.lth.se:pgk/kaptenalloc/.
else
  echo "!!! fileadmin.cs.lth.se is not reachable: turn on LU VPN (or use the LU network) and re-run."
  echo "    SKIPPING the fileadmin copy; the GitHub Pages step below still runs."
fi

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
