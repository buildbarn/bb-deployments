local simpledash = import '../lib/simpledash.libsonnet';

local show_row(title, create_graph) =
  simpledash.row(
    title=title,
    panels=[
      create_graph('Action Cache', 'ac', 1 / 4),
      create_graph('Chunk Storage', 'cs', 1 / 4),
      create_graph('Chunk Mapping Storage', 'cms', 1 / 4),
      create_graph('Initial Size Class Cache', 'iscc', 1 / 4),
    ]
  );

{
  grafanaDashboards+:: {
    'blobaccess.json': simpledash.dashboard(
      title='BlobAccess',
      templates=[
        simpledash.template(
          name='ac_backend_type',
          query='label_values(backend_type_kubernetes_service_operation_storage_type:buildbarn_blobstore_blob_access_operations_started:irate1m{storage_type="ac"}, backend_type)',
          label='Action Cache backend type',
          selectionStyle=simpledash.selectSingleWithDefault('grpc'),
        ),
        simpledash.template(
          name='cs_backend_type',
          query='label_values(backend_type_kubernetes_service_operation_storage_type:buildbarn_blobstore_blob_access_operations_started:irate1m{storage_type="cs"}, backend_type)',
          label='Content Addressable Storage backend type',
          selectionStyle=simpledash.selectSingleWithDefault('grpc'),
        ),
        simpledash.template(
          name='cms_backend_type',
          query='label_values(backend_type_kubernetes_service_operation_storage_type:buildbarn_blobstore_blob_access_operations_started:irate1m{storage_type="cms"}, backend_type)',
          label='Indirect Content Addressable Storage backend type',
          selectionStyle=simpledash.selectSingleWithDefault('grpc'),
        ),
        simpledash.template(
          name='iscc_backend_type',
          query='label_values(backend_type_kubernetes_service_operation_storage_type:buildbarn_blobstore_blob_access_operations_started:irate1m{storage_type="iscc"}, backend_type)',
          label='Initial Size Class Cache backend type',
          selectionStyle=simpledash.selectSingleWithDefault('grpc'),
        ),
        simpledash.template(
          name='kubernetes_service',
          query='label_values(backend_type_kubernetes_service_operation_storage_type:buildbarn_blobstore_blob_access_operations_started:irate1m, kubernetes_service)',
          label='Service name',
          selectionStyle=simpledash.selectMultiple,
        ),
      ],
      rows=[
        show_row(
          title='Operation rate by operation',
          create_graph=function(title, storageType, width) simpledash.graph(
            title=title,
            width=width,
            stacking=simpledash.stackingEnabled,
            unit=simpledash.unitOperationsPerSecond,
            targets=[
              simpledash.graphTarget(
                expr='sum(backend_type_kubernetes_service_operation_storage_type:buildbarn_blobstore_blob_access_operations_started:irate1m{backend_type=~"$%s_backend_type",kubernetes_service=~"$kubernetes_service",storage_type="%s",%s="$cluster"}) by (operation)' % [storageType, storageType, $._config.clusterLabel],
                legendFormat='{{operation}}',
              ),
            ],
          ),
        ),
        show_row(
          title='Operation rate by gRPC status code',
          create_graph=function(title, storageType, width) simpledash.graph(
            title=title,
            width=width,
            stacking=simpledash.stackingEnabled,
            unit=simpledash.unitOperationsPerSecond,
            targets=[
              simpledash.graphTarget(
                expr='sum(backend_type_grpc_code_kubernetes_service_storage_type:buildbarn_blobstore_blob_access_operations_duration_seconds_count:irate1m{backend_type=~"$%s_backend_type",kubernetes_service=~"$kubernetes_service",storage_type="%s",%s="$cluster"}) by (grpc_code)' % [storageType, storageType, $._config.clusterLabel],
                legendFormat='{{grpc_code}}',
              ),
            ],
          ),
        ),
      ] + [
        show_row(
          title=operation + '() duration',
          create_graph=function(title, storageType, width) simpledash.heatmap(
            title=title,
            width=width,
            unit=simpledash.unitSeconds,
            targets=[
              simpledash.heatmapTarget(
                expr=(if $._config.nativeHistograms
                      then 'sum(backend_type_kubernetes_service_operation_storage_type:buildbarn_blobstore_blob_access_operations_duration_seconds:irate1m{backend_type=~"$%s_backend_type",kubernetes_service=~"$kubernetes_service",operation="%s",storage_type="%s",%s="$cluster"})'
                      else 'sum(backend_type_kubernetes_service_le_operation_storage_type:buildbarn_blobstore_blob_access_operations_duration_seconds_bucket:irate1m{backend_type=~"$%s_backend_type",kubernetes_service=~"$kubernetes_service",operation="%s",storage_type="%s",%s="$cluster"}) by (le)') % [storageType, operation, storageType, $._config.clusterLabel],
              ),
            ],
          ),
        )
        for operation in ['Get', 'Put', 'FindMissing']
      ] + [
        show_row(
          title=operation + '() object size',
          create_graph=function(title, storageType, width) simpledash.heatmap(
            title=title,
            width=width,
            unit=simpledash.unitBytes,
            targets=[
              simpledash.heatmapTarget(
                expr=(if $._config.nativeHistograms
                      then 'sum(backend_type_kubernetes_service_operation_storage_type:buildbarn_blobstore_blob_access_operations_blob_size_bytes:irate1m{backend_type=~"$%s_backend_type",kubernetes_service=~"$kubernetes_service",operation="%s",storage_type="%s",%s="$cluster"})'
                      else 'sum(backend_type_kubernetes_service_le_operation_storage_type:buildbarn_blobstore_blob_access_operations_blob_size_bytes_bucket:irate1m{backend_type=~"$%s_backend_type",kubernetes_service=~"$kubernetes_service",operation="%s",storage_type="%s",%s="$cluster"}) by (le)') % [storageType, operation, storageType, $._config.clusterLabel],
              ),
            ],
          ),
        )
        for operation in ['Get', 'Put']
      ] + [
        show_row(
          title='FindMissing() batch size',
          create_graph=function(title, storageType, width) simpledash.heatmap(
            title=title,
            width=width,
            unit=simpledash.unitNone,
            targets=[
              simpledash.heatmapTarget(
                expr=(if $._config.nativeHistograms
                      then 'sum(backend_type_kubernetes_service_storage_type:buildbarn_blobstore_blob_access_operations_find_missing_batch_size:irate1m{backend_type=~"$%s_backend_type",kubernetes_service=~"$kubernetes_service",storage_type="%s",%s="$cluster"})'
                      else 'sum(backend_type_kubernetes_service_le_storage_type:buildbarn_blobstore_blob_access_operations_find_missing_batch_size_bucket:irate1m{backend_type=~"$%s_backend_type",kubernetes_service=~"$kubernetes_service",storage_type="%s",%s="$cluster"}) by (le)') % [storageType, storageType, $._config.clusterLabel],
              ),
            ],
          ),
        ),
      ],
      config=$._config,
    ),
  },
}
