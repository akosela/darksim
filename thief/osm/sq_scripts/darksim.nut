class DarkSimDamage extends SqRootScript
{
  function Describe(id)
  {
    if (id == 0 || !Object.Exists(id))
      return format("unknown (%d)", id);

    if (id == Object.Named("Player"))
      return format("Player (%d)", id);

    local name = Object.GetName(id);
    if ((!name || name == "") && GetAPIVersion() >= 8)
      name = Object.GetName(Object.Archetype(id));
    if (!name || name == "")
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
