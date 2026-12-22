#include <amxmodx>
#include <resemiclip>

public plugin_init()
{
    register_plugin("Semiclip rule test", "1.0", "ReSemiclip");
}

public resemiclip_rule(first, second)
{
    if (first != 1 || second != 2)
        return RESEMICLIP_RULE_INHERIT;

#if defined TEST_SOLID
    return RESEMICLIP_RULE_SOLID;
#else
    return RESEMICLIP_RULE_IGNORE;
#endif
}
