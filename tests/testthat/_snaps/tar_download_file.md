# tar_download_file() rejects failed downloads

    Code
      tar_download_file(web$url("/forbidden.xlsx"), "table.xlsx")
    Condition
      Error in `tar_download_file()`:
      ! Can't download <http://127.0.0.1:<port>/forbidden.xlsx>.
      x The server responded with HTTP status 403.
      i This status usually means that the server refuses automated downloads.

---

    Code
      tar_download_file(web$url("/missing.xlsx"), "table.xlsx")
    Condition
      Error in `tar_download_file()`:
      ! Can't download <http://127.0.0.1:<port>/missing.xlsx>.
      x The server responded with HTTP status 404.

---

    Code
      tar_download_file(web$url("/moved.xlsx"), "table.xlsx")
    Condition
      Error in `tar_download_file()`:
      ! Can't download <http://127.0.0.1:<port>/moved.xlsx>.
      x The server returned an HTML page instead of a '.xlsx' file.
      i The file may have moved, and the URL may lead to an error page.

# tar_download_file() validates its inputs

    Code
      tar_download_file(1, "table.xlsx")
    Condition
      Error in `tar_download_file()`:
      ! `url` must be a character vector, not the number 1.

---

    Code
      tar_download_file(c("a", "b"), "table.xlsx")
    Condition
      Error in `tar_download_file()`:
      ! `url` and `file` must have the same length, not 2 and 1.

