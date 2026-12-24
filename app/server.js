const http = require("http");

const port = Number(process.env.PORT || 8080);

const server = http.createServer((req, res) => {
  if (req.url === "/healthz") {
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end(JSON.stringify({ status: "ok" }));
    return;
  }

  res.writeHead(200, { "Content-Type": "application/json" });
  res.end(JSON.stringify({ service: "azure-enterprise-cloud-platform", status: "running" }));
});

server.listen(port, "0.0.0.0", () => {
  process.stdout.write(`Listening on ${port}\n`);
});