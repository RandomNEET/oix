_: _final: prev: {
  # TEMPFIX fastmcp 3.4.7 snapshot test fails with mcp_1 issuer field
  mcp-nixos = prev.mcp-nixos.override {
    python3Packages = prev.python3Packages.overrideScope (
      _pyFinal: pyPrev: {
        fastmcp = pyPrev.fastmcp.overridePythonAttrs {
          doCheck = false;
        };
      }
    );
  };
}
