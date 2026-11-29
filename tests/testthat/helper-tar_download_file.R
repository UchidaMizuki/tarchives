zip_bytes <- as.raw(c(0x50, 0x4b, 0x03, 0x04, 0x00, 0x00))

local_download_app <- function(.local_envir = parent.frame()) {
  testthat::skip_if_not_installed("webfakes")
  app <- webfakes::new_app()
  app$get("/table.xlsx", function(req, res) {
    bytes <- as.raw(c(0x50, 0x4b, 0x03, 0x04, 0x00, 0x00))
    res$set_type("application/octet-stream")$send(bytes)
  })
  app$get("/moved.xlsx", function(req, res) {
    res$redirect("/error-page")
  })
  app$get("/error-page", function(req, res) {
    res$set_type("text/html")$send("<html><body>Not found</body></html>")
  })
  app$get("/forbidden.xlsx", function(req, res) {
    res$set_status(403)$send("Forbidden")
  })
  app$get("/missing.xlsx", function(req, res) {
    res$set_status(404)$send("Not found")
  })
  webfakes::local_app_process(app, .local_envir = .local_envir)
}

scrub_port <- function(x) {
  gsub("127\\.0\\.0\\.1:[0-9]+", "127.0.0.1:<port>", x)
}
