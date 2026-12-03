// ---------------------------------------------------------------------------
// Weapon wheel (branch 8.0a).
//
//  - Scrolling the mouse wheel opens a semi-transparent wheel with every weapon the mod
//    has. Weapons the player does not own are grayed out and are skipped when scrolling.
//  - While the wheel is open, scrolling moves the highlight through the owned weapons and
//    a left click selects the highlighted weapon and closes the wheel. The click does not
//    fire the weapon.
//  - While the wheel is open the WORLD runs at 30% speed; players are not slowed (so you can
//    still hook, shoot and aim at full speed). The engine does not let scripts change its
//    i_timescale CVar, so the slowdown is done with the level's time-freeze: the world is frozen
//    on 7 tics out of every 10 (Level.SetFrozen), and the player pawns are +NOTIMEFREEZE.
//    Actors with their own Tick() check isFrozen() at the top.
//
// The UI side (input, drawing, the time scale) lives in WeaponWheel; the weapon switch
// itself is a net event handled on the play side.
// ---------------------------------------------------------------------------
class WeaponWheel : EventHandler
{
	const SLOTS = 9;
	const SLOW_RUN = 3;          // the world runs on this many tics...
	const SLOW_PERIOD = 10;      // ...out of every this many (30%)
	const FADE_MS = 120;         // fade-in time

	ui bool isOpen;
	ui int selIdx;
	ui int openMs;
	ui Actor wheelPawn;          // the pawn that opened it: if it changes, the wheel closes
	ui Shape2D shp;
	int killSlow;                // play side: tics of kill slow motion left (real time)
	int slowMask;                // play side: bit per player that has the wheel open
	int slowPhase;
	bool slowWasOn;

	// The wheel's weapons, clockwise from the top.
	static clearscope String WheelName(int i)
	{
		switch (i)
		{
		case 0: return "Fist";
		case 1: return "Chainsaw";
		case 2: return "SkidCannon";
		case 3: return "Shotgun";
		case 4: return "SuperShotgun";
		case 5: return "Chaingun";
		case 6: return "RocketLauncher";
		case 7: return "PlasmaRifle";
		}
		return "BFG9000";
	}

	static clearscope class<Weapon> WheelClass(int i)
	{
		class<Weapon> c = WheelName(i);
		return c;
	}

	static ui bool Owned(int i)
	{
		Actor pm = players[consoleplayer].mo;
		class<Weapon> w = WheelClass(i);
		return pm && w && pm.FindInventory(w);
	}

	ui int CurrentIndex()
	{
		Weapon rw = players[consoleplayer].ReadyWeapon;
		if (rw)
		{
			for (int i = 0; i < SLOTS; i++)
			{
				if (rw.GetClass() == WheelClass(i)) return i;
			}
		}
		for (int i = 0; i < SLOTS; i++)
		{
			if (Owned(i)) return i;
		}
		return 0;
	}

	// Tell the play side to slow the world (or not) for this player.
	ui void SetSlow(bool on)
	{
		EventHandler.SendNetworkEvent("wheelslow", on ? 1 : 0);
	}

	ui void OpenWheel()
	{
		Actor pm = players[consoleplayer].mo;
		if (isOpen || !pm || pm.health <= 0) return;
		isOpen = true;
		wheelPawn = pm;
		selIdx = CurrentIndex();
		openMs = MSTime();
		SetSlow(true);
	}

	ui void CloseWheel()
	{
		if (!isOpen) return;
		isOpen = false;
		wheelPawn = null;
		SetSlow(false);
	}

	// Move the highlight to the next owned weapon in direction dir (+1 clockwise).
	ui void Step(int dir)
	{
		for (int k = 1; k <= SLOTS; k++)
		{
			int i = (selIdx + dir * k + SLOTS * 4) % SLOTS;
			if (Owned(i))
			{
				selIdx = i;
				return;
			}
		}
	}

	override bool InputProcess(InputEvent e)
	{
		if (e.Type != InputEvent.Type_KeyDown && e.Type != InputEvent.Type_KeyUp) return false;
		int k = e.KeyScan;
		bool wheel = (k == InputEvent.Key_MWheelUp || k == InputEvent.Key_MWheelDown);
		bool down = (e.Type == InputEvent.Type_KeyDown);

		if (!isOpen)
		{
			if (!wheel || !down || gamestate != GS_LEVEL || Menu.GetCurrentMenu()) return false;
			Actor pm = players[consoleplayer].mo;
			if (!pm || pm.health <= 0) return false;
			OpenWheel();
			Step(k == InputEvent.Key_MWheelUp ? -1 : 1);
			return true;
		}

		if (wheel)
		{
			if (down) Step(k == InputEvent.Key_MWheelUp ? -1 : 1);
			return true;
		}
		if (k == InputEvent.Key_Mouse1)
		{
			if (down)
			{
				EventHandler.SendNetworkEvent("wheelselect", selIdx);
				CloseWheel();
			}
			return true;           // never let the click fire a shot
		}
		return false;
	}

