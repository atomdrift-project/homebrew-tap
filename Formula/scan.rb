class Scan < Formula
  desc "Context-free malware detection using ML and cleave static analysis"
  homepage "https://github.com/atomdrift-project/scan"
  license "Apache-2.0"

  head do
    url "https://github.com/atomdrift-project/scan.git", branch: "main"

    depends_on "rust" => :build
  end

  # cleave is linked into atomscan as a library crate, so the cleave CLI is not
  # required -- but the analyzers it embeds still shell out to these tools.
  depends_on "rizin" => :recommended
  # Upstream 7-Zip (`7zz`), not `p7zip`: p7zip's `7z` has no APFS handler, so
  # .dmg contents go unscanned. cleave prefers `7zz` and falls back to `7z`.
  depends_on "sevenzip" => :recommended
  depends_on "upx" => :recommended

  on_macos do
    on_arm do
      url "https://github.com/atomdrift-project/scan/releases/download/v3.0.0-beta.4/atomscan-3.0.0-beta.4-aarch64-apple-darwin.tar.gz"
      sha256 "dd68c38586b814e6e1de5110ed236772dc0bf769187a75acabc7ec63db386eb1"
    end
    on_intel do
      url "https://github.com/atomdrift-project/scan/releases/download/v3.0.0-beta.4/atomscan-3.0.0-beta.4-x86_64-apple-darwin.tar.gz"
      sha256 "34ef066f7a4f316febb82d7f25cb5afbd9a16274d103c236dcdc44c410acc5cc"
    end
  end

  # musl, not gnu. The gnu builds are dynamically linked against libc.so.6,
  # libstdc++.so.6, and libgcc_s.so.1, and require symbols up to GLIBC_2.34 --
  # fine on a Homebrew tier 1 host (glibc >= 2.39), broken on RHEL 8 (2.28),
  # Debian 11 and Ubuntu 20.04 (2.31). Homebrew installs its own glibc and gcc
  # on those tier 2 systems, but that is for formulas it builds; a prebuilt
  # binary dropped into the Cellar is still resolved against the host's loader.
  # The musl builds are static-pie with zero NEEDED entries on both
  # architectures, so they have no version floor at all. isomer-action already
  # installs these same musl targets on Linux runners.
  on_linux do
    on_arm do
      url "https://github.com/atomdrift-project/scan/releases/download/v3.0.0-beta.4/atomscan-3.0.0-beta.4-aarch64-unknown-linux-musl.tar.gz"
      sha256 "49298fa45f13da9c2c9a491cc3a78cce8872155921f4bd5d3e01f68a205fc9fb"
    end
    on_intel do
      url "https://github.com/atomdrift-project/scan/releases/download/v3.0.0-beta.4/atomscan-3.0.0-beta.4-x86_64-unknown-linux-musl.tar.gz"
      sha256 "ea469d2a33a00aef1731d24356344bf41ee3efd62ab8e5f42cd3fbd72f1b2f52"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args
    else
      bin.install "atomscan"
    end
  end

  test do
    assert_match "atomscan", shell_output("#{bin}/atomscan --help")
    assert_match version.to_s, shell_output("#{bin}/atomscan --version")

    # Scan a real file rather than stopping at --help. yara-x compiles rules to
    # WebAssembly and runs them through wasmtime/cranelift, so this is the first
    # thing to touch the JIT -- and on macOS a hardened-runtime build with
    # insufficient entitlements is SIGKILLed here ("Code Signature Invalid")
    # while --help and --version still pass. Keep this test executing a scan.
    (testpath/"sample.sh").write <<~EOS
      #!/bin/sh
      echo hello
    EOS
    assert_match "1 files scanned", shell_output("#{bin}/atomscan --no-update sample.sh 2>&1")
  end
end
