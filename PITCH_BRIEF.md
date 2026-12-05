# Bubble vs Trouble

GDG Hackathon game brief and presentation guide

> What if your friend controlled the bubbles you were trying to dodge?

## Game overview

**Bubble vs Trouble** is a fast, local two-player arcade duel built in Godot 4.7. The hackathon theme is to reinvent a nostalgic game. We took the bouncing bubbles and upward harpoon of the arcade classic *Bubble Trouble* and turned them into two roles on a shared keyboard. Trouble fights from the floor. Bubble rides a unicycle along the ceiling and aims the attacks. Both players start with ten health. The first knockout ends the round.

The split arena makes the rivalry readable at a glance. Trouble decides when to dash, shoot at Bubble, or pop a dangerous bubble. Bubble watches a sweeping aim indicator and times shots to control the floor. Harpooning a large bubble can split it into smaller hazards, so a shot changes the next dodge. Bubble can also launch an ice ball that leaves a slowing patch for Trouble. Heal and shield pickups give players reasons to move through danger.

| Player | Role | Controls |
| --- | --- | --- |
| **Trouble · Player 1** | Floor fighter. Dodges, dashes, and fires a harpoon upward. | **A / D** move, **W** shoot, **S** dash |
| **Bubble · Player 2** | Ceiling rider. Times downward shots and uses ice to disrupt Trouble’s movement. | **Left / Right** move, **Down** launch a bubble, **Up** launch an ice ball |

Open `project.godot` in Godot 4.7 and press **F5**. Play on one keyboard with two people for the demo.

## What gives the game its personality

- **A fight with a beginning and an ending.** The logo slams in from the camera. The arena uses the same entrance for **FIGHT!** and plays the wall slap once the title lands and settles. The title holds for a second and makes a bouncy exit left. Both players unlock as the exit begins. Knockouts have character animations, a short winner reveal, and a results screen with match duration and a rematch button.
- **A cartoon rivalry.** The portraits, sprite sheets, castle arena, unicycle, expressive reactions, and oversized title lettering are built around Bubble and Trouble. The Clown is an optional look for Trouble. His menu pose juggles red balls, his victory portrait smirks and honks at Bubble, and his defeat portrait kneels beside a deflated ball. He also has his own gameplay sprites and knockout animation. His portraits occupy Trouble’s left slot.
- **Funk throughout the match flow.** The original score has a clavinet-led menu groove, an energetic breakbeat arena track, and a clap-driven results shuffle. There are separate victory stings for Bubble and Trouble, sound effects for gameplay, and independent Music and Sound Effects settings.
- **Cosmetic customization.** The Looks shop lets players equip available skins. Clown is included and is the simplest way to show customization live. Ember Imp has a prototype purchase flow through a local Payten backend. Show checkout only if the team has rehearsed it with the service running and wants it in the pitch.

## What changed during development

The early project README describes an endless-survival concept. The current build evolved into the asymmetric two-player duel described here. The visible fighting experience and presentation have both been iterated in this chat. We added a separate ice attack, polished the round’s start and finish, produced a three-part funk soundtrack, and revised the Clown artwork to match the simpler outlines and flat colors of the base game. Those are good examples of decisions that served the final experience. The deck should spend its time on player roles, the match, and the visual payoff.

## Suggested pitch deck

Use this as a six-slide outline for a three-minute pitch. Replace the timing if the event has a different limit. Use actual in-game screenshots or recorded clips where indicated.

| Slide | Main point | Visual | Time |
| --- | --- | --- | --- |
| **1. Bubble vs Trouble** | Ask the opening question and name the game. | Logo slam or a title card with both characters | 0:00–0:15 |
| **2. The arcade mechanic, reinvented** | The bouncing hazard is now somebody else’s attack. Explain the floor and ceiling roles. | One arena screenshot with the two roles labeled | 0:15–0:40 |
| **3. One arena, two strategies** | Bubble controls space with shots and ice. Trouble trades dodges and dashes for opportunities to fire up. | A short clip of an aimed shot, a dodge, and a harpoon response | 0:40–1:10 |
| **4. Live round** | Let judges see the rhythm of exchanging attacks and one decisive finish. | The game, with two players ready | 1:10–2:10 |
| **5. Character and polish** | Show the Clown’s nose-honk win pose and one other visual or audio detail. Mention the shop briefly if it matters to the judging criteria. | Results screen and a Clown portrait or quick equipped-skin clip | 2:10–2:40 |
| **6. Close** | “We turned a familiar arcade hazard into a rivalry you can play with a friend.” Invite the judges to play. | Both characters in the arena with the team name | 2:40–3:00 |

## Live demo run of show

1. Equip **Clown** in **Looks → Devils** before presenting if you want the custom win portrait in the final shot.
2. Start from the main menu. Give the **FIGHT!** entrance and slap a beat before narrating.
3. Have Bubble aim and launch a normal bubble. Have Trouble dash past it and fire upward. If the round gives you time, show the ice ball and its slowing patch.
4. Rehearse a short finish with Trouble winning if you want the honking portrait. Let the knockout and result finish before pointing out **Rematch**.
5. Keep a short screen recording ready for a strict time slot or if a live round runs long.

## Prompt to send to Claude

Use this brief to draft a six-slide GDG Hackathon pitch for *Bubble vs Trouble*. The audience is hackathon judges who are seeing the game for the first time. Write the exact headline and up to two short lines of copy for each slide, then write natural speaker notes, visual directions, and demo cues. Assume a three-minute slot including a one-minute demo. Open with “What if your friend controlled the bubbles you were trying to dodge?” Explain the floor-versus-ceiling split early and let the demo carry the feature claims. Treat the shop and payments as optional supporting material. Use placeholders for the team name, presenter names, submission link, and any required judging criteria. Mark any details that need team confirmation. Stay within the mechanics and implementation described here.
