{ ... }:

{
  networking.computerName = "Aarons Air";
  networking.hostName = "aarons-air";
  networking.localHostName = "aarons-air";

  power.preventAutomaticSleepingOnPowerAdapter = true;
  power.wakeForNetworkAccess = "onPowerAdapter";
}
