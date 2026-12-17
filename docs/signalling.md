# Signalling & Junctions

[Home](../README.md) · [Transit Map](map.md) · **Signalling & Junctions** · [Trains](trains.md) · [Stations & Infrastructure](stations.md) · [Placing, Mods & Versions](building.md) · [CC:Tweaked Scripts](scripts.md) · [Building a Factory Module](modules.md)

This page explains how BUOK Metro keeps its trains apart. It starts with a bare track and adds one idea per step, ending with the junctions. After the steps come the real numbers from the world and the sample track pieces you can paste into your own world.

- [1. A track with no signals](#1-a-track-with-no-signals)
- [2. One signal makes two sections](#2-one-signal-makes-two-sections)
- [3. A line of signals](#3-a-line-of-signals)
- [4. A signal works in one direction](#4-a-signal-works-in-one-direction)
- [5. Two tracks, one direction each](#5-two-tracks-one-direction-each)
- [6. Turning back at the end of a line](#6-turning-back-at-the-end-of-a-line)
- [7. The junction problem](#7-the-junction-problem)
- [8. The cross signal](#8-the-cross-signal)
- [9. The rule: cross signal in, entry signal out](#9-the-rule-cross-signal-in-entry-signal-out)
- [10. The 3-way junction](#10-the-3-way-junction)
- [11. A 4-way junction (not built)](#11-a-4-way-junction-not-built)
- [Signals in the world today](#signals-in-the-world-today)
- [Sample track pieces](#sample-track-pieces)

**Reading the diagrams:** trains are dark arrows pointing the way they drive. A signal is a coloured light on a short post. It stands on the right-hand side of the trains it controls and faces them. A dashed line across the track marks where the signal cuts the track. Grey signal housing = entry signal, orange housing = cross signal (steps 7 and 8 explain the difference). Steps 2, 3, 6, 7 and 8 are animated and loop. A still PNG of every step sits next to the SVGs in [`renders/signals/`](../renders/signals), for places that do not play SVG animations.

## 1. A track with no signals

![Two trains on one track, the one behind running into the one ahead](../renders/signals/step01.png)

A Create train follows its schedule, but on its own it does not watch out for other trains. If the train ahead is slower, or has stopped at a station, the train behind keeps going and runs into it. With one train per line that is fine. With two or more, the line needs signals.

## 2. One signal makes two sections

![One signal splitting the track into section A and section B](../renders/signals/step02.svg)

A signal cuts the track at the point where it stands. The track on each side becomes its own **section**. The signal looks at the section in front of it:

- **green:** the section ahead is empty, so the train may drive in;
- **red:** a train is in the section ahead, so the next train stops at the signal and waits.

In the animation, train 1 is in section B, so the signal is red and train 2 waits in section A. As soon as train 1 has left section B, the signal turns green and train 2 drives on, which turns the signal red again behind it.

## 3. A line of signals

![A line with four signals; trains wait only for the section directly ahead](../renders/signals/step03.svg)

More signals make more, shorter sections, so more trains fit on one line. A train only waits for the section directly in front of it. In the animation, train 2 is faster and catches up, but each time it reaches the signal in front of train 1's section it stops, and it drives on as soon as train 1 has moved one section further. Each signal is red while a train is in the section after it.

On BUOK Metro's lines there is a signal about every **16 blocks**. Shorter sections let trains follow each other more closely; longer ones need fewer signals.

## 4. A signal works in one direction

![Top: a train driving towards the signal stops. Bottom: a train coming from behind passes](../renders/signals/step04.png)

A signal only controls trains driving towards its face. A train coming from the other side drives past its back and ignores it. To control both directions at one spot, you put a second signal there facing the other way; seven posts in the world have a signal for each direction.

On a track used in both directions you would need signals for both directions everywhere, and trains meeting head-on could still block each other. That is why BUOK Metro does not run trains both ways on one track (next step).

## 5. Two tracks, one direction each

![Double track: the north track runs west, the south track runs east](../renders/signals/step05.png)

Every BUOK Metro line is double track, 4 blocks apart inside a 9×9 tunnel. Trains **keep right**, so each track carries one direction only and its signals face one way only. Every platform name ends with the letter of its track's direction:

| Line runs | Track | Direction | Letter |
|---|---|---|---|
| east–west | north track | westbound | **[B]** (*Batı*) |
| east–west | south track | eastbound | **[D]** (*Doğu*) |
| north–south | west track | southbound | **[G]** (*Güney*) |
| north–south | east track | northbound | **[K]** (*Kuzey*) |

## 6. Turning back at the end of a line

![A train arrives on the eastbound track, reverses at the platform and leaves on the westbound track through a crossover](../renders/signals/step06.svg)

A Create train only changes direction while it is stopped at a station, and only if it has controls at both ends. At the end of a line it arrives on one track ([D] in the picture), reverses at the platform, and then has to get onto the other track to drive back ([B]). A **crossover** (two switches in an X) just before the platforms lets it do that. Crossovers also sit wherever a train has to turn back in the middle of a line, such as the deep-tunnel crossover used by `bakım aracı [1]`.

A crossover is the simplest junction, and junctions need one more idea.

## 7. The junction problem

![With entry signals, train A stops inside the junction and train B is stuck](../renders/signals/step07.svg)

Where tracks cross or split, Create treats all the crossing tracks as **one section**. A train anywhere in the junction blocks every other route through it.

The signals so far are **entry signals**: they only check the section directly ahead. Here A's entry signal sees an empty junction and turns green, so A drives in. But C is in the section after the junction, so A has to stop at the exit signal, inside the junction. Now B cannot cross either, even though B's own route is free. On a busy network this spreads until everything stands still.

## 8. The cross signal

![With a cross signal, train A waits before the junction and train B goes through](../renders/signals/step08.svg)

Create has a second signal type, the **cross signal** (switch a signal between the two types with a wrench). A cross signal only turns green when the train can drive through the next section *and out the other side* without stopping. It checks the section after the junction as well.

In the same situation, A's cross signal stays red because C is in the way. A waits before the junction, the junction stays empty, and B goes through. When C leaves, A's cross signal turns green and A drives through without stopping.

Cross signals belong in front of junctions. On plain track an entry signal is enough, and it lets trains move up one section at a time.

## 9. The rule: cross signal in, entry signal out

![A scissors crossover with a cross signal on each track going in and an entry signal on each track going out](../renders/signals/step09.png)

Every junction in BUOK Metro is signalled the same way:

1. every track going **into** a junction gets a **cross signal**, so no train stops inside;
2. every track coming **out** of it gets an **entry signal**, which ends the junction section;
3. there are **no signals inside** the junction.

The crossover from step 6 then needs four signals: a cross signal on each track going in, an entry signal on each track going out. All 13 junction areas in the world follow this rule, including the yard throat in front of Depo.

## 10. The 3-way junction

![A double-track line with a branch to the south: four curves, three cross signals in, three entry signals out](../renders/signals/step10.png)

Where a line splits, the branch joins the main line with four curves, so a train from any of the three directions can go to either of the other two. Following the rule, the three tracks going in each get a cross signal and the three tracks going out each get an entry signal: six signals in all. The whole junction is one section, so only one train is inside at a time, and nobody ever stops in it.

## 11. A 4-way junction (not built)

![A crossing of two double-track lines with eight curves, four cross signals in and four entry signals out](../renders/signals/step11.png)

The same rule scales to a crossing of two lines. Four tracks go in (four cross signals), four come out (four entry signals), and eight curves plus the straight tracks allow all 12 moves: straight on, left or right from each side.

This junction is not in the world. Its sample piece shows how one would be built. Because the whole crossing is a single section, only one train can use it at a time. For a busy crossing it is better to put one line 8 blocks higher (see the slope piece below) and join the two with ramps, so trains going straight never wait for each other.

## Signals in the world today

Read from the world's train data (`data/create_tracks.dat`):

- **96 signals**: 77 entry signals and 19 cross signals, all one-way. Seven posts carry a signal for each direction.
- **92 switches** in **13 junction areas**, and **28 stations**.
- **Known problems:**
  - two signals show `INVALID`: one in the Depo lead at `(-42, 50, 66)`, one approaching Penbeköy's crossover at `(62, 50, 267)`;
  - three pairs of signals stand very close together on the same track.

The sample pieces below have a **Nixie tube** above each signal, which shows that signal's state on the tunnel wall.

## Sample track pieces

Tunnel and junction pieces built to the rules above, for **1.18.2 (Create 0.5)** and **1.21.1 (Create 6.0)**. They use Minecraft and Create blocks only, and keep their curves and signals when pasted.

Every bend in the junction pieces is a 90° curve of radius 7.5, the curve Create places with a normal click (each track its own curve, so the two tracks spread apart in the bend). Holding sprint while placing gives a wider curve. The [wagon curve calculator](https://ardyln.github.io/buokmetro/calculator/) shows which trains fit these bends.

| Piece | Size (W×H×L) | Blocks | Curves | Signals | 1.18.2 (Create 0.5) | 1.21.1 (Create 6.0) |
|---|---|---:|---:|---|---|---|
| Straight tunnel (`track_straight`) | `15×9×9` | 510 | none | 2 entry, 2 Nixie tubes | [`track_straight.nbt`](../schematics/1.18.2/track_straight.nbt) | [`track_straight.nbt`](../schematics/1.21.1/track_straight.nbt) |
| Scissors crossover (`track_crossover`) | `12×9×9` | 418 | 2 S-curves | 2 cross, 2 entry, 4 Nixie tubes | [`track_crossover.nbt`](../schematics/1.18.2/track_crossover.nbt) | [`track_crossover.nbt`](../schematics/1.21.1/track_crossover.nbt) |
| 3-way junction, wye (`track_wye`) | `23×9×17` | 1,101 | 4 right-angle bends | 3 cross, 3 entry, 6 Nixie tubes | [`track_wye.nbt`](../schematics/1.18.2/track_wye.nbt) | [`track_wye.nbt`](../schematics/1.21.1/track_wye.nbt) |
| 4-way junction, not built (`track_4way`) | `23×9×23` | 1,347 | 8 right-angle bends | 4 cross, 4 entry, 8 Nixie tubes | [`track_4way.nbt`](../schematics/1.18.2/track_4way.nbt) | [`track_4way.nbt`](../schematics/1.21.1/track_4way.nbt) |
| 8-block slope (`track_slope`) | `23×17×9` | 982 | 2 slopes | none | [`track_slope.nbt`](../schematics/1.18.2/track_slope.nbt) | [`track_slope.nbt`](../schematics/1.21.1/track_slope.nbt) |

![Straight tunnel](../renders/track_straight.png)

![Scissors crossover](../renders/track_crossover.png)

![3-way junction](../renders/track_wye.png)

![4-way junction (not built)](../renders/track_4way.png)

![8-block slope](../renders/track_slope.png)

---

[Home](../README.md) · [Transit Map](map.md) · **Signalling & Junctions** · [Trains](trains.md) · [Stations & Infrastructure](stations.md) · [Placing, Mods & Versions](building.md) · [CC:Tweaked Scripts](scripts.md)
