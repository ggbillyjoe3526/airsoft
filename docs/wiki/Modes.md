# Modes

Pick the mode on the **Match** screen, with the map, your team, the [bots](Bots) and the rules. The modes are listed
Attack / Defend first, then Elimination, then Plant The Bomb, then Practice. Attack / Defend is picked to start with
(on a map without a flagpole, Elimination). Every mode is played
in rounds against the clock, and the first team to the rounds to win takes the match. Teams swap ends at half time,
one round before the win, so the deciding round is always played in the second half.

## Elimination

The classic: **take out the whole other team** to win the round. If both teams are knocked out at once, the round is a
draw and is played again under the same number. If the clock runs out with players left on both sides, the round goes
to [the overtime flag](#the-overtime-flag).

### The overtime flag

A clock run out with players left on both sides puts a flag up near the middle of the map, and the first team to touch it, within <!-- wiki:config overtime_config.reach --> m of its foot, wins the
round. Players of both teams at it hold each other off, and a team knocked out while it is up still loses. Untouched
for <!-- wiki:config overtime_config.time --> seconds, the round is a draw, played again. Bots go for it a moment after
it goes up, still fighting anyone they see ([Bots](Bots#the-overtime-flag)). Three quick whistle blasts and an
**OVERTIME · TOUCH THE FLAG** banner say it is up; the flag rises out of the ground, a chequered off-white and dark
cloth on a short pole with a ring on the floor at its reach, and the clock shows **OT** and the flag's time left. Once
touched, its cloth and ring take that team's colour and the banner says **FLAG TOUCHED**. Attack / Defend has none.

## Attack / Defend

One team attacks, the other defends a flagpole at the defenders' end. The team you pick attacks first, and the sides
swap at half time; the Match card says who attacks first. Depot and Woodland have two poles, **A** and **B**, one on
each site: the attackers win by raising their flag on either, and each pole's flag goes up and down on its own.

- **Attackers** raise their flag by standing at the pole, on the rope, for **<!-- wiki:config flag_config.raise_time --> seconds** (a
  big field takes longer: the [Maps](Maps) table lists each field's flag raise, and the Match page says it under the rules when you pick one), then
  win the round by **holding it up for <!-- wiki:config flag_config.hold_time --> seconds**. With one life the flag stays up on its own; with
  [respawns](#respawns) an attacker has to stay on the rope through the hold, as a flag left alone slips down. A defender
  on the rope pulls it off the top and the hold starts again; with both teams on the rope the hold waits. The FLAG gauge
  counts the hold down: **HOLD 3, 2, 1**
- **Defenders** win by holding out until the clock runs out (or, with [respawns](#respawns) off, by taking out every
  attacker). Defenders at the pole
  pull a raised flag down in **<!-- wiki:config flag_config.lower_time --> seconds**.
- With both teams at the pole, the flag holds still.
- **Overtime:** if attackers are on the rope, or a raised flag is being held, when time runs out, the round goes on
  for up to <!-- wiki:config flag_config.max_overtime --> seconds while they keep at it. "OT" on the clock shows what is left.

On the field a ring round the pole shows its reach: white with nobody on the rope, the attackers' colour as they
raise, the defenders' as they pull down, and yellow with both there. The flag climbs in the attackers' colour and the
rope ratchets as it moves. The HUD shows **ATK** and **DEF** tags over the scores, a **FLAG** gauge with 12 notches,
a "FLAG · 24 m" marker over the pole, and "Their flag is going up!" when you defend away from the rope. With two
poles a big **A** or **B** stands over each, the minimap shows both, and the marker and the gauge follow the pole in
play: the one being fought over, until a flag going up at the other stands higher or the fight ends; else the flag
going up; else the nearer pole. The marker reads "FLAG B · 24 m", and the warning names the flag going up ("Their flag
is going up at B!").

A map needs a flagpole for Attack / Defend; the Match screen says when one hasn't got it.

## Plant The Bomb

One team carries a bomb to the other team's end and plants it at **Site A** or **Site B**; the other team keeps it
out, or defuses it before it goes off. The bomb is a field prop: four grey-green blocks bound with silver tape, a
keypad timer with an LCD and a lamp on top, and a red and a blue wire looping into the front end; carried, it rides on
its side at the carrier's hip. When it goes off it pops a cloud of dust with a long, loud burst, and nobody is hit by
it. The team you pick attacks first, and the
sides swap at half time. Every field has both sites.

- **The bomb starts on the ground** just ahead of the attackers' start each round. Stand over it and **hold <!-- wiki:key use_door -->**
  to pick it up. Your teammates leave it to you for the first <!-- wiki:config bot_config.plant_player_first -->
  seconds, then one of them takes it and plants it without you
  ([Bots](Bots#bots-in-plant-the-bomb)). A carrier who is hit drops it where they stood, for any attacker to pick up.
- **Planting:** stand inside a site's ring with the bomb and hold <!-- wiki:key use_door --> for
  **<!-- wiki:config plant_config.plant_time --> seconds**. You set the bomb on the ground just in front of you and
  your replica is put away while you key it in, so you can't shoot; let go or step out and you start again, and your
  replica comes back. Bots crouch beside it, no weapon in hand. While you carry the bomb it shows as a row in your
  weapon rail ([HUD](HUD-and-Minimap#the-weapon-rail)), lit while you set it. A code beeps as it is keyed in, and anyone within about <!-- wiki:config sound_config.plant_work_reach -->
  m hears it.
- **Armed**, **BOMB ARMED** shows under the score bar for everyone, and the bomb goes off after its fuse runs out, beeping faster as its
  time runs down. Each field has its own fuse, shorter where the defenders' way back to a site is short: the
  [Maps](Maps) table lists each field's, and the Match page says it under the rules when you pick Plant The Bomb. The round's clock stops mattering: only the fuse counts now.
- **Defusing:** a defender within reach of the armed bomb holds <!-- wiki:key use_door --> for
  **<!-- wiki:config plant_config.defuse_time --> seconds**, replica put away as for planting. Past half way the work is kept: let go after that and
  the next try starts from half.

**Attackers win** when the bomb goes off, or by taking out every defender at any time. **Defenders win** by defusing
the bomb, by taking out every attacker before it is armed, or by keeping it from being armed until the clock runs
out. Once the bomb is armed, taking out the attackers is not enough: it still has to be defused. An attacker keying
the code as the clock runs out gets up to <!-- wiki:config plant_config.max_overtime --> seconds more to finish.

On the field each site has a ring on the floor and a big **A** or **B** over it. The ring takes the attackers' colour
while the bomb is keyed in and once it is armed, and the defenders' while it is being defused. The bomb's lamp winks
amber while it waits on the ground, flashes red with each beep once armed, and ends green when it is made safe. While
someone defuses it, a pair of teal wire cutters lies open beside its wires. Whoever carries it wears it strapped at the
left hip, so you can tell the carrier at a glance.

A map needs bomb sites for Plant The Bomb; the Match screen says when one hasn't got them.

## Respawns

In **Attack / Defend** and **Plant The Bomb** a hit doesn't end your round. You call your hit and walk off as usual,
and a few seconds after the hit you come back into the round with full magazines, so a round runs its clock unless a
flag goes up or the bomb is planted. **Elimination** keeps one life a round. The Custom rule **Respawns** can turn them
on in every mode, or off in all of them. Someone still walking off as their wait runs out fades from the field over
half a second before they come back, never blinking out mid-walk; while anyone can see them they walk on first, up to
3 s more, so they fade out of sight where they can (thick leaves or a smoke cloud between hide them, as they hide you
from the bots).

- **How long you wait.** The attackers wait <!-- wiki:config round_config.respawn_delay --> seconds. The defenders'
  wait in Attack / Defend is set for each field so both sides win about as often: 15 s on **Depot**, whose poles are
  close to the defenders' start, 11 s on **Woodland**, whose two poles are far apart and whose defenders see
  between the trees, and 7 s on **Subway**, against
  Normal bots. Better defenders hold a pole longer, so against **Hard** bots the defenders wait 1.9 times as long but
  never more than <!-- wiki:config round_config.defender_respawn_most --> seconds (Depot's is that most; Woodland
  and Subway set their own, 13 s and about 15 s), and against **Easy** bots three
  quarters as long (about 11 s, 8 s and 5 s). In Plant
  The Bomb they wait <!-- wiki:config round_config.plant_defender_respawn_delay -->
  seconds, but 3 s on **Subway**, whose sites the attackers reach quickly (8 s there against Hard bots), 9 s on
  **Woodland**, whose defenders see the attackers coming between the trees (12 s there against Hard bots), and against
  **Hard** bots 8 s on **Depot**, whose bomb sites are close to the defenders' start.
- **Where you come back.** While you wait, a **RESPAWN IN** panel at the bottom of the screen lists your **start
  area** and your end's **forward spawns** (two, or three at Subway's tunnel end), nearer the fight. Pick one with
  **1**, **2**, **3** or **4** (the first two replica slots, Holster and Smoke) or the mouse wheel. Your pick is kept for next time. You come back facing the way that
  spawn faces, with the last life's hit lines and "What got you" card cleared. While you wait, the view stays on the
  teammate you were watching.
- **An enemy near shuts a forward spawn.** With an enemy within <!-- wiki:config round_config.forward_block_radius -->
  m of it, the panel greys it out and a pick of it brings you back at your start area instead. So does a forward
  spawn whose spots are all taken by teammates standing on them (a big team coming back at once).
- **A flag left alone slips back down.** With respawns, a flag nobody is working, raised or part-raised, slides to the bottom in
  <!-- wiki:config flag_config.respawn_slip_time -->
  seconds, so a raise has to be finished and held, not built up a hit at a time.
- **Plant The Bomb stops respawns once the bomb is armed.** Whoever is out then stays out, and the round is played out
  by whoever is left.
- **Bots** respawn on the same rules and pick their own spawn. With respawns more of the defending bots go to pull a
  flag down, and they don't call how many of you are left, since those hit come back. In Plant The Bomb on **Subway** no
  more than three defenders go for a bomb being planted while the rest hold their posts, each goes after an attacker
  only close to its own post, and one coming back takes the post the fewest of its team are holding, so the defenders
  stay spread over both sites.
- **A round won while you wait** counts as won with you, for your XP and the round table, which lists anyone back in
  play by the round's end as still in.

Each field's forward spawns: **Depot** Upper mid and Huts (west), A short and B alley (east); **Woodland** Pine slope
and Road west (west camp), Fort gate and Back track (east camp); **Subway** Concourse and Lift landing (west), East
passage, South train east and North tunnel (east).

## Skirmish and Custom

Under the modes, the **Rules** section picks the rules:

- **Skirmish** is the standard match, shown as chips on the Match card. A map may run longer rounds (the Round
  column on [Maps](Maps)); a Custom match plays its own round time on any map.
- **Custom** lets you set every switch yourself. Your Custom setup is saved for next time.

<!-- wiki:rules -->

Custom matches never go into your records, and they pay XP at no more than the Custom multiplier
([Levels and Unlocks](Levels-and-Unlocks#earning-xp)). The team size offers only the sizes the picked map plays:
5v5 to 8v8 on every field (6v6 is Skirmish's).

## Practice

Practice has no bots, no score and no XP, just targets and a timed challenge. It is the
[Practice Range](Practice-Range)'s only mode, and every field hosts it too, with targets where the other team would play
([Practice on a field](Practice-Range#practice-on-a-field)). While Practice is picked the Match screen shows Team, Bots
and Rules as NOT USED, and keeps your picks for your next match.

## Round flow

1. Two short whistle blasts start the round, with a banner naming the round (and in Attack / Defend, whether you
   attack or defend).
2. When a round ends, one long blast sounds and a banner says **WON**, **LOST** or **DRAW** from your side, then the
   round's table slides in with everyone's hits, BBs fired and time in play. Click to start the next round sooner.
3. Several long blasts end the match. After the last round's table, the match summary shows the result, everyone's
   numbers, your XP and records ([HUD and Minimap](HUD-and-Minimap#the-match-summary)).
4. The next match starts <!-- wiki:config play_tuning.rematch_delay --> seconds after the summary appears, or at once when you click. That click never fires a
   shot.

The pause menu (Esc) shows the map, mode and round, the match's seed, and has **Quit match** to leave: you land on the Match page, ready to play again.
