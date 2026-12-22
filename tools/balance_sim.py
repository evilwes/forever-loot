#!/usr/bin/env python3
"""Balans-simulatie voor Forever Loot.

Bouwt de kernformules uit GameLogic.swift na en simuleert runs met een
simpele speler-AI (kite weg van vijanden, loopt naar drops). Doel:
- beginner overleeft eerste run ~3-6 minuten;
- oranje loot speciaal maar haalbaar in een goede run;
- elite elke 60s spannend, niet onmogelijk.

Gebruik: python3 balance_sim.py [--runs 200] [--variant naam]
Varianten staan in VARIANTS; 'huidig' = constanten zoals in GameLogic.swift.
"""
import argparse, math, random, statistics
from collections import Counter

# --- Constanten (spiegel van GameLogic.swift) ---
BASE = dict(
    player_hp=100.0, damage=12.0, fire_rate=2.0, move_speed=210.0,
    magnet=90.0, projectiles=1,
    spawn_interval0=1.6, spawn_interval_slope=0.012, spawn_interval_floor=0.35,
    batch_period=45.0,
    hp_growth_per_10s=1.06,
    speed_slope=0.002, speed_cap=1.6,
    elite_hp=900.0, elite_period=60.0,
    contact_scale=1.0,          # vermenigvuldiger op contact-DPS
    contact_cap_dps=None,       # plafond op totale contactschade/s (None = geen)
    loot_chance_scale=1.0,
    xp_scale=1.0,               # vermenigvuldiger op XP-waarden
    heal_on_levelup=0.0,        # HP terug bij level-up
    player_skill=1.0,           # AI-kwaliteit: reactiesnelheid/positionering
    late_hp_growth_per_min=1.0, # extra HP-groei per minuut na 5 minuten
    stat_caps=False,            # caps op vuursnelheid/snelheid/magneet
    batch_cap=999,
    attack="vuurbal",           # vuurbal | ketting | doorboring (klassen v1.1)
)

ENEMIES = {
    #          hp    speed  dps   xp  gold loot% radius
    "slijm":  (18,   62,    8,    1,  1,   0.03, 14),
    "skelet": (30,   88,    12,   2,  2,   0.05, 15),
    "ork":    (70,   55,    20,   4,  5,   0.10, 20),
    "elite":  (900,  48,    35,   40, 100, 1.00, 36),
}
RARITY_WEIGHTS = [("grijs",40,1.0),("wit",30,1.8),("groen",18,3.0),
                  ("blauw",8,5.0),("paars",3,8.0),("oranje",1,14.0)]
STAT_BASE = {"schade":2.0,"vuursnelheid":0.15,"snelheid":8.0,"maxHP":10.0,"magneet":15.0}

