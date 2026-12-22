# ReSemiclip

## Combining rules from multiple AMXX plugins

Implement `public resemiclip_rule(first, second)` in any number of plugins.
The player IDs are ordered from low to high. Use the constants in
`resemiclip.inc` to return a decision for this pair.

| Return value | Result |
| --- | --- |
| `RESEMICLIP_RULE_INHERIT` | Leave the decision to other plugins and the existing module logic. |
| `RESEMICLIP_RULE_IGNORE` | Let the players pass through each other. |
| `RESEMICLIP_RULE_SOLID` | Let the players collide and stand on each other. |

All listeners run. Invalid return values are ignored individually.
Solid wins over ignore, and either explicit decision
overrides the built-in rules, crouch handling and any legacy masks for this
pair. An explicit decision clears any previous crouch boost for both players.
The forward does not change the stored masks or take ownership of them.
Existing behavior applies if all listeners inherit. The forward runs only
while the module processes movement. It does not enable a disabled module
or extend a timed semiclip session.

For example, a plugin can keep its own membership flags updated on zone entry,
exit, death and disconnect. Defer collisions for any players who spawned
overlapping until they separate.

```pawn
#include <resemiclip>

new bool:inZone[33];

public resemiclip_rule(first, second)
{
    if (inZone[first] && inZone[second])
        return RESEMICLIP_RULE_SOLID;
    return RESEMICLIP_RULE_INHERIT;
}
```

This is a movement callback. Avoid I/O, moving entities and nested movement
calls. Rules may run multiple times per frame.

## Smoke test

Compile `tests/rule.sma` twice, once normally and once with `TEST_SOLID=1`.
Use a running ReSemiclip server with two teammates in slots 1 and 2, crouch
support off and no time limit. Change the map between runs.

1. With neither test plugin loaded, verify the existing mask or team behavior.
2. With the ignore plugin only, verify the players can pass through each other
   even when a legacy mask controller sets both masks to zero.
3. With both plugins loaded, verify player 2 can stand on player 1 even when
   a legacy controller sets both masks to all bits. Swap plugin order and repeat.
4. Check that the controller still reads its original masks. With a third
   player, verify that pairs including slot 3 keep the existing behavior.
5. Compile another copy with `TEST_INVALID=1` (returns 3). Load it before
   and after the valid rules. Repeat steps 2 and 3 with identical results.
6. Load only a copy built with `TEST_SWITCH=1`. Enable built-in crouch
   support and start a crouch boost. Release the lower player's duck button,
   set `test_semiclip_rule 1` and let the players separate. Return to
   `test_semiclip_rule 0` and verify that the upper player can fall through
   the standing teammate. Repeat with `2` instead of `1`. In this case the
   players stay stacked until the override is released.
