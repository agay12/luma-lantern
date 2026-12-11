# Luma Lantern

A daily-episode streak board for independent creators, as a Gno.land realm.

I publish a short animated fantasy episode every day. One episode is easy.
Not breaking the chain for weeks is the hard part, and right now that chain
only exists in my head and in a spreadsheet. Luma Lantern puts it on-chain
where anyone can check it.

Built for the Gnome Tavern hackathon on DoraHacks (Gno.land, submissions
close 18 Dec 2026 01:00 UTC).

## How it works

1. A creator calls `RegisterSeries(name, genre)` and gets a series ID.
   Names are unique, case-insensitive.
2. Once per UTC day the owner calls
   `PublishEpisode(seriesID, title, link, contentHash)`. The link is the
   public episode (YouTube, Facebook, wherever it lives) and the hash pins
   the episode file, so an old episode cannot quietly be swapped for a
   different one. Publishing twice in one day is rejected. Miss a day and
   the streak resets to 1 on the next publish, best streak is kept.
3. Viewers call `LightLantern(episodeID)` on episodes they liked. One
   lantern per address per episode, and you cannot light your own series.
4. The realm's `Render` page is the dashboard, no separate frontend:
   series ranked by lanterns, then current streak, then episode count.
   `?path=s/<id>` shows one series with its episodes newest first,
   `?path=help` shows usage.

No token and no money moves through the realm. Lanterns are just a signal.
That is on purpose, a streak board should not need a treasury to be useful.

## Status, honestly

Working and verified locally on 11 Dec 2026 with the Gno v1.8.1 toolchain:

- `gno test -v .` in `realm/`: 6/6 tests pass (streak growth, same-day
  rejection, streak reset after a missed day, owner-only publishing,
  lantern rules including no self-lighting and no double-lighting,
  input validation, Render output with markdown escaping, and the public
  crossing-function path).
- `gno lint .`: clean.
- Full flow on a local `gnodev` chain: register a series, publish an
  episode, a second account lights a lantern, then the board and series
  pages render with the right numbers. Transcript in
  `demo/local-demo.txt`.

Not done yet:

- Onyx testnet deployment. The deployer address is
  `g1c60h0z8k778kvn2r8kst63w7yjn2s2t346ek48` and the realm path will be
  `gno.land/r/g1c60h0z8k778kvn2r8kst63w7yjn2s2t346ek48/lumalantern`.
  It is waiting on testnet GNOT from the faucet (https://faucet.gno.land,
  pick Onyx, the faucet has a captcha so a human has to click it).
  `scripts/deploy-onyx.sh` does the deploy once the address is funded.
  This section gets updated with the live link and tx hash after that.

Known limits: series and episodes are kept in slices with linear scans,
fine for a board this size, would want an AVL tree if it ever got big.
Day boundaries are UTC, not the creator's local timezone. The content
hash is whatever string the creator supplies, the realm checks its length
but cannot verify it against the linked video.

## Run it yourself

Install the toolchain (prebuilt binaries, no Go needed):

```
curl -fsSL https://raw.githubusercontent.com/gnolang/gno/master/misc/install.sh | sh -s -- --version v1.8.1
export PATH="$HOME/.gno/bin:$PATH"
```

The prebuilt binaries look for the Gno standard library under `GNOROOT`,
so point it at the matching source release:

```
curl -fsSL -o /tmp/gno-v1.8.1.tar.gz https://github.com/gnolang/gno/archive/refs/tags/v1.8.1.tar.gz
mkdir -p ~/.gno/src && tar -xzf /tmp/gno-v1.8.1.tar.gz -C ~/.gno/src
export GNOROOT="$HOME/.gno/src/gno-1.8.1"
```

Then:

```
cd realm
gno test -v .
gno lint .
gnodev local .
# open http://127.0.0.1:8888 and find the lumalantern realm
```

Calling it with gnokey (string arguments are passed raw, no inner quotes):

```
gnokey maketx call \
  -pkgpath "gno.land/r/g1c60h0z8k778kvn2r8kst63w7yjn2s2t346ek48/lumalantern" \
  -func RegisterSeries -args 'My Series' -args 'fantasy shorts' \
  -gas-fee 10000ugnot -gas-wanted 10000000 -broadcast \
  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <your-key>
```

## Layout

- `realm/lumalantern.gno` the realm: state, rules, events, Render dashboard
- `realm/lumalantern_test.gno` unit tests, zero external package deps
- `realm/gnomod.toml` module path (the deployer namespace above)
- `scripts/deploy-onyx.sh` deploy + smoke test on Onyx once funded
- `demo/local-demo.txt` transcript of the local chain run

## Roadmap if it gets used

Season checkpoints every 10 episodes with an audience vote on continuing
or closing the arc, which is how I already run my own series. Local
timezone day boundaries per series. A small read-only JSON-ish stats
endpoint per series so other dashboards can embed the streak.

## License

MIT