VARIANTS = {
    "huidig": {},
    # Zachtere HP-groei + contactschade-plafond: voorkomt instamelten
    # als 10 vijanden tegelijk contact maken.
    "zachter": dict(hp_growth_per_10s=1.045, contact_cap_dps=30.0),
    "zachter+elite": dict(hp_growth_per_10s=1.045, contact_cap_dps=30.0,
                          elite_hp=650.0),
    "zachter+elite+xp": dict(hp_growth_per_10s=1.045, contact_cap_dps=30.0,
                             elite_hp=650.0, xp_scale=1.3),
    "definitief": dict(hp_growth_per_10s=1.045, contact_cap_dps=30.0,
                       elite_hp=650.0, xp_scale=1.3, heal_on_levelup=10.0),
    "beginner": dict(hp_growth_per_10s=1.045, contact_cap_dps=30.0,
                     elite_hp=650.0, xp_scale=1.3, heal_on_levelup=10.0,
                     player_skill=0.75),
    "expert": dict(hp_growth_per_10s=1.045, contact_cap_dps=30.0,
                   elite_hp=650.0, xp_scale=1.3, heal_on_levelup=10.0,
                   player_skill=1.25),
    # Ronde 2: elite was een muur (900 HP x1,42 op 60s vs ~40 DPS).
    "ronde2": dict(hp_growth_per_10s=1.045, contact_cap_dps=28.0,
                   elite_hp=320.0, xp_scale=1.3, heal_on_levelup=10.0,
                   damage=14.0, spawn_interval_slope=0.006,
                   spawn_interval_floor=0.45, batch_period=60.0),
    "ronde2-beginner": dict(hp_growth_per_10s=1.045, contact_cap_dps=28.0,
                   elite_hp=320.0, xp_scale=1.3, heal_on_levelup=10.0,
                   damage=14.0, spawn_interval_slope=0.006,
                   spawn_interval_floor=0.45, batch_period=60.0,
                   player_skill=0.75),
    "ronde2-expert": dict(hp_growth_per_10s=1.045, contact_cap_dps=28.0,
                   elite_hp=320.0, xp_scale=1.3, heal_on_levelup=10.0,
                   damage=14.0, spawn_interval_slope=0.006,
                   spawn_interval_floor=0.45, batch_period=60.0,
                   player_skill=1.25),
    "ronde3": dict(hp_growth_per_10s=1.045, contact_cap_dps=28.0,
                   elite_hp=320.0, xp_scale=1.3, heal_on_levelup=10.0,
                   damage=14.0, spawn_interval_slope=0.006,
                   spawn_interval_floor=0.45, batch_period=60.0,
                   late_hp_growth_per_min=1.12, stat_caps=True),
    "ronde3-beginner": dict(hp_growth_per_10s=1.045, contact_cap_dps=28.0,
                   elite_hp=320.0, xp_scale=1.3, heal_on_levelup=10.0,
                   damage=14.0, spawn_interval_slope=0.006,
                   spawn_interval_floor=0.45, batch_period=60.0,
                   late_hp_growth_per_min=1.12, stat_caps=True,
                   player_skill=0.75),
    "definitief-2026-12-22": dict(hp_growth_per_10s=1.06, contact_cap_dps=34.0,
                   elite_hp=340.0, xp_scale=1.15, heal_on_levelup=5.0,
                   damage=14.0, spawn_interval0=1.7,
                   spawn_interval_slope=0.005,
                   spawn_interval_floor=0.75, batch_period=90.0, batch_cap=5,
                   late_hp_growth_per_min=1.14, stat_caps=True,
                   loot_chance_scale=0.7),
    "ronde6-beginner": dict(hp_growth_per_10s=1.06, contact_cap_dps=34.0,
                   elite_hp=340.0, xp_scale=1.15, heal_on_levelup=5.0,
                   damage=14.0, spawn_interval0=1.7,
                   spawn_interval_slope=0.005,
                   spawn_interval_floor=0.75, batch_period=90.0, batch_cap=5,
                   late_hp_growth_per_min=1.14, stat_caps=True,
                   loot_chance_scale=0.7, player_skill=0.75),
    "ronde5": dict(hp_growth_per_10s=1.06, contact_cap_dps=34.0,
                   elite_hp=450.0, xp_scale=1.15, heal_on_levelup=5.0,
                   damage=14.0, spawn_interval0=1.5,
                   spawn_interval_slope=0.004,
                   spawn_interval_floor=0.8, batch_period=90.0, batch_cap=5,
                   late_hp_growth_per_min=1.14, stat_caps=True,
                   loot_chance_scale=0.7),
    "ronde4": dict(hp_growth_per_10s=1.05, contact_cap_dps=28.0,
                   elite_hp=380.0, xp_scale=1.15, heal_on_levelup=8.0,
                   damage=14.0, spawn_interval0=1.5,
                   spawn_interval_slope=0.004,
                   spawn_interval_floor=0.8, batch_period=90.0, batch_cap=5,
                   late_hp_growth_per_min=1.10, stat_caps=True,
                   loot_chance_scale=0.7),
    "ronde4-beginner": dict(hp_growth_per_10s=1.05, contact_cap_dps=28.0,
                   elite_hp=380.0, xp_scale=1.15, heal_on_levelup=8.0,
                   damage=14.0, spawn_interval0=1.5,
                   spawn_interval_slope=0.004,
                   spawn_interval_floor=0.8, batch_period=90.0, batch_cap=5,
                   late_hp_growth_per_min=1.10, stat_caps=True,
                   loot_chance_scale=0.7, player_skill=0.75),
    "ronde4-expert": dict(hp_growth_per_10s=1.05, contact_cap_dps=28.0,
                   elite_hp=380.0, xp_scale=1.15, heal_on_levelup=8.0,
                   damage=14.0, spawn_interval0=1.5,
                   spawn_interval_slope=0.004,
                   spawn_interval_floor=0.8, batch_period=90.0, batch_cap=5,
                   late_hp_growth_per_min=1.10, stat_caps=True,
                   loot_chance_scale=0.7, player_skill=1.25),
    "ronde3-expert": dict(hp_growth_per_10s=1.045, contact_cap_dps=28.0,
                   elite_hp=320.0, xp_scale=1.3, heal_on_levelup=10.0,
                   damage=14.0, spawn_interval_slope=0.006,
                   spawn_interval_floor=0.45, batch_period=60.0,
                   late_hp_growth_per_min=1.12, stat_caps=True,
                   player_skill=1.25),
}

