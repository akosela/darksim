class DestroyOnSpawn extends SqRootScript
{
  function OnBeginScript()
  {
    print("DestroyOnSpawn: destroy object");
    Object.Destroy(self);
  }
}

class ResetStats extends SqRootScript
{
  function OnBeginScript()
  {
    print("ResetStats: reset stats");
    Property.Set("Player", "BaseStatsDesc", "STR", 1);
    Property.Set("Player", "BaseStatsDesc", "END", 1);
    Property.Set("Player", "BaseStatsDesc", "PSI", 1);
    Property.Set("Player", "BaseStatsDesc", "AGI", 1);
    Property.Set("Player", "BaseStatsDesc", "CYB", 1);

    Property.Set("Player", "BaseWeaponDesc", "Conventional", 6);
    Property.Set("Player", "BaseWeaponDesc", "Energy", 6);
    Property.Set("Player", "BaseWeaponDesc", "Heavy", 6);
    Property.Set("Player", "BaseWeaponDesc", "Annelid", 6);

    Property.Set("Player", "BaseTechDesc", "Hack", 6);
    Property.Set("Player", "BaseTechDesc", "Repair", 6);
    Property.Set("Player", "BaseTechDesc", "Modify", 6);
    Property.Set("Player", "BaseTechDesc", "Maintain", 6);
    Property.Set("Player", "BaseTechDesc", "Research", 6);

    Property.SetSimple("Player", "PsiPowerDesc", 0);
    Property.SetSimple("Player", "PsiPower2Desc", 0);

    ShockGame.RecalcStats("Player");
    ReportStats();
  }

  function ReportStats()
  {
    local text = format("HP: %d / %d",
      Property.Get("Player", "HitPoints"),
      Property.Get("Player", "MAX_HP"));

    foreach (stat in ["STR", "END", "PSI", "AGI", "CYB"])
    {
      text += format("  %s: %d", stat,
        Property.Get("Player", "BaseStatsDesc", stat));
    }

    print(text + "\n");
    ShockGame.AddText(text, "Player");
  }
}

class DarkSimDamage extends SqRootScript
{
  function Describe(id)
  {
    if (id == 0 || !Object.Exists(id))
      return format("unknown (%d)", id);

    if (id == Object.Named("Player"))
      return format("Player (%d)", id);

    local name = Object.GetName(id);
    if (!name)
      name = ShockGame.GetArchetypeName(id);
    if (!name)
      name = "object";

    return format("%s (%d)", name, id);
  }

  function OnDamage()
  {
    local hit = message();
    if (hit.damage <= 0)
      return;

    local player = Object.Named("Player");
    local direction = "event";
    if (self == player)
      direction = "received";
    else if (player != 0 && hit.culprit == player)
      direction = "inflicted";

    print(format("Damage: %s  Amount: %d  From: %s  To: %s  Kind: %d\n",
      direction, hit.damage, Describe(hit.culprit), Describe(self), hit.kind));
  }
}
