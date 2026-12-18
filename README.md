# Catalan Trainer

A free, offline-capable web app for mastering the Catalan Opening (1.d4 Nf6 2.c4 e6 3.g3), from either side.
Live at https://set0panda.github.io/CatalanTrainer/

It is a sister app of the [Queen's Gambit Trainer](https://github.com/Set0Panda/QueensGambit), with the same features:
drills with spaced repetition, Explore with the Lichess masters database, about 200 master games to guess through,
Stockfish 19 to play against and review your games, short lessons on Catalan plans and traps, and My games for your own
Lichess and Chess.com games. English and Spanish.

**Separate from the other apps on set0panda.github.io:** its own install identity (`/CatalanTrainer/`), its own saved
progress (`cat1`), its own offline cache (`cat-…`) and its own sign-in storage (`cat-auth`), so installing or resetting it
never touches En Prise, the Queen's Gambit Trainer or the rest.

**Account sync** uses the Queen's Gambit Trainer's Supabase project, so one account works in both apps, with a separate
table (`cat_progress`). To turn it on, in that project:
1. SQL Editor: run `supabase/schema.sql` from this repo.
2. Authentication -> URL Configuration: add `https://set0panda.github.io/CatalanTrainer/` to Redirect URLs.

**Data:** `tools/build.py` downloads the positions and games from Lichess (`py -3 tools/build.py 4000 200`). Lichess
rate-limited its cloud evaluations, so the 800 most-played positions were evaluated with the app's own Stockfish
(depth 18) instead; the app works out the rest on the device.

Licence GPL-3.0 (Stockfish). Sounds: Lichess SFX set by Enigmahack (AGPLv3+). Fonts: Archivo and Inter (OFL).
