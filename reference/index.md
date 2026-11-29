# Package index

## Set up

Add tarchives to a package you are developing.

- [`use_tarchives()`](https://uchidamizuki.com/tarchives/reference/use_tarchives.md)
  : Use tarchives

## Run and read archived pipelines

tarchives versions of the main targets functions.

- [`tar_make_archive()`](https://uchidamizuki.com/tarchives/reference/tar_make_archive.md)
  : Run an archived pipeline of targets
- [`tar_read_archive()`](https://uchidamizuki.com/tarchives/reference/tar_read_archive.md)
  [`tar_read_archive_raw()`](https://uchidamizuki.com/tarchives/reference/tar_read_archive.md)
  : Read a target's value from archive storage
- [`tar_get_archive()`](https://uchidamizuki.com/tarchives/reference/tar_get_archive.md)
  [`tar_get_archive_raw()`](https://uchidamizuki.com/tarchives/reference/tar_get_archive.md)
  **\[experimental\]** : Get a target's value from archive storage,
  building first if needed
- [`tar_load_archive()`](https://uchidamizuki.com/tarchives/reference/tar_load_archive.md)
  : Load a target's value from archive storage
- [`tar_source_archive()`](https://uchidamizuki.com/tarchives/reference/tar_source_archive.md)
  : Run archived R scripts
- [`tar_target_archive()`](https://uchidamizuki.com/tarchives/reference/tar_target_archive.md)
  [`tar_target_archive_raw()`](https://uchidamizuki.com/tarchives/reference/tar_target_archive.md)
  : Declare a target to read an archive

## Write archived pipelines

Helpers for the targets of an archived pipeline.

- [`tar_download_file()`](https://uchidamizuki.com/tarchives/reference/tar_download_file.md)
  **\[experimental\]** : Download files into the store of the running
  pipeline

## Inspect and manage storage

Discover and inspect archived pipelines and clear their cached stores.

- [`tar_archive_pipelines()`](https://uchidamizuki.com/tarchives/reference/tar_archive_pipelines.md)
  : List the archived pipelines in a package
- [`tar_manifest_archive()`](https://uchidamizuki.com/tarchives/reference/tar_manifest_archive.md)
  : List the targets of an archived pipeline
- [`tar_meta_archive()`](https://uchidamizuki.com/tarchives/reference/tar_meta_archive.md)
  : Read metadata from archive storage
- [`tar_destroy_archive()`](https://uchidamizuki.com/tarchives/reference/tar_destroy_archive.md)
  : Destroy an archived pipeline's storage
- [`tar_check_archive_pipeline()`](https://uchidamizuki.com/tarchives/reference/tar_check_archive_pipeline.md)
  [`tar_check_archive_name()`](https://uchidamizuki.com/tarchives/reference/tar_check_archive_pipeline.md)
  : Check a pipeline or target name

## Lower-level helpers

Locate archive scripts and stores, or wrap targets functions directly.

- [`tar_archive()`](https://uchidamizuki.com/tarchives/reference/tar_archive.md)
  : Function factory for archived targets
- [`tar_archive_script()`](https://uchidamizuki.com/tarchives/reference/tar_archive_script.md)
  : Path to the archived target script file
- [`tar_archive_store()`](https://uchidamizuki.com/tarchives/reference/tar_archive_store.md)
  : Path to the archived target store directory
