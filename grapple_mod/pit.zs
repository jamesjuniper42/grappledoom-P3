// GRAPPLE7 "Imp Pit": a closed square room with a rocket launcher in it. When a player picks the
// launcher up, the walls (the ring sector tagged WALL_TAG) rise and 80 imps are revealed.
// When every monster on the map is dead the exit door (tag 10) opens.
// A pink imp: an ordinary Imp with a pink tint. Killing one always triggers kill slow motion
// (see WeaponWheel.WorldThingDied).
class PinkImp : DoomImp
{
	Default
	{
		Translation "0:255=%[0,0,0]:[2.0,0.9,1.5]";
		Tag "Pink Imp";
	}
}

class ImpPitDirector : Actor
{
	const WALL_TAG = 7;
	const EXIT_TAG = 10;

	bool opened;
	bool cleared;

	Default
	{
		+NOINTERACTION
	}

	States
	{
	Spawn:
		TNT1 A -1;
		Stop;
	}

	void Announce(String msg)
	{
		for (int i = 0; i < MAXPLAYERS; i++)
		{
			if (playeringame[i] && players[i].mo) players[i].mo.A_PrintBold(msg, 4.0);
		}
	}

	bool AnyoneHasLauncher()
	{
		for (int i = 0; i < MAXPLAYERS; i++)
		{
			if (playeringame[i] && players[i].mo && players[i].mo.health > 0
				&& players[i].mo.FindInventory("RocketLauncher")) return true;
		}
		return false;
	}

	override void Tick()
	{
		if (isFrozen() || cleared) return;
		if (!opened)
		{
			if (!AnyoneHasLauncher()) return;
			opened = true;
			Announce("THE WALLS ARE RISING...");
			level.ExecuteSpecial(11, null, null, false, WALL_TAG, 16);      // Door_Open
			return;
		}
		if (level.killed_monsters >= level.total_monsters)
		{
			cleared = true;
			Announce("The pit is clear. The exit door is open.");
			level.ExecuteSpecial(11, null, null, false, EXIT_TAG, 16);      // Door_Open
		}
	}
}