	override void UiTick()
	{
		if (!isOpen) return;
		Actor pm = players[consoleplayer].mo;
		if (gamestate != GS_LEVEL || !pm || pm != wheelPawn || pm.health <= 0 || Menu.GetCurrentMenu())
		{
			CloseWheel();
		}
	}

	// ---- play side ----
	override void NetworkProcess(ConsoleEvent e)
	{
		if (e.Name == "wheelslow")
		{
			if (e.Player < 0 || e.Player >= MAXPLAYERS) return;
			if (multiplayer) return;   // no slow motion in multiplayer: the wheel just opens
			if (e.Args[0] != 0) slowMask |= (1 << e.Player);
			else slowMask &= ~(1 << e.Player);
			return;
		}
		if (e.Name == "skiplevel")
		{
			Console.Printf("Level skipped (cheat).");
			level.ExitLevel(0, false);
			return;
		}
		if (e.Name != "wheelselect") return;
		int idx = e.Args[0];
		if (idx < 0 || idx >= SLOTS) return;
		Actor pm = players[e.Player].mo;
		class<Weapon> w = WheelClass(idx);
		if (!pm || pm.health <= 0 || !w || !pm.FindInventory(w)) return;
		pm.A_SelectWeapon(w);
	}

	// 30% world speed: the world runs on 3 tics of every 10 (spread out), and is frozen on the rest.
	const KILL_CHANCE = 5;       // percent per kill by a player
	const KILL_TICS = 70;        // 2 seconds of real time

	bool SlowOn()
	{
		return slowMask != 0 || killSlow > 0;
	}

	// The player behind a death: WorldThingDied only reliably fills e.Thing and e.Inflictor, and the
	// inflictor is often the missile or bullet puff, whose target is the shooter.
	bool KilledByPlayer(WorldEvent e)
	{
		Actor c[3];
		c[0] = e.DamageSource;
		c[1] = e.Inflictor;
		c[2] = e.Inflictor ? e.Inflictor.target : null;
		for (int i = 0; i < 3; i++)
		{
			if (c[i] && c[i].player) return true;
		}
		return false;
	}

	override void WorldThingDied(WorldEvent e)
	{
		if (multiplayer || !e.Thing || !e.Thing.bIsMonster) return;
		bool pink = e.Thing is "PinkImp";
		bool byPlayer = KilledByPlayer(e);
		bool hit = pink || (byPlayer && random(1, 100) <= KILL_CHANCE);
		CVar dbg = CVar.FindCVar('leap_debug');
		if (dbg && dbg.GetBool())
			Console.Printf("Kill slow-mo: %s died, by player %d, inflictor %s, slow %d",
				e.Thing.GetClassName(), byPlayer, e.Inflictor ? e.Inflictor.GetClassName() : 'none', hit);
		if (hit) killSlow = KILL_TICS;
	}

	const SLOW_PITCH = 0.5;      // sound pitch while slowed (1.0 = normal)

	// Sets the pitch of every sound currently playing on an actor (channels 0..7). Sounds that start
	// during slow motion are caught on the next tic. World sounds (doors, ambience) are not actors
	// and are not affected.
	void SetAllPitch(double pit)
	{
		ThinkerIterator it = ThinkerIterator.Create("Actor");
		Actor a;
		while (a = Actor(it.Next()))
		{
			for (int ch = 0; ch < 8; ch++)
			{
				if (a.IsActorPlayingSound(ch)) a.A_SoundPitch(ch, pit);
			}
		}
	}

	override void WorldTick()
	{
		if (killSlow > 0) killSlow--;
		if (!SlowOn())
		{
			if (slowWasOn)
			{
				slowWasOn = false;
				slowPhase = 0;
				Level.SetFrozen(false);
				SetAllPitch(1.0);
			}
			return;
		}
		slowWasOn = true;
		SetAllPitch(SLOW_PITCH);
		slowPhase = (slowPhase + 1) % SLOW_PERIOD;
		Level.SetFrozen(((slowPhase * SLOW_RUN) % SLOW_PERIOD) >= SLOW_RUN);
	}

