targets::tar_test("tar_target_archive() reads a target from another pipeline", {
  writeLines(
    c(
      "library(targets)",
      "list(",
      "  tarchives::tar_target_archive(",
      "    model,",
      "    package = 'tarchives',",
      "    pipeline = 'example-model'",
      "  )",
      ")"
    ),
    "_targets.R"
  )
  targets::tar_make(reporter = "silent")

  expect_s3_class(targets::tar_read(model), "lm")
})

targets::tar_test("tar_target_archive(name_archive=) reads under a new name", {
  writeLines(
    c(
      "library(targets)",
      "list(",
      "  tarchives::tar_target_archive(",
      "    my_model,",
      "    package = 'tarchives',",
      "    pipeline = 'example-model',",
      "    name_archive = model",
      "  )",
      ")"
    ),
    "_targets.R"
  )
  targets::tar_make(reporter = "silent")

  expect_s3_class(targets::tar_read(my_model), "lm")
  expect_in("my_model", targets::tar_manifest()$name)
})

targets::tar_test("tar_target_archive() rebuilds an outdated archive", {
  # Destroy the archive so the target has to build it when it runs.
  tar_destroy_archive(
    package = "tarchives",
    pipeline = "example-model",
    ask = FALSE
  )
  writeLines(
    c(
      "library(targets)",
      "list(",
      "  tarchives::tar_target_archive(",
      "    model,",
      "    package = 'tarchives',",
      "    pipeline = 'example-model'",
      "  )",
      ")"
    ),
    "_targets.R"
  )
  targets::tar_make(reporter = "silent")

  expect_s3_class(targets::tar_read(model), "lm")
})

targets::tar_test("tar_target_archive() does not build when the script is sourced", {
  tar_destroy_archive(
    package = "tarchives",
    pipeline = "example-model",
    ask = FALSE
  )
  store <- tar_archive_store(
    package = "tarchives",
    pipeline = "example-model"
  )
  writeLines(
    c(
      "library(targets)",
      "list(",
      "  tarchives::tar_target_archive(",
      "    model,",
      "    package = 'tarchives',",
      "    pipeline = 'example-model'",
      "  )",
      ")"
    ),
    "_targets.R"
  )
  # Sourcing the script (here via `tar_manifest()`) must not trigger a build.
  expect_in("model", targets::tar_manifest()$name)
  expect_false(unname(fs::dir_exists(store)))
})

targets::tar_test("tar_target_archive() is up to date when nothing changes", {
  writeLines(
    c(
      "library(targets)",
      "list(",
      "  tarchives::tar_target_archive(",
      "    model,",
      "    package = 'tarchives',",
      "    pipeline = 'example-model'",
      "  )",
      ")"
    ),
    "_targets.R"
  )
  targets::tar_make(reporter = "silent")

  # The target tracks the installed source, so an unchanged package leaves it
  # up to date rather than rerunning on every `tar_make()`.
  expect_equal(targets::tar_outdated(), character(0))
})

targets::tar_test("tar_target_archive() reruns when a package it declares is updated", {
  writeLines(
    c(
      "library(targets)",
      "list(",
      "  tarchives::tar_target_archive(",
      "    model,",
      "    package = 'tarchives',",
      "    pipeline = 'example-model'",
      "  )",
      ")"
    ),
    "_targets.R"
  )
  targets::tar_make(reporter = "silent")
  local_mocked_bindings(
    archive_package_versions = \(package) "targets 9.9.9"
  )

  expect_equal(targets::tar_outdated(callr_function = NULL), "model")
})

test_that("archive_package_versions() covers the package and the installed packages it declares", {
  versions <- strsplit(archive_package_versions("tarchives"), "\n")[[1]]
  packages <- sub(" .*", "", versions)

  expect_in(c("tarchives", "targets", "rlang"), packages)
  expect_all_true(nzchar(vapply(
    packages,
    \(package) system.file(package = package),
    character(1)
  )))
})
