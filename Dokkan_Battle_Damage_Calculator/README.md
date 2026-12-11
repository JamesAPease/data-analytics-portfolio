# Dokkan Battle Damage Calculator

A survival calculator for *Dragon Ball Z Dokkan Battle* that models whether a unit survives an enemy super attack. I built it because the in-game stat screens don't show the math.

## What It Models

- Enemy attack that stacks with each action, plus flat attack boosts
- Super-attack DEF boosts, guard, and damage reduction
- Critical hits, which ignore guard and DEF
- Enemy HP and DEF debuffs

## Damage Model

```
Enemy super  = (base + base * actions * stack_rate) * (1 + attack_boost)
Unit DEF     = SOT DEF * (1 + supers * boost_per_super) * (1 - DEF debuff)
Normal hit   = max(0, super * (1 - DR) * guard - DEF), guard = 0.5 or 1.0
Critical hit = max(0, super * (1 - DR))
```

## Features

- **Solves backward:** finds the minimum start-of-turn DEF a unit needs to survive a given hit
- **Scenario analysis:** compares normal hits, crits, and debuffed turns side by side
- **Breakpoint search:** finds the exact enemy action at which a stacking boss first breaks through a unit's defense

## Run It

```bash
python dokkan_calculator.py
```

No dependencies beyond the Python standard library (uses `dataclasses`).
