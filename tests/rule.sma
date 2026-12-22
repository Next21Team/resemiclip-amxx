#include <amxmodx>
#include <resemiclip>

#if defined TEST_SWITCH
new ruleCvar;
#endif

public plugin_init()
{
    register_plugin("Semiclip rule test", "1.0", "ReSemiclip");
#if defined TEST_SWITCH
    ruleCvar = register_cvar("test_semiclip_rule", "0");
#endif
}

public resemiclip_rule(first, second)
{
    if (first != 1 || second != 2)
        return RESEMICLIP_RULE_INHERIT;

#if defined TEST_SWITCH
    return get_pcvar_num(ruleCvar);
#elseif defined TEST_INVALID
    return 3;
#elseif defined TEST_SOLID
    return RESEMICLIP_RULE_SOLID;
#else
    return RESEMICLIP_RULE_IGNORE;
#endif
}
