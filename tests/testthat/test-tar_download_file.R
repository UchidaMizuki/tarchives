targets::tar_test("tar_download_file() saves into the user directory of the store", {
  server <- webfakes::local_app_process(download_app())

  path <- tar_download_file(
    url = server$url(c("/table.xlsx", "/table.csv")),
    file = c("table.xlsx", "csv/table.csv")
  )

  expect_equal(
    path,
    c("_targets/user/table.xlsx", "_targets/user/csv/table.csv")
  )
  expect_equal(
    readBin(path[[1]], "raw", n = 4),
    as.raw(c(0x50, 0x4b, 0x03, 0x04))
  )
  expect_equal(readLines(path[[2]]), c("a,b", "1,2"))
})

targets::tar_test("tar_download_file() saves into the store of the running pipeline", {
  server <- webfakes::local_app_process(download_app())
  writeLines(
    c(
      "library(targets)",
      "list(",
      "  tar_target(",
      "    file_table,",
      sprintf(
        "    tarchives::tar_download_file(%s, %s),",
        deparse(server$url("/table.xlsx")),
        deparse("table.xlsx")
      ),
      "    format = \"file\"",
      "  )",
      ")"
    ),
    "_targets.R"
  )

  targets::tar_make(
    store = "store",
    callr_function = NULL,
    envir = globalenv(),
    reporter = "silent"
  )

  expect_equal(
    targets::tar_read(file_table, store = "store"),
    "store/user/table.xlsx"
  )
})

targets::tar_test("tar_download_file() requires url and file of the same length", {
  expect_snapshot(
    tar_download_file(url = c("a", "b"), file = "a.xlsx"),
    error = TRUE
  )
})

targets::tar_test("tar_download_file() reports a status other than 2xx", {
  server <- webfakes::local_app_process(download_app())
  expect_snapshot(
    tar_download_file(server$url("/forbidden.xlsx"), "table.xlsx"),
    error = TRUE,
    transform = transform_download_url
  )
  expect_error(
    tar_download_file(server$url("/missing.xlsx"), "table.xlsx"),
    class = "tarchives_error_download"
  )
})

targets::tar_test("tar_download_file() rejects an HTML page", {
  server <- webfakes::local_app_process(download_app())
  expect_snapshot(
    tar_download_file(server$url("/moved.xlsx"), "table.xlsx"),
    error = TRUE,
    transform = transform_download_url
  )
})

targets::tar_test("tar_download_file() rejects a file not matching its extension", {
  server <- webfakes::local_app_process(download_app())
  expect_snapshot(
    tar_download_file(server$url("/table.xls"), "table.xls"),
    error = TRUE,
    transform = transform_download_url
  )
})

targets::tar_test("tar_download_file() keeps an earlier copy when a download fails", {
  server <- webfakes::local_app_process(download_app())
  path <- tar_download_file(server$url("/table.xlsx"), "table.xlsx")

  expect_error(
    tar_download_file(server$url("/moved.xlsx"), "table.xlsx"),
    class = "tarchives_error_download"
  )

  expect_equal(
    readBin(path, "raw", n = 4),
    as.raw(c(0x50, 0x4b, 0x03, 0x04))
  )
  expect_equal(as.character(fs::dir_ls(fs::path_dir(path))), path)
})
