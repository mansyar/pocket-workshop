# Signal Garden playtest guide

Status: not yet performed. This is the script for the external playtest of the
MVP. Fill in the tester slots and results only after sessions have been run.
Do not mark a session complete until all five slots have notes.

## Purpose

Signal Garden is a relaxed garden puzzle with no fail states, timers, lives,
or scores. This playtest checks whether a new player can enjoy it for 15
minutes without help and whether they want to try another card.

Record what happens without teaching the game during the session. The goal is
to find confusing moments and real defects, not to test the tester.

## Success criteria

These are product targets for the external playtest. They have not yet been
measured.

| Criterion | Target | How to measure |
| --- | --- | --- |
| Unaided play | 5 of 5 external testers play for 15 minutes without facilitator help | Record the session length and every help request for each tester |
| Interest in another card | At least 3 of 5 testers ask to try another card without being prompted | Record the first unprompted request, with the time and exact words |
| Card 1 clarity | A new player places a tile, presses Grow, and sees a bloom without a facilitator explanation | Record yes or no for each tester, plus the time to first bloom |
| Saved progress | Closing and reopening the game keeps completed cards and unlocked postcards on Windows and Android 10 or newer | Record yes or no for each tester and platform tested |

## Before each session

1. Choose a fresh anonymous tester ID: `T1`, `T2`, `T3`, `T4`, or `T5`.
2. Record the build and platform on the tester row: commit or tag, build file
   name, Windows version or Android device and version.
3. Start from a fresh local save. Close the game, then delete `profile.json`,
   `profile.json.bak`, and `profile.json.tmp` from the game's user data folder
   so completed cards and unlocked postcards start empty. Do not delete any
   other file on the tester's device.
4. Open the game at 640 by 360 on Windows, or on a physical Android 10 or newer
   arm64 device in landscape.
5. Read this short opening line in a neutral voice: "This is Signal Garden.
   Please play for about 15 minutes. I will stay quiet while you play, so it is
   as close to normal play as possible. You can stop at any time."
6. Start the notes template and timer. Do not explain controls, goals, cards,
   or where buttons are.

## Ground rules for the facilitator

- Do not help with gameplay. In-app hints and the Seed Note are part of the
  game and testers may use them freely.
- If a tester asks for help, say: "I cannot answer that during the session.
  Please do what you would do if I were not here." Write down the question and
  the time.
- Do not point at the screen, suggest a move, or react to mistakes.
- Only step in if the tester asks to stop, the game crashes or blocks all
  input, or there is a safety issue. Record why.
- Keep the session to 15 minutes for the success measure. If a tester wants to
  keep playing after 15 minutes, allow it and record it separately.
- Wait until the notes are complete before explaining any rules. After the
  session, ask whether the tester wants the controls explained.

## 15-minute session script

### Minutes 0 to 2: first look

Stay quiet while the tester opens the game. Note where they look and tap
first, whether they read the goal on Card 1, and whether they try a tray tile,
tap the board, rotate a tile, or press Grow. Do not prompt.

### Minutes 2 to 10: first card

Watch the tester work on Card 1. Note:

- Whether they place a tile, press Grow, and see a bloom without help.
- How they discover rotation, undo, reset, valves, or filters if those appear.
- Whether they use the hint or Seed Note, and what the hint made them do next.
- Whether they seem to expect a different result from Grow, or wait for
  something that does not happen.
- Anything that takes more than 2 minutes to work through. Record it as
  friction and let them continue without help.

If the tester moves to another card, Sandbox, Postcards, or Garden Shed on
their own, allow it and note the time and reason if they say it aloud.

### Minutes 10 to 12: free choice

Keep observing. Note whether the tester chooses another card or Sandbox, or
stays with the current card. Record any unprompted request such as "Can I try
another card?", with the exact time and words. Do not ask whether they want to
try another card yet.

### Minutes 12 to 13: close and reopen check

At about 12 minutes, say: "Please close the game completely and open it again.
Tell me when you are back in."

Do not tell the tester where to look or what should be saved. After they
reopen the game, note whether the completed card and its unlocked postcard are
still there. On Android, run this check on a physical Android 10 or newer arm64
device. If no such device is available, write "not run on Android" and do not
count it as passed.

### Minutes 13 to 15: continue and wrap up

Let the tester play freely until 15 minutes. At 15 minutes, ask these open
questions and write the answers in the tester's own words:

