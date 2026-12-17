local simpledash = import 'simpledash.libsonnet';

{
  getCommonTemplates(side): [
    simpledash.template(
      name='grpc_service',
      query='label_values(grpc_code_grpc_method_grpc_service_kubernetes_service:grpc_%s_handled:irate1m, grpc_service)' % side,
      label='gRPC service name',
      selectionStyle=simpledash.selectMultiple,
    ),
    simpledash.template(
      name='grpc_method',
      query='label_values(grpc_code_grpc_method_grpc_service_kubernetes_service:grpc_%s_handled:irate1m, grpc_method)' % side,
      label='gRPC method name',
      selectionStyle=simpledash.selectMultiple,
    ),
    simpledash.template(
      name='grpc_code',
      query='label_values(grpc_code_grpc_method_grpc_service_kubernetes_service:grpc_%s_handled:irate1m, grpc_code)' % side,
      label='gRPC status code',
      selectionStyle=simpledash.selectMultiple,
    ),
    simpledash.template(
      name='kubernetes_service',
      query='label_values(grpc_code_grpc_method_grpc_service_kubernetes_service:grpc_%s_handled:irate1m, kubernetes_service)' % side,
      label='Kubernetes service name',
      selectionStyle=simpledash.selectMultiple,
    ),
  ],

  local getSimpleRow(title, unit, metric, clusterLabel) =
    simpledash.row(
      title=title,
      panels=[
        simpledash.graph(
          title='By gRPC method',
          width=1 / 2,
          stacking=simpledash.stackingEnabled,
          unit=unit,
          targets=[
            simpledash.graphTarget(
              expr='sum(%s{grpc_method=~"$grpc_method",grpc_service=~"$grpc_service",kubernetes_service=~"$kubernetes_service",%s="$cluster"}) by (grpc_service, grpc_method)' % [metric, clusterLabel],
              legendFormat='{{grpc_service}}.{{grpc_method}}',
            ),
          ],
        ),
        simpledash.graph(
          title='By Kubernetes service',
          width=1 / 2,
          stacking=simpledash.stackingEnabled,
          unit=unit,
          targets=[
            simpledash.graphTarget(
              expr='sum(%s{grpc_method=~"$grpc_method",grpc_service=~"$grpc_service",kubernetes_service=~"$kubernetes_service",%s="$cluster"}) by (kubernetes_service)' % [metric, clusterLabel],
              legendFormat='{{kubernetes_service}}',
            ),
          ],
        ),
      ],
    ),

  getCommonRows(side, config): [
    getSimpleRow(
      title='Number of in-flight operations',
      unit=simpledash.unitNone,
      metric='grpc_method_grpc_service_kubernetes_service:grpc_%s_in_flight:sum' % side,
      clusterLabel=config.clusterLabel,
    ),

    simpledash.row(
      title='Operation rate',
      panels=[
        simpledash.graph(
          title='By gRPC method',
          width=1 / 3,
          stacking=simpledash.stackingEnabled,
          unit=simpledash.unitOperationsPerSecond,
          targets=[
            simpledash.graphTarget(
              expr='sum(grpc_code_grpc_method_grpc_service_kubernetes_service:grpc_%s_handled:irate1m{grpc_code=~"$grpc_code",grpc_method=~"$grpc_method",grpc_service=~"$grpc_service",kubernetes_service=~"$kubernetes_service",%s="$cluster"}) by (grpc_service, grpc_method)' % [side, config.clusterLabel],
              legendFormat='{{grpc_service}}.{{grpc_method}}',
            ),
          ],
        ),
        simpledash.graph(
          title='By gRPC status code',
          width=1 / 3,
          stacking=simpledash.stackingEnabled,
          unit=simpledash.unitOperationsPerSecond,
          targets=[
            simpledash.graphTarget(
              expr='sum(grpc_code_grpc_method_grpc_service_kubernetes_service:grpc_%s_handled:irate1m{grpc_code=~"$grpc_code",grpc_code=~"$grpc_code",grpc_method=~"$grpc_method",grpc_service=~"$grpc_service",kubernetes_service=~"$kubernetes_service",%s="$cluster"}) by (grpc_code)' % [side, config.clusterLabel],
              legendFormat='{{grpc_code}}',
            ),
          ],
        ),
        simpledash.graph(
          title='By Kubernetes service',
          width=1 / 3,
          stacking=simpledash.stackingEnabled,
          unit=simpledash.unitOperationsPerSecond,
          targets=[
            simpledash.graphTarget(
              expr='sum(grpc_code_grpc_method_grpc_service_kubernetes_service:grpc_%s_handled:irate1m{grpc_code=~"$grpc_code",grpc_method=~"$grpc_method",grpc_service=~"$grpc_service",kubernetes_service=~"$kubernetes_service",%s="$cluster"}) by (kubernetes_service)' % [side, config.clusterLabel],
              legendFormat='{{kubernetes_service}}',
            ),
          ],
        ),
      ],
    ),

    getSimpleRow(
      title='Messages sent',
      unit=simpledash.unitWritesPerSecond,
      metric='grpc_method_grpc_service_kubernetes_service:grpc_%s_msg_sent:irate1m' % side,
      clusterLabel=config.clusterLabel,
    ),
    getSimpleRow(
      title='Messages received',
      unit=simpledash.unitReadsPerSecond,
      metric='grpc_method_grpc_service_kubernetes_service:grpc_%s_msg_received:irate1m' % side,
      clusterLabel=config.clusterLabel,
    ),

    simpledash.row(
      title='Timing',
      panels=[
        simpledash.heatmap(
          title='RPC duration',
          width=1,
          unit=simpledash.unitSeconds,
          targets=[
            simpledash.heatmapTarget(
              expr=(if config.nativeHistograms
                    then 'sum(grpc_method_grpc_service_kubernetes_service:grpc_%s_handling_seconds:irate1m{grpc_method=~"$grpc_method",grpc_service=~"$grpc_service",kubernetes_service=~"$kubernetes_service",%s="$cluster"})'
                    else 'sum(grpc_method_grpc_service_kubernetes_service_le:grpc_%s_handling_seconds_bucket:irate1m{grpc_method=~"$grpc_method",grpc_service=~"$grpc_service",kubernetes_service=~"$kubernetes_service",%s="$cluster"}) by (le)') % [side, config.clusterLabel],
            ),
          ],
        ),
      ],
    ),
  ],
}
