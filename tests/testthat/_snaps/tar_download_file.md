# tar_download_file() requires url and file of the same length

    Code
      tar_download_file(url = c("a", "b"), file = "a.xlsx")
    Condition
      Error in `tar_download_file()`:
      ! `url` and `file` must have the same length, not 2 and 1.

# tar_download_file() reports a status other than 2xx

    Code
      tar_download_file(server$url("/forbidden.xlsx"), "table.xlsx")
    Condition
      Error in `tar_download_file()`:
      ! Can't download <<server>/forbidden.xlsx>.
      x The server responded with status 403.
      i The server may be refusing automated downloads.

# tar_download_file() rejects an HTML page

    Code
      tar_download_file(server$url("/moved.xlsx"), "table.xlsx")
    Condition
      Error in `tar_download_file()`:
      ! <<server>/moved.xlsx> returned an HTML page, not a '.xlsx' file.
      i The file may have moved, or the server may be refusing automated downloads.

# tar_download_file() rejects a file not matching its extension

    Code
      tar_download_file(server$url("/table.xls"), "table.xls")
    Condition
      Error in `tar_download_file()`:
      ! <<server>/table.xls> didn't return a '.xls' file.
      x Its leading bytes don't match the format.