# Klassen (v1.1) bovenop de definitieve constanten van 2026-12-22.
_definitief = VARIANTS["definitief-2026-12-22"]
VARIANTS["klasse-ridder"] = dict(_definitief, attack="vuurbal")
VARIANTS["klasse-tovenaar"] = dict(
    _definitief, attack="ketting", player_hp=70.0, damage=19.0,
    fire_rate=0.95, move_speed=195.0, magnet=105.0)
VARIANTS["klasse-jager"] = dict(
    _definitief, attack="doorboring", player_hp=80.0, damage=7.5,
    fire_rate=2.55, move_speed=230.0, magnet=90.0)

ARENA_W, ARENA_H = 960.0, 640.0

def roll_rarity(rng, luck=0.0):
    roll = rng.random() * 100.0 * (1.0 - min(0.9, max(0.0, luck)))
    for name, weight, mult in reversed(RARITY_WEIGHTS):
        if roll < weight:
            return name, mult
        roll -= weight
    return "grijs", 1.0

def xp_needed(level):
    return 5 + (level - 1) * 4 + (level - 1) ** 2

def simulate(cfg, rng, max_time=900.0):
    dt = 0.1
    t = 0.0
    px, py = ARENA_W/2, ARENA_H/2
    hp = max_hp = cfg["player_hp"]
    damage, fire_rate = cfg["damage"], cfg["fire_rate"]
    speed, magnet, projectiles = cfg["move_speed"], cfg["magnet"], cfg["projectiles"]
    level, xp = 1, 0.0
    kills = gold = 0
    loot = Counter()
    enemies = []   # [x, y, hp, speed, kind]
    drops = []     # [x, y, kind, payload]  kind: xp/gold/loot
    spawn_timer, fire_timer, last_elite = 0.5, 0.0, 0.0
    elite_kills = 0
    level_at = {}
    skill = cfg["player_skill"]

    def apply_loot(mult):
        nonlocal damage, fire_rate, speed, max_hp, hp, magnet
        stat = rng.choice(list(STAT_BASE))
        bonus = STAT_BASE[stat] * mult
        if stat == "schade": damage += bonus
        elif stat == "vuursnelheid": fire_rate += bonus
        elif stat == "snelheid": speed += bonus
        elif stat == "maxHP": max_hp += bonus; hp = min(max_hp, hp + bonus)
        elif stat == "magneet": magnet += bonus
        if cfg["stat_caps"]:
            fire_rate = min(fire_rate, 8.0); speed = min(speed, 340.0)
            magnet = min(magnet, 320.0)

    def choose_upgrade():
        nonlocal damage, fire_rate, speed, max_hp, hp, magnet, projectiles
        # Heuristiek zoals een redelijke speler: vroeg projectiel/schade,
        # HP als het nodig is.
        options = rng.sample(
            ["schade","vuursnelheid","snelheid","maxHP","magneet","projectiel"], 3)
        if hp < 0.45 * max_hp and "maxHP" in options:
            pick = "maxHP"
        elif "projectiel" in options and projectiles < 4 and rng.random() < 0.8:
            pick = "projectiel"
        elif "schade" in options:
            pick = "schade"
        elif "vuursnelheid" in options:
            pick = "vuursnelheid"
        else:
            pick = options[0]
        if pick == "schade": damage *= 1.25
        elif pick == "vuursnelheid": fire_rate *= 1.20
        elif pick == "snelheid": speed *= 1.12
        elif pick == "maxHP": max_hp += 25; hp = min(max_hp, hp + 25)
        elif pick == "magneet": magnet += 60
        elif pick == "projectiel": projectiles += 1

    while t < max_time and hp > 0:
        t += dt
        for mark in (180, 300, 480):
            if t >= mark and mark not in level_at:
                level_at[mark] = level

        # --- spawnen ---
        spawn_timer -= dt
        if spawn_timer <= 0:
            spawn_timer = max(cfg["spawn_interval_floor"],
                              cfg["spawn_interval0"] - t * cfg["spawn_interval_slope"])
            batch = min(cfg["batch_cap"], 1 + int(t / cfg["batch_period"]))
            ork_ch = min(0.30, max(0.0, (t - 60) / 600))
            skel_ch = min(0.45, 0.15 + t / 400)
            for _ in range(batch):
                if len(enemies) >= 220: break
                r = rng.random()
                kind = "ork" if r < ork_ch else ("skelet" if r < ork_ch + skel_ch else "slijm")
                edge = rng.randrange(4)
                if edge == 0: x, y = rng.random()*ARENA_W, ARENA_H + 30
                elif edge == 1: x, y = rng.random()*ARENA_W, -30
                elif edge == 2: x, y = -30, rng.random()*ARENA_H
                else: x, y = ARENA_W + 30, rng.random()*ARENA_H
                base = ENEMIES[kind]
                hp_e = base[0] * cfg["hp_growth_per_10s"] ** (t / 10) * cfg["late_hp_growth_per_min"] ** (max(0.0, t-300)/60)
                sp_e = base[1] * min(cfg["speed_cap"], 1 + t * cfg["speed_slope"])
                enemies.append([x, y, hp_e, sp_e, kind])
        if t >= cfg["elite_period"] and t - last_elite >= cfg["elite_period"]:
            last_elite = t
            base = ENEMIES["elite"]
            hp_e = cfg["elite_hp"] * cfg["hp_growth_per_10s"] ** (t / 10) * cfg["late_hp_growth_per_min"] ** (max(0.0, t-300)/60)
            sp_e = base[1] * min(cfg["speed_cap"], 1 + t * cfg["speed_slope"])
            enemies.append([rng.random()*ARENA_W, ARENA_H + 30, hp_e, sp_e, "elite"])

        # --- speler-AI: kite + drops pakken + naar midden ---
        vx = vy = 0.0
        for e in enemies:
            dx, dy = px - e[0], py - e[1]
            d = max(1.0, math.hypot(dx, dy))
            if d < 260:
                w = (260 - d) / 260
                w *= w * (2.2 if e[4] == "elite" else 1.0)
                vx += dx / d * w; vy += dy / d * w
        # dichtstbijzijnde drop aantrekkelijk als het veilig is
        nearest_drop, nd = None, 1e9
        for dr in drops:
            d = math.hypot(px - dr[0], py - dr[1])
            if d < nd: nd, nearest_drop = d, dr
        danger = min((math.hypot(px-e[0], py-e[1]) for e in enemies), default=999)
        if nearest_drop is not None and danger > 110:
            dx, dy = nearest_drop[0]-px, nearest_drop[1]-py
            d = max(1.0, math.hypot(dx, dy))
            vx += dx/d * 0.55; vy += dy/d * 0.55
        vx += (ARENA_W/2 - px) / ARENA_W * 0.35
        vy += (ARENA_H/2 - py) / ARENA_H * 0.35
        # beginners maken fouten: ruis op de richting
        noise = (1.0 - skill) * 0.9
        vx += rng.gauss(0, noise); vy += rng.gauss(0, noise)
        norm = math.hypot(vx, vy)
        if norm > 0.05:
            step = speed * min(1.0, skill + 0.15) * dt
            px += vx/norm * step; py += vy/norm * step
            px = max(24, min(ARENA_W-24, px)); py = max(36, min(ARENA_H-70, py))

        # --- vuren: hitscan-benadering op dichtstbijzijnde vijanden ---
        fire_timer -= dt
        if fire_timer <= 0 and enemies:
            fire_timer = 1.0 / fire_rate
            targets = sorted(enemies, key=lambda e: math.hypot(px-e[0], py-e[1]))
            attack = cfg["attack"]
            if attack == "ketting":
                # Tovenaar: hitscan-ketting, sprongen naar vijanden
                # binnen 190px van de vorige, schade 100/30/15%.
                hit_ids = set()
                for _ in range(projectiles):
                    starts = [e for e in targets if id(e) not in hit_ids and e[2] > 0
                              and math.hypot(px-e[0], py-e[1]) < 380]
                    if not starts: break
                    current = starts[0]
                    for mult in (1.0, 0.3, 0.15):
                        current[2] -= damage * mult
                        hit_ids.add(id(current))
                        near = [e for e in enemies if e[2] > 0
                                and id(e) not in hit_ids
                                and math.hypot(current[0]-e[0], current[1]-e[1]) < 150]
                        if not near: break
                        current = min(near, key=lambda e: math.hypot(
                            current[0]-e[0], current[1]-e[1]))
            elif attack == "doorboring":
                # Jager: pijl raakt tot 3 vijanden ongeveer in de
                # vuurlijn (hier: de 3 dichtstbijzijnde in die richting
                # benaderd als dichtstbijzijnde vijanden), 100/35/15%.
                for i in range(projectiles):
                    if not targets: break
                    # waaier: extra pijlen mikken iets anders
                    pool = targets[i:] if i < len(targets) else targets
                    for j, mult in enumerate((1.0, 0.35, 0.15)):
                        if j >= len(pool): break
                        tgt = pool[j]
                        d = math.hypot(px-tgt[0], py-tgt[1])
                        hit_p = 0.95 if d < 420 else max(0.25, 0.95 - (d-420)/600)
                        # doorboring raakt in de praktijk niet altijd 3
                        if j > 0: hit_p *= 0.35
                        if rng.random() < hit_p:
                            tgt[2] -= damage * mult
            else:
                for i in range(projectiles):
                    if not targets: break
                    # extra projectielen waaieren uit: raken vaker een andere
                    # vijand, maar missen ook vaker als er weinig vijanden zijn
                    idx = min(i, len(targets)-1) if rng.random() < 0.75 else 0
                    tgt = targets[idx]
                    d = math.hypot(px-tgt[0], py-tgt[1])
                    hit_p = 0.95 if d < 420 else max(0.25, 0.95 - (d-420)/600)
                    if rng.random() < hit_p:
                        tgt[2] -= damage

        # --- vijanden bewegen + contactschade ---
        contact_dps = 0.0
        alive = []
        for e in enemies:
            if e[2] <= 0:
                kills += 1
                kind = e[4]
                if kind == "elite": elite_kills += 1
                base = ENEMIES[kind]
                drops.append([e[0], e[1], "xp", base[3] * cfg["xp_scale"]])
                if rng.random() < 0.6 or kind == "elite":
                    drops.append([e[0], e[1], "gold", base[4]])
                if rng.random() < base[5] * cfg["loot_chance_scale"]:
                    name, mult = roll_rarity(rng, luck=0.7 if kind == "elite" else 0.0)
                    drops.append([e[0], e[1], "loot", (name, mult)])
                continue
            dx, dy = px - e[0], py - e[1]
            d = max(1.0, math.hypot(dx, dy))
            radius = ENEMIES[e[4]][6]
            if d > radius + 12:
                e[0] += dx/d * e[3] * dt; e[1] += dy/d * e[3] * dt
            else:
                contact_dps += ENEMIES[e[4]][2] * cfg["contact_scale"]
            alive.append(e)
        enemies = alive
        if cfg["contact_cap_dps"] is not None:
            contact_dps = min(contact_dps, cfg["contact_cap_dps"])
        hp -= contact_dps * dt

        # --- drops: magneet + oppakken ---
        remaining = []
        for dr in drops:
            d = math.hypot(px-dr[0], py-dr[1])
            if d < magnet:
                pull = min(420*dt, d)
                if d > 1:
                    dr[0] += (px-dr[0])/d*pull; dr[1] += (py-dr[1])/d*pull
                d = math.hypot(px-dr[0], py-dr[1])
            if d < 26:
                if dr[2] == "xp":
                    xp += dr[3]
                    while xp >= xp_needed(level):
                        xp -= xp_needed(level); level += 1
                        hp = min(max_hp, hp + cfg["heal_on_levelup"])
                        choose_upgrade()
                elif dr[2] == "gold":
                    gold += dr[3]
                else:
                    name, mult = dr[3]
                    loot[name] += 1
                    apply_loot(mult)
            else:
                remaining.append(dr)
        drops = remaining

    for mark in (180, 300, 480):
        level_at.setdefault(mark, level if t >= mark else None)
    return dict(time=t, level=level, kills=kills, gold=gold, loot=loot,
                elite_kills=elite_kills, level_at=level_at,
                survived=t >= max_time)

