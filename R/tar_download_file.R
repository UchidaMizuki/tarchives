#' Download files into the store of the running pipeline
#'
#' `r lifecycle::badge('experimental')`
#'
#' Downloads source files into the `user/` directory of the store of the
#' pipeline that is running, for use in the command of a target with
#' `format = "file"`.
#'
#' [tar_make_archive()] runs a pipeline with the working directory set to the
#' pipeline's directory inside the installed package, while its store lives in
#' the user cache directory. A relative path such as `"_targets/user/data.xlsx"`
#' in a target's command therefore points into the package library, where the
#' files are lost when the package is reinstalled, can't be written in a
#' read-only library, and aren't removed by [tar_destroy_archive()].
#' `tar_download_file()` resolves `file` against [targets::tar_path_store()]
#' instead, so downloaded files are kept with the store.
#'
#' Each file is downloaded to a temporary file next to its destination and
#' only moved into place once the download has succeeded, so a failed download
#' never replaces a good file. A download fails with an error of class
#' `tarchives_error_download` when the server responds with an HTTP error
#' status, or returns an HTML page for a file whose extension isn't `.html` or
#' `.htm` (typically an error page served after the file has moved).
#'
#' The remote file isn't checked for changes on later builds. A changed `url`
#' already invalidates the target, since it is part of the command. To
#' download a file that was republished at the same URL, combine
#' `tar_download_file()` with a target factory such as
#' `tarchetypes::tar_change()`.
#'
#' @param url A character vector of URLs to download.
#' @param file A character vector of the same length as `url`, with the paths
#' to download to, relative to the `user/` directory of the store.
#'
#' @return A character vector of the paths of the downloaded files, for a
#' target with `format = "file"`.
#'
#' @examples
#' if (identical(Sys.getenv("TAR_LONG_EXAMPLES"), "true")) {
#'   targets::tar_dir({
#'     targets::tar_script({
#'       list(
#'         targets::tar_target(
#'           file_manual,
#'           tarchives::tar_download_file(
#'             url = "https://cran.r-project.org/web/packages/tarchives/tarchives.pdf",
#'             file = "tarchives.pdf"
#'           ),
#'           format = "file"
#'         )
#'       )
#'     })
#'     targets::tar_make()
#'     targets::tar_read(file_manual)
#'   })
#' }
#'
#' @export
tar_download_file <- function(url, file) {
  check_character(url, allow_na = FALSE)
  check_character(file, allow_na = FALSE)
  if (length(url) != length(file)) {
    cli::cli_abort(
      "{.arg url} and {.arg file} must have the same length, not \
      {length(url)} and {length(file)}."
    )
  }
  path <- fs::path(targets::tar_path_store(), "user", file)
  fs::dir_create(fs::path_dir(path))
  for (i in seq_along(path)) {
    download_file(url[[i]], path[[i]])
  }
  as.character(path)
}

download_file <- function(url, path, call = caller_env()) {
  path_temp <- paste0(path, ".part")
  withr::defer(unlink(path_temp))
  response <- try_fetch(
    curl::curl_fetch_disk(url, path_temp),
    error = function(cnd) abort_download(url, parent = cnd, call = call)
  )
  status <- response$status_code
  if (status >= 400) {
    abort_download(
      url,
      c(
        x = "The server responded with HTTP status {status}.",
        i = if (status %in% c(401, 403, 429)) {
          "This status usually means that the server refuses automated \
          downloads."
        }
      ),
      call = call
    )
  }
  ext <- tolower(fs::path_ext(path))
  is_html <- grepl("^text/html", response$type, ignore.case = TRUE)
  if (is_html && !ext %in% c("", "html", "htm")) {
    abort_download(
      url,
      c(
        x = "The server returned an HTML page instead of a {.file .{ext}} \
        file.",
        i = "The file may have moved, and the URL may lead to an error page."
      ),
      call = call
    )
  }
  fs::file_move(path_temp, path)
}

abort_download <- function(
  url,
  message = NULL,
  parent = NULL,
  call = caller_env(),
  env = caller_env()
) {
  cli::cli_abort(
    c("Can't download {.url {url}}.", message),
    parent = parent,
    class = "tarchives_error_download",
    call = call,
    .envir = env
  )
}
