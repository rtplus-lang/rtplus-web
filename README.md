<div align="center">
  <img src="https://rtplus.dev/logo/rtplus-claro-en.svg" alt="RT+ Logo" width="220" />

  <h3>Official Website for RT+ (<a href="https://rtplus.dev">rtplus.dev</a>)</h3>

  <p>
    Built 100% in <strong>RT+</strong> and compiled to <strong>WebAssembly (WasmGC)</strong>.
  </p>

  <p>
    <a href="https://rtplus.dev"><strong>Live Site</strong></a> ·
    <a href="https://github.com"><strong>RT+ Compiler & Stdlib</strong></a> ·
    <a href="https://github.com"><strong>Releases (v0.1.1)</strong></a>
  </p>
</div>

---

### About This Repository

This repository contains the full source code for **[rtplus.dev](https://rtplus.dev)**. It serves as a real-world production showcase (*dogfooding*) of building a complete web application with the **RT+** language, its standard library, and its WebAssembly toolchain—without external JavaScript frontend frameworks.

### Project Structure

* `src/` — Application modules written in RT+ (`.rt`)
* `public/` — Static assets, documentation PDFs, and media
* `examples-projects/` — Embedded interactive examples and code samples
* `js/` — Minimal JavaScript interop bridges
* `scripts/` — Build and deployment helper scripts
* `rt.toml` — RT+ project configuration

### Local Development & Build

Requires the **[RT+ compiler](https://github.com)** (`v0.1.1` or later).

```bash
# Start the local development server with live reload
rtplus dev

# Run tests
rtplus test

# Build production WebAssembly and JS loader
rtplus build --js --release --out-dir dist
```

### License

Built by **[RFJ Software](https://rtplus.dev)**. Dual-licensed under **Apache-2.0** or **MIT**.