def run_variant(name, runs, seed=1):
    cfg = dict(BASE); cfg.update(VARIANTS[name])
    results = [simulate(cfg, random.Random(seed + i)) for i in range(runs)]
    times = sorted(r["time"] for r in results)
    def pct(p): return times[min(runs-1, int(p * runs))]
    loot_tot = Counter()
    for r in results: loot_tot.update(r["loot"])
    orange_runs = sum(1 for r in results if r["loot"]["oranje"] > 0)
    print(f"\n=== variant '{name}' ({runs} runs) ===")
    print(f"overleving: mediaan {statistics.median(times)/60:.1f} min | "
          f"p25 {pct(0.25)/60:.1f} | p75 {pct(0.75)/60:.1f} | p90 {pct(0.90)/60:.1f} | "
          f"max {times[-1]/60:.1f} min | 15min gehaald: {sum(r['survived'] for r in results)}")
    for mark in (180, 300, 480):
        lv = [r["level_at"][mark] for r in results if r["level_at"][mark] is not None]
        if lv:
            print(f"level na {mark//60} min: mediaan {statistics.median(lv):.0f} "
                  f"(bereikt door {len(lv)}/{runs})")
    print(f"kills mediaan {statistics.median(r['kills'] for r in results):.0f} | "
          f"goud mediaan {statistics.median(r['gold'] for r in results):.0f} | "
          f"elite-kills mediaan {statistics.median(r['elite_kills'] for r in results):.0f}")
    per_run = {k: loot_tot[k]/runs for k in
               ["grijs","wit","groen","blauw","paars","oranje"]}
    print(f"loot-items totaal mediaan {statistics.median(sum(r['loot'].values()) for r in results):.0f} per run")
    print("loot per run (gemiddelde): " + " ".join(f"{k} {v:.2f}" for k, v in per_run.items())
          + f" | runs met oranje: {orange_runs}/{runs} ({orange_runs/runs*100:.0f}%)")
    return results

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--runs", type=int, default=200)
    ap.add_argument("--variant", default=None, help="één variant; standaard: allemaal")
    args = ap.parse_args()
    names = [args.variant] if args.variant else list(VARIANTS)
    for n in names:
        run_variant(n, args.runs)