1. "What did you think you were trying to do?"
2. "What did Grow do?"
3. "What was the best part, and what was confusing or slow?"
4. "Would you like to try another card now?"
5. "What would you change next?"

The answer to question 4 is not counted as the interest criterion. Only a
request the tester made on their own before this question counts.

## Observation prompts

Use these prompts to keep notes focused. They are for the facilitator, not
questions to ask the tester during play.

- First 60 seconds: Where do the tester's eyes and hands go? Do they read the
  Card 1 goal, pick up a tray tile, tap a board cell, rotate, or press Grow?
- Card 1 path: Did the tester place a tile, press Grow, and see a bloom without
  help? Record yes or no and the time.
- Feedback: Did they notice the bloom, completion panel, saved note, or
  unlocked postcard? Did any signal rely on color alone for them?
- Controls: Did they find the tray selection, rotation, undo, reset, valve,
  filter, or Grow button when needed? Did they use keyboard focus, Back, or
  Escape if on Windows?
- Navigation: Did they find Cards, Sandbox, Garden Shed, and Postcards on their
  own? Did they return from a page with Back or Escape?
- Settings: Did they change volume, mute, Reduced Motion, or display mode? Did
  the change make sense to them?
- Interest: Did they ask to try another card on their own? Record the time,
  exact words, and what they were doing when they asked.
- Friction or bug: Was the app slow, blocked, or broken, or was it clear but
  hard to understand? Label each note as friction or bug.

## Tester slots

Use anonymous IDs only. Do not write names, contact details, or account names
in this table. Status starts as "Not yet performed".

| Tester ID | Session status | Date and build | 15 minutes unaided | Asked to try another card on their own | Card 1 place, Grow, bloom without help | Progress kept after close and reopen | Notes file |
| --- | --- | --- | --- | --- | --- | --- | --- |
| T1 | Not yet performed | | | | | | |
| T2 | Not yet performed | | | | | | |
| T3 | Not yet performed | | | | | | |
| T4 | Not yet performed | | | | | | |
| T5 | Not yet performed | | | | | | |

## Results summary

Fill in after all five sessions. Keep this summary near the notes files.

| Criterion | Target | Result | Met |
| --- | --- | --- | --- |
| Testers who played 15 minutes unaided | 5 of 5 | Not yet performed | |
| Testers who asked to try another card on their own | At least 3 of 5 | Not yet performed | |
| Testers clear on Card 1 place, Grow, bloom | All 5, no help | Not yet performed | |
| Progress kept after close and reopen | All testers on Windows and physical Android 10+ | Not yet performed | |

Facilitator: ____________________

Sessions completed: ____ of 5

Date closed: ____________________

Overall result: ____________________

## Privacy-safe notes

- Use only anonymous tester IDs `T1` through `T5` in notes, issues, and
  commits. Do not record names, email addresses, phone numbers, accounts, or
  other personal details.
- The game has no accounts, telemetry, or analytics. It stores only the local
  `profile.json` save on the tester's device and does not send play data
  anywhere.
- Do not record audio, video, screen capture, or photos unless the tester gives
  separate explicit consent first. The default is no recording. If consent is
  given, write down what is recorded and when it will be deleted. Never record
  a minor.
- Keep facilitator notes in a private local file. Share only the anonymous ID,
  build, steps, expected result, and actual result in bug reports.
- Tell the tester they can stop at any time and can ask for their notes to be
  deleted. Delete raw notes when they are no longer needed.

## Bug and friction capture

Use one row per finding. Label a finding as a bug when the game crashes, blocks
input, loses saved progress, or behaves differently from its own rules. Label
it friction when the game works but the tester is confused or slowed down.

| ID | Tester | Build | Platform and device | Screen or card | Type | Steps to repeat | Expected | Actual | Severity | Follow-up |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| | | | | | | | | | | |

Severity guide:

- Blocker: the tester cannot play, finish a card, return to the game, or keep
  their save. Stop and log a fix request.
- Major: a feature does not work or progress is not saved, but play can
  continue. Log a fix request.
- Minor: a visual, text, or audio glitch with no effect on play. Log a fix
  request.
- Friction: the tester is confused or slowed, but the game follows its design.
  Keep as a note and review all five sessions before changing anything.

Do not tune card difficulty, hints, or progression from one session. Fix
objective defects with a test, and review friction patterns across all five
testers before planning changes.
