targets::tar_test("tar_download_file() downloads into the user directory of the store", {
  web <- local_download_app()
  path <- tar_download_file(
    url = web$url(c("/table.xlsx", "/table.xlsx")),
    file = c("table.xlsx", "sub/table.xlsx")
  )
  expect_equal(
    path,
    c("_targets/user/table.xlsx", "_targets/user/sub/table.xlsx")
  )
  expect_equal(readBin(path[[2]], "raw", n = 100), zip_bytes)
})

targets::tar_test("tar_download_file() uses the store of the running pipeline", {
  web <- local_download_app()
  withr::local_envvar(TARCHIVES_TEST_URL = web$url("/table.xlsx"))
  targets::tar_script(
    list(
      targets::tar_target(
        file_table,
        tarchives::tar_download_file(
          url = Sys.getenv("TARCHIVES_TEST_URL"),
          file = "table.xlsx"
        ),
        format = "file"
      )
    ),
    ask = FALSE
  )
  targets::tar_make(
    store = "store",
    callr_function = NULL,
    envir = new.env(parent = globalenv()),
    reporter = "silent"
  )
  path <- targets::tar_read(file_table, store = "store")
  expect_equal(path, "store/user/table.xlsx")
  expect_equal(readBin(path, "raw", n = 100), zip_bytes)
})

targets::tar_test("tar_download_file() rejects failed downloads", {
  web <- local_download_app()
  expect_snapshot(
    error = TRUE,
    transform = scrub_port,
    tar_download_file(web$url("/forbidden.xlsx"), "table.xlsx")
  )
  expect_snapshot(
    error = TRUE,
    transform = scrub_port,
    tar_download_file(web$url("/missing.xlsx"), "table.xlsx")
  )
  expect_snapshot(
    error = TRUE,
    transform = scrub_port,
    tar_download_file(web$url("/moved.xlsx"), "table.xlsx")
  )
})

targets::tar_test("tar_download_file() keeps the existing file when a download fails", {
  web <- local_download_app()
  tar_download_file(web$url("/table.xlsx"), "table.xlsx")
  expect_error(
    tar_download_file(web$url("/forbidden.xlsx"), "table.xlsx"),
    class = "tarchives_error_download"
  )
  expect_equal(
    list.files("_targets/user", all.files = TRUE, no.. = TRUE),
    "table.xlsx"
  )
  expect_equal(readBin("_targets/user/table.xlsx", "raw", n = 100), zip_bytes)
})

targets::tar_test("tar_download_file() errors when the server can't be reached", {
  expect_error(
    tar_download_file("http://127.0.0.1:1/table.xlsx", "table.xlsx"),
    class = "tarchives_error_download"
  )
})

test_that("tar_download_file() validates its inputs", {
  expect_snapshot(error = TRUE, {
    tar_download_file(1, "table.xlsx")
  })
  expect_snapshot(error = TRUE, {
    tar_download_file(c("a", "b"), "table.xlsx")
  })
})
