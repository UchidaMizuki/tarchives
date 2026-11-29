download_app <- function() {
  testthat::skip_if_not_installed("webfakes")
  app <- webfakes::new_app()
  app$get("/table.xlsx", function(req, res) {
    res$set_type("application/octet-stream")$send(
      as.raw(c(0x50, 0x4b, 0x03, 0x04, 0x00))
    )
  })
  app$get("/table.csv", function(req, res) {
    res$set_type("text/csv")$send("a,b\n1,2\n")
  })
  app$get("/table.xls", function(req, res) {
    res$set_type("application/vnd.ms-excel")$send(charToRaw("%PDF-1.7"))
  })
  app$get("/moved.xlsx", function(req, res) {
    res$redirect("/error.html")
  })
  app$get("/error.html", function(req, res) {
    res$set_type("text/html")$send("<!DOCTYPE html><html></html>")
  })
  app$get("/forbidden.xlsx", function(req, res) {
    res$set_status(403)$set_type("text/html")$send("<html>Forbidden</html>")
  })
  app
}

transform_download_url <- function(x) {
  gsub("http://127\\.0\\.0\\.1:[0-9]+", "<server>", x)
}