	override void WorldUnloaded(WorldEvent e)
	{
		slowMask = 0;
		killSlow = 0;
		slowPhase = 0;
		slowWasOn = false;
	}

	// ---- drawing ----
	ui TextureID WheelIcon(class<Weapon> w)
	{
		TextureID none = TexMan.CheckForTexture("TNT1A0", TexMan.Type_Any);
		let def = GetDefaultByType(w);
		TextureID t;
		if (def.SpawnState && def.SpawnState.sprite != 0) t = def.SpawnState.GetSpriteTexture(0);
		if (!t.IsValid() || t == none)
		{
			State rs = def.FindState("Ready");
			if (rs) t = rs.GetSpriteTexture(0);
		}
		return t;
	}

	ui void WedgeShape(double cx, double cy, double a0, double a1, double r0, double r1)
	{
		if (!shp) shp = new("Shape2D");
		shp.Clear();
		int segs = 10;
		for (int j = 0; j <= segs; j++)
		{
			double a = a0 + (a1 - a0) * j / segs;
			shp.PushVertex((cx + cos(a) * r1, cy + sin(a) * r1));
			shp.PushCoord((0, 0));
			shp.PushVertex((cx + cos(a) * r0, cy + sin(a) * r0));
			shp.PushCoord((0, 0));
		}
		for (int j = 0; j < segs; j++)
		{
			int b = j * 2;
			shp.PushTriangle(b, b + 1, b + 2);
			shp.PushTriangle(b + 1, b + 3, b + 2);
		}
	}

	override void RenderOverlay(RenderEvent e)
	{
		if (!isOpen) return;

		double fade = clamp(double(MSTime() - openMs) / FADE_MS, 0.0, 1.0);
		int sw = Screen.GetWidth();
		int sh = Screen.GetHeight();
		double cx = sw * 0.5;
		double cy = sh * 0.5;
		double rOut = min(sw, sh) * 0.36;
		double rIn = rOut * 0.45;
		double span = 360.0 / SLOTS;

		// slow-motion tint over the whole screen
		Screen.Dim(Color(255, 20, 40, 70), 0.30 * fade, 0, 0, sw, sh);

		for (int i = 0; i < SLOTS; i++)
		{
			bool owned = Owned(i);
			bool sel = (i == selIdx);
			double mid = -90.0 + i * span;
			double a0 = mid - span * 0.5 + 1.2;
			double a1 = mid + span * 0.5 - 1.2;
			double extra = sel ? rOut * 0.07 : 0.0;

			WedgeShape(cx, cy, a0, a1, rIn, rOut + extra);
			if (sel) Screen.DrawShapeFill(Color(255, 255, 190, 60), 0.70 * fade, shp);
			else if (owned) Screen.DrawShapeFill(Color(255, 10, 20, 34), 0.60 * fade, shp);
			else Screen.DrawShapeFill(Color(255, 0, 0, 0), 0.35 * fade, shp);

			// icon at the middle of the wedge
			class<Weapon> w = WheelClass(i);
			TextureID t;
			if (w) t = WheelIcon(w);
			if (t.IsValid())
			{
				double rm = (rIn + rOut) * 0.5 + extra * 0.5;
				double ix = cx + cos(mid) * rm;
				double iy = cy + sin(mid) * rm;
				double box = (rOut - rIn) * 0.78;
				Vector2 sz = TexMan.GetScaledSize(t);
				if (sz.x > 0 && sz.y > 0)
				{
					double sc = min(box / sz.x, box / sz.y);
					Screen.DrawTexture(t, false, ix, iy,
						DTA_DestWidthF, sz.x * sc, DTA_DestHeightF, sz.y * sc,
						DTA_CenterOffset, true,
						DTA_Alpha, (owned ? 1.0 : 0.30) * fade,
						DTA_Desaturate, owned ? 0 : 255);
				}
			}
		}

		// name of the highlighted weapon in the middle
		class<Weapon> cw = WheelClass(selIdx);
		if (cw && Owned(selIdx))
		{
			String nm = GetDefaultByType(cw).GetTag();
			Font f = NewSmallFont;
			double tw = f.StringWidth(nm) * 2.0;
			double th = f.GetHeight() * 2.0;
			Screen.DrawText(f, Font.CR_GOLD, cx - tw * 0.5, cy - th * 0.5, nm,
				DTA_ScaleX, 2.0, DTA_ScaleY, 2.0, DTA_Alpha, fade);
		}
	}
}

