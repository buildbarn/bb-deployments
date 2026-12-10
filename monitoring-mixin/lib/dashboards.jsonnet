local grafanaDashboards = (import '../mixin.libsonnet').grafanaDashboards;

{
  [dashboardName]: grafanaDashboards[dashboardName]
  for dashboardName in std.objectFields(grafanaDashboards)
}
