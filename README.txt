Welcome to GrappleDoom. This is a Doom mod that relies on grapple-hook based
movement. Indeed, the only way to move is with a grappling hook. Right click
to fire the grappling hook, if you hit a wall or ceiling you will pull yourself
to it, and if you hit the floor you will slide along it. You can also use the
mouse wheel to switch weapons (or press the number keys on the keyboard, though
the mod still works without a keyboard) This mod also features a few new enemies
(such as a flying enemy that shoot clusters of explosives, a pair of imps driving
a car, and the worm) as well as a slow motion mechanic, and it includes four 
short levels to explore theses mechanics. 

There is a multiplayer option, though it hasn't been tested very much. There is
also supposed to be an enemy called the 'leaping mancubus' though that one didn't
work very well, it still shoots at the player but doesn't move the way I wanted so
I don't include it in many levels. 

The project is fairly proof-of-concept so far, it's got a good feel to it and 
some fun features, but it just needs more stuff to be finished, more enemies
and weapons, and more polished level design. Because the mod revolves around
a completely new movement mechanic, pretty much the entire game needs to be
redesigned from the ground up to accommodate this mechanic. Which is more than
what a full-time student can accomplish in a few weeks. 

This mod was coded entirely with claude. I pretty much just tested and requested 
changes. This mod uses assets from Freedoom and uses the GZDoom engine.



You do NOT need Doom 2. This package includes Freedoom: Phase 2
(freedoom2.wad), a free replacement for the Doom 2 IWAD. See COPYING.txt
and CREDITS.txt for its license and credits.

This package also includes GZDoom.


SETUP
1. Run the game through run_game
   alternatively, in the command line, run: ./gzdoom.exe -iwad freedoom2.wad -file GrappleMod.pk3
2. If right click does nothing: open the console with ~ and type
        bind mouse2 +altattack

MAPS
GRAPPLE1  small test yard (run_grapple.bat).
GRAPPLE2  the speedway (run_speedway.bat): a huge four-lane loop under open sky with
          traffic. Two lanes drive each way. Shoot cars to make them swerve and blow up.
          Hook a car head-on and you get launched and hurt; hit one from behind and you
          take on its speed. Or in the console: map GRAPPLE2

CLUSTER DEMON  a fast cacodemon variant (placed in both maps). Flies at 3x run speed, slows
          to 0.5x within 20 m, fires twice as often. Its shot explodes like a rocket, then
          throws three gravity-affected bomblets that each explode on impact.

INVINCIBILITY  open the console (~) and type 'invincible' or 'god' to toggle it on and off.

SKID CANNON  the starting weapon (replaces the pistol). Fires plasma-style bolts at the
          plasma rifle's rate. A bolt that hits the floor slides along it in the direction it
          was fired until it hits a wall or an enemy.

RAM CAR  (speedway) a dark car with two imps on the roof that tries to run you over. It cannot
          turn well at speed, so dodge it and it swings out wide before the next run. It backs
          up when it hits a wall. Shoot the imps; the car itself is armored. Kill both and the
          car swerves off and explodes.

SPEEDWAY GOAL  grab the blue keycard in the middle of the infield (hook over the wall), then
          open the blue door of the exit room in the top-left corner outside the loop and press
          the exit switch inside.

GRAPPLE3  the town (run_town.bat): survive 5 waves. Reach each bright beacon tower in order
          (the on-screen message says where); enemies appear when you get there. Cacodemons and
          ram cars; enemies drop health and ammo. After wave 5 the exit door in the north-west
          corner opens.

GRAPPLE4  the city (run_city.bat): a walled 3x3-street grid with four building blocks and cars
          on every street. Waves start by themselves: wave 1 after 5 s, each next wave 3 s after
          the last enemy dies. After wave 5 the door in the west wall opens to the exit room.
          Hook the building walls near the top to get onto roofs.

START  run_game.bat opens the title screen; New Game starts in the tutorial (GRAPPLE5),
          then continues to the speedway and the yard.

GRAPPLE5  the tutorial (run_tutorial.bat): start in a pit, hook your way out, fight Imps behind
          pillars, take the shotgun from the hallway, beat a Cluster Demon, then cross a room
          of circling cars with one hostile Ram Car to reach the exit.

CO-OP (2-4 players)
  Host: run_host.bat 2 GRAPPLE5   (players, map).  Join: run_join.bat <host address>.
  The host needs UDP port 5029 open. Test on one PC: run both, join 127.0.0.1.
  Friendly fire (host console): ff_p1..ff_p4 list who each player can damage, e.g.
  ff_p1 123 / ff_p2 13 / ff_p3 2. Presets: ff_off (default), ff_all.
  Waves get bigger with more players. Any player reaching the exit ends the level for all.

HOOK, HOLD
  Hold right mouse after hooking a wall, ceiling or enemy to stay stuck there; release to let go.
  Hold it after hooking the floor to keep firing at the floor (0.3 s between shots).

CONTROLS
Mouse look to aim. Right click fires the grappling hook. That is the only way
to move. Left click shoots. Hooking a door or switch opens it. The hook
can latch onto enemies (you get pulled to them), ignores the sky, and
automatically climbs onto ledges up to about 3 m above where it hits.

TROUBLESHOOTING
- Run it from a normal Windows folder (for example C:\Games\GZDoom), not a
  WSL/Linux path like \\wsl.localhost\...
- From a WSL terminal you can also run:
    ./gzdoom.exe -iwad freedoom2.wad -file GrappleMod.pk3 +map GRAPPLE1

GRAPPLE7  the imp pit (run_pit.bat): you start in a closed square room with a rocket launcher (and
          rocket boxes). Pick up the launcher and the walls rise, revealing 90 imps plus 10 pink imps (killing a pink imp always triggers slow motion). Kill them all
          to open the west exit door. Order: tutorial -> imp pit -> worm arena -> speedway.

GRAPPLE6  the worm arena (run_worm.bat): a big octagonal room with plateaus. A 20-segment worm
          chases you at your own top speed but turns slowly, so dodge and let it loop back.
          Only its head hurts on contact; every segment shoots imp fireballs now and then.
          Kill it to open the west exit door. Order: tutorial -> imp pit -> worm arena -> speedway.

CO-OP REVIVE  a downed player stays down and a red X flashes over the body. A teammate who runs over
          the body revives them at 30% health (they come back without their pickups, as with any co-op
          respawn). Turn it off with the console command: revive_enabled false (host).

WEAPON WHEEL + SLOW MOTION (branch 8.0a)  scroll the mouse wheel to open a wheel of all weapons.
          Weapons you do not have are grayed out and skipped. Scroll to move, left click to pick
          (the click does not shoot). While the wheel is open the world runs at 30% speed (enemies,
          cars, projectiles) and so does your own movement; you cannot grapple while the wheel is
          open, but you can still aim with the mouse. Works in co-op too.

CHEAT  open the console (the ~ key) and type: skip   -- ends the current level and goes to the next one.
