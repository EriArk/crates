# Button Wars — rules and design

Button Wars keeps a short match to one shared rule: a player should react to a
signal, not guess its timing. The cue delay is seeded for each round and lasts
between 1.5 and 4 seconds after the common two-second start countdown.

- Five rounds; the side with more points wins. A tie is recorded as a draw.
- A press before the lit signal is a false start and awards the point to the
  opponent. A signal ignored for three seconds ends the round without a point.
- The bot responds after a seeded delay, so repeated practice is deterministic
  for a given match seed but does not use an impossible instant response.
- Local two-player mode has independent controls. Online play uses the existing
  admitted two-seat arcade activity; latency affects reaction timing.
- Reaction time is measured in 30 Hz simulation ticks. No currency, persistent
  progression, ranking, or server-verified result is attached to this game.

Future variants can add short sequence-memory and alternating-button trials.
They should remain optional modes in the same title and preserve the readable
signal/false-start rules.
