process PREPARE_CORE_RENAME {
    label 'process_light'

    tag "${meta.id}:core-rename"

    publishDir { "${params.outdir}/core_rename" }, mode: 'copy', overwrite: true

    input:
    val meta

    output:
    tuple val(meta), path("core_rename_${meta.id}.csv"), emit: csv
    path 'versions.yml', emit: versions

    script:
    def oldCoreName = meta.db_name
    def updateMonth = meta.last_geneset_update
    def expectedSuffix = updateMonth.replace('-', '')

    def newCoreName
    def renameRequired

    if (oldCoreName.endsWith('_1')) {
        newCoreName = oldCoreName.replaceFirst(/_1$/, "_${expectedSuffix}")
        renameRequired = true
    } else if (oldCoreName.endsWith("_${expectedSuffix}")) {
        newCoreName = oldCoreName
        renameRequired = false
    } else {
        throw new IllegalArgumentException(
            "Core DB name ${oldCoreName} is inconsistent with genebuild date ${updateMonth}"
        )
    }

    def renameRow = renameRequired ?
        "${oldCoreName},${meta.core_server},${newCoreName}" : ""
    """
    printf '%s\n' 'core_name,server,new_core_name' > core_rename_${meta.id}.csv
    if [[ -n '${renameRow}' ]]; then
        printf '%s\n' '${renameRow}' >> core_rename_${meta.id}.csv
    fi
    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        core_rename: generated
    END_VERSIONS
    """

    stub:
    """
    printf '%s\n' 'core_name,server,new_core_name' > core_rename_${meta.id}.csv
    printf '%s\n' 'stub_core,stub_server,stub_core_202601' >> core_rename_${meta.id}.csv
    touch versions.yml
    """
}
