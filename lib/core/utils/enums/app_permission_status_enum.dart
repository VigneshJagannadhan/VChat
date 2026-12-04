enum AppPermissionStatus {
  granted, // go ahead
  denied, // said no, but we can ask again (Android, first denial)
  blocked, // can't ask anymore - only Settings can fix it
  restricted, // blocked by parental controls / device management - user can't fix it
}
