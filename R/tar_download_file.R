#' Download files into the store of the running pipeline
#'
#' `r lifecycle::badge('experimental')`
#'
#' Downloads source files into the `user` directory of the store of the
#' pipeline that is running, for use in the command of a target with
#' `format = "file"`.
#'
#' Use this instead of a relative path such as `"_targets/user/table.xlsx"`.
#' [tar_make_archive()] runs a pipeline from its directory inside the
#' installed package, while the store is in the user cache directory (see
#' [tar_archive_store()]). A relative path therefore points into the package
#' library, where the file is lost whenever the package is reinstalled and
#' which may not be writable at all. The store is in the user cache
#' directory, and [tar_destroy_archive()] removes the files with it.
#'
#' A download fails with an error of class `tarchives_error_download` when
#' * the server responds with a status other than 2xx,
#' * the server returns an HTML page for a file whose extension says
#'   otherwise, e.g. because a moved file redirects to an error page, or
#' * the leading bytes of the file don't match its extension (`.xlsx`,
#'   `.xls`, `.zip`, `.pdf`, and similar). Files with other extensions aren't
#'   checked.
#'
#' A file that fails these checks isn't saved, and an earlier copy at the same
#' path is kept.
#'
#' To download a file again when it is republished at the same URL, wrap the
#' target in a factory such as `tarchetypes::tar_change()`. A changed URL
#' already invalidates the target, since it is part of the command.
#'
#' @param url A character vector of URLs.
#' @param file A character vector of paths to save each `url` to, relative to
#' the `user` directory of the store. Must have the same length as `url`.
#'
#' @return A character vector of the paths of the downloaded files, for a
#' target with `format = "file"`.
#'
#' @examples
#' targets::tar_target(
#'   file_table,
#'   tar_download_file(
#'     url = "https://example.org/table.xlsx",
#'     file = "table.xlsx"
#'   ),
#'   format = "file"
#' )
#'
#' @export
tar_download_file <- function(url, file) {
  check_character(url)
  check_character(file)
  if (length(url) != length(file)) {
    cli::cli_abort(
      "{.arg url} and {.arg file} must have the same length, not \\
      {length(url)} and {length(file)}."
    )
  }
  path <- as.character(fs::path(targets::tar_path_store(), "user", file))
  for (i in seq_along(url)) {
    download_file(url[[i]], path[[i]])
  }
  path
}

# Leading bytes ("magic numbers") of the file formats sources usually come
# in, keyed by file extension. Files with any other extension aren't checked.
zip_signature <- as.raw(c(0x50, 0x4b, 0x03, 0x04))
ole_signature <- as.raw(c(0xd0, 0xcf, 0x11, 0xe0, 0xa1, 0xb1, 0x1a, 0xe1))
file_signatures <- list(
  zip = zip_signature,
  xlsx = zip_signature,
  xlsm = zip_signature,
  docx = zip_signature,
  pptx = zip_signature,
  xls = ole_signature,
  doc = ole_signature,
  ppt = ole_signature,
  pdf = charToRaw("%PDF-")
)

download_file <- function(url, path, call = caller_env()) {
  fs::dir_create(fs::path_dir(path))
  extension <- tolower(fs::path_ext(path))
  # Download next to `path` and move it into place only once it has passed
  # the checks, so that a failed download never replaces a good file.
  temp <- fs::file_temp(tmp_dir = fs::path_dir(path), ext = extension)
  withr::defer(if (fs::file_exists(temp)) fs::file_delete(temp))

  response <- tryCatch(
    curl::curl_fetch_disk(url, temp),
    error = function(cnd) {
      cli::cli_abort(
        "Can't download {.url {url}}.",
        class = "tarchives_error_download",
        parent = cnd,
        call = call
      )
    }
  )
  check_download_status(response$status_code, url = url, call = call)
  check_download_type(
    temp,
    type = response$type,
    extension = extension,
    url = url,
    call = call
  )

  fs::file_move(temp, path)
  invisible(path)
}

check_download_status <- function(status, url, call = caller_env()) {
  # Only HTTP(S) responses have a status; curl reports 0 for other protocols.
  if (status < 300) {
    return(invisible())
  }
  cli::cli_abort(
    c(
      "Can't download {.url {url}}.",
      x = "The server responded with status {status}.",
      i = if (status %in% c(401, 403, 429)) {
        "The server may be refusing automated downloads."
      } else if (status %in% c(404, 410)) {
        "The file may have moved."
      }
    ),
    class = "tarchives_error_download",
    call = call
  )
}

check_download_type <- function(
  file,
  type,
  extension,
  url,
  call = caller_env()
) {
  if (!extension %in% names(file_signatures)) {
    return(invisible())
  }
  signature <- file_signatures[[extension]]
  head <- readBin(file, "raw", n = 512)
  if (identical(head[seq_along(signature)], signature)) {
    return(invisible())
  }

  is_html <- grepl("^text/html", type %||% "", ignore.case = TRUE) ||
    grepl(
      "<(!doctype|html)",
      rawToChar(head[head != as.raw(0)]),
      ignore.case = TRUE,
      useBytes = TRUE
    )
  message <- if (is_html) {
    c(
      "{.url {url}} returned an HTML page, not a {.file .{extension}} file.",
      i = "The file may have moved, or the server may be refusing automated \\
      downloads."
    )
  } else {
    c(
      "{.url {url}} didn't return a {.file .{extension}} file.",
      x = "Its leading bytes don't match the format."
    )
  }
  cli::cli_abort(message, class = "tarchives_error_download", call = call)
}
